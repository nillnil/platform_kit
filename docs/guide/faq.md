# 常见问题

> 这里的回答对应 v0.1.0 实现与设计基线 v0.3。四个包已实现但尚未发布到包源；文中标注“示意”的第三方代码片段不保证可编译，仓库内没有 Harmony 适配实现。

## 这个库和 Flutter 内置的 `.adaptive` 控件是什么关系？

Flutter 内置的 adaptive 能力覆盖范围有限，PlatformKit 在其之外提供一层可扩展的语义组件与 kit 选择机制，而不是替代 Flutter 的 adaptive 支持。

查阅 Flutter 官方 API 文档（2026-12-30）时，Material 库中带 `.adaptive` 构造器的类有 10 个：`Switch`、`SwitchListTile`、`Checkbox`、`CheckboxListTile`、`Radio`、`RadioListTile`、`Slider`、`CircularProgressIndicator`、`RefreshIndicator`、`AlertDialog`；对应的函数有 `showAdaptiveDialog`。实际数量会随 Flutter 版本变化，使用前应以便用版本为准。

它们有两个特点：

- **覆盖的是控件本身，不是完整页面方案。** 没有自适应按钮、文本输入框、图标按钮、操作表等；不同控件的参数在 Cupertino 分支也常被忽略或映射方式不同。
- **平台判定跟随 `Theme.of(context).platform`。** 它不同于直接读 `defaultTargetPlatform`；更换主题里的 platform 会影响 `.adaptive` 分支。`Adaptation<T>` 提供的仍只是少量扩展点，目前只有 `Switch.adaptive` 支持通过 `Adaptation` 定制。

PlatformKit 的目标不是把 Flutter 所有控件包一遍：首批只做 6 个控件与 2 个弹层，并保留平台预设、第三方 kit 与原生逃生口。对具体高级用法，直接使用原生控件通常更合适。

## `PlatformButton` 不是照样在复制参数吗？官方改了怎么办？

是，语义组件的每个字段都需要维护，这一点无法避免；可以避免的是**复制原生控件的全部参数**并把官方 API 的所有变化同步进来。

- PlatformKit 定义的是**自己的小语义**（例如 `variant`、`size`、`loading`），不是 `ElevatedButton` / `CupertinoButton` 参数表的并集。官方控件改动时，只有影响语义映射的部分才需要跟进。
- 如果想把某个原生参数原封不动透传给两个 kit，它就不适合放进 core；应该直接使用该 kit 的原生控件，或通过定制的能力实现替换单个组件。
- 代价是 PlatformKit 不能承诺“写一次就自动获得每个原生控件的所有能力”。它只覆盖高频共性，其余走[逃生口](extending.md)。

## 为什么不统一主题？

Material、Cupertino 与第三方套件各有自己的主题模型和 Provider。用一套自定义 token 去模拟它们，最终需要追着三套原生主题系统更新，而且还很难覆盖所有细节。v0.3 把主题留在原生层：Host 模式由应用官方 App 完全拥有主题，App 模式由 kit 的原生壳负责。v0.1.0 的 `PlatformApp` 使用原生默认主题，不提供应用级主题参数；该问题保留为后续设计议题，因此有定制主题需求的现有应用建议使用 Host 模式。详见[主题、本地化、路由](theme-i18n-routing.md)。

## 存量 App 能否只改配置、不动页面，全部变成自适应？

不能。普通 Material / Cupertino 控件与语义组件不是同名同物，参数、祖先依赖和页面壳也不同。推荐做法是保留官方 `MaterialApp`，在 `builder` 挂 `PlatformHost`，再逐页替换；首批还没有结构型组件，`PlatformApp` 也没有应用级主题参数，因此在确认页面不依赖 Material 专属能力之前，不急着把根切到 `PlatformApp`。完整理由与对比见[从已有 App 迁移](migration.md)。

## 必须安装四个包吗？

不一定。只用 Cupertino：安装 `platform_kit_core` + `platform_kit_cupertino`，`kits` 里只放 `CupertinoKit()`；只用 Material 同理。两个第一方 kit 都需要时推荐使用聚合包 `platform_kit`，这样只有一个直接依赖。第三方 kit 只依赖 `platform_kit_core` 与它自己的原生 UI 包，不需要带上任何第一方 kit。见[四个包与安装](packages.md)。

## 只放一个 kit 时平台预设会报错吗？

不会。选择顺序中，`resolve` 的返回值优先；否则查预设；预设没命中时用 `fallback`；再否则如果 `kits` 只有一个元素，就用这个唯一的 kit。因此只在 `kits` 放 `MaterialKit()` 的应用可以在所有平台使用它。若需要某个平台切换 kit 又没有预设匹配，再提供 `resolve` 或 `fallback`。见[App 与 Host 入口](app-and-host.md)。

## HarmonyOS 支持吗？

首版不提供、不维护、不测试第一方 Harmony 适配。第三方包只依赖 `platform_kit_core` 与 `harmony_ui` 就能接入：声明自己的 kit id（例如 `ohos`）、实现所需能力，并用 `resolve` 选中；Host 模式下可用 `PlatformHostWrapper` 安装 `OhosTheme`。文档中给出了示意结构，但不是可运行实现，也不承诺兼容某个 `harmony_ui` 版本。见[自定义与第三方 Kit](extending.md)。

## 为什么没有 `PlatformScaffold`？

页面骨架、AppBar、标签页、底部导航等结构型组件与页面壳强绑定，参数和语义差异远大于按钮或开关；在确定它们应该归 core、归 kit 还是继续交给原生页面之前，贸然增加会把大量原生页面参数带进 core。首批暂不提供；使用 `Scaffold` 等旧页面先保留在 `PlatformHost` 下。该问题列为设计基线 §10 的待确认项。

## 文档里的代码都能直接运行吗？

不一定。仓库内四个包、`examples/gallery` 和 `tool/contract_suite` 都经过静态分析与测试；Gallery 是可运行的完整示例。但文档里的短片段为了聚焦某个 API，可能省略 import、页面定义或宿主设置，例如迁移步骤中的 `HomePage`、扩展章节中依赖 `harmony_ui` 的第三方片段，以及需要应用自行添加 `flutter_localizations` 依赖的多语言片段。首次使用前请先按[快速开始](quickstart.md)在仓库根执行 `flutter pub get`；四个包目前还没有发布到 pub 或镜像站，不能直接按 `^0.1.0` 从包源安装到独立项目。

## 有没有完整示例？

有。`examples/gallery` 演示 `PlatformApp` 与 `PlatformHost` 双入口、6 个控件、2 个弹层、强制预览两种 kit、原生详情路由与输入状态保留，并包含 Widget 交互测试。运行方式见[快速开始](quickstart.md)与[路线图](roadmap.md)。
