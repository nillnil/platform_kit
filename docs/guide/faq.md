# 常见问题

## 和 Flutter 内置的 `.adaptive` 控件是什么关系？

Flutter 内置的 adaptive 能力覆盖少量控件；PlatformKit 提供的是另一层可扩展的语义 API 与 kit 选择机制，用来解决页面组件选型、弹层、应用栏以及自定义实现的问题，不替代 Flutter 自身的 adaptive 支持。

内置 `.adaptive` 分支通常跟随 `Theme.of(context).platform`，且并非每个组件都有 adaptive 构造器。PlatformKit 则由 `PlatformApp` / `PlatformHost` 解析并安装 kit，业务只写 `PlatformButton` 等语义组件。两套机制可以在同一个项目中共存。

## 为什么语义组件不暴露原生控件的全部参数？

因为 PlatformKit 定义的是跨 kit 的共享语义，例如按钮的 `variant`、`size`、`loading`，而不是 `ElevatedButton` / `CupertinoButton` 参数表的并集。镜像所有参数会让 core 持续追随每套原生 API，也难以为第三方 kit 实现。

遇到原生专属需求时：

- 单次样式或行为调整用 `overrides`，见[定制单个组件](components.md#overrides-定制单个组件)；
- 整个应用统一替换时组装自定义 kit，见[自定义与第三方 Kit](extending.md)；
- 仍无法表达时，直接使用原生控件。

## 如何只改一个按钮，或只改一种组件？

- **只改一个调用点**：给该组件传入 `overrides`，例如 `MaterialButtonOptions(transform: ...)` 或 `CupertinoTextFieldOptions(build: ...)`。Options 只对所属 kit 生效，所以同一份页面可以同时写 Material 与 Cupertino 的 Options。
- **整个应用统一替换按钮**：创建一个沿用当前 kit id 的自定义 `PlatformKit`，用你的 Builder 替换 `PlatformButtonBuilder` 能力，其余能力保留。详见[替换单个能力](extending.md#替换内置-kit-的单个能力)。

## 为什么不统一主题？

Material、Cupertino 与第三方套件各有自己的主题模型。Host 模式下，应用自己的 `MaterialApp` 完全拥有主题，kit 只把对应组件安装到页面子树；App 模式下由各 kit 的原生壳负责主题。

`PlatformApp` 目前不接收应用级主题参数，Material / Cupertino 分支使用各自原生壳的默认主题。需要保留 `ThemeData`、`ThemeMode` 等配置时，使用 `PlatformHost`；需要自定义 kit 主题时，可以在自定义 `PlatformAppShell` 或 `PlatformHostWrapper` 中安装。片段见[主题、本地化、路由](theme-i18n-routing.md)。

## 已有 App 能只改配置就全部变成自适应吗？

不能。已有页面调用的是 `ElevatedButton` 等具体控件，PlatformKit 不会在运行期替换它们。推荐保留现有 `MaterialApp`，在 `builder` 中放入 `PlatformHost`，再逐页替换为 `PlatformButton` 等语义组件。需要结构组件时，`PlatformAppBar` 已经可以用于替代表面 AppBar，但需要配合原生页面骨架；目前不提供 `PlatformScaffold`。详见[从已有 App 迁移](migration.md)。

## 必须安装四个包吗？

不必须。只使用 Cupertino 时依赖 `platform_kit_core` 与 `platform_kit_cupertino`；只使用 Material 同理。两个第一方 kit 都需要时，推荐只依赖聚合包 `platform_kit`。第三方 kit 只需要依赖 `platform_kit_core` 和它自己的原生 UI 包。见[四个包与安装](packages.md)。

## 只放一个 kit 时，平台预设会报错吗？

不会。选择顺序是：`resolve` 的返回值优先；否则查询平台预设；预设未命中时使用 `fallback`；再否则如果 `kits` 只有一个元素，就使用这个唯一的 kit。只在 `kits` 放 `MaterialKit()` 的应用可以在所有平台运行。需要按平台切换多个 kit 而又没有预设命中时，再提供 `resolve` 或 `fallback`。见[App 与 Host 入口](app-and-host.md)。

## 为什么没有 PlatformScaffold？PlatformAppBar 怎么用？

页面骨架、标签页与底部导航和原生壳绑定较深，需要单独设计。目前提供 `PlatformAppBar`，它映射到 Material 的 `AppBar` 或 Cupertino 的 `CupertinoNavigationBar`，但仍需放进宿主页面的原生骨架：

```dart
// Material 页面。
Scaffold(
  appBar: const PlatformAppBar(title: '设置'),
  body: body,
);

// Cupertino 页面。
CupertinoPageScaffold(
  navigationBar: const PlatformAppBar(title: '设置', preferredHeight: 44),
  child: body,
);
```

可以按 `PlatformKitScope.of(context).id` 在少数页面壳组件中选择骨架，业务内容保持不变；完整示例见[PlatformAppBar](components.md#platformappbar)。

## 支持 HarmonyOS 吗？

仓库没有第一方 Harmony 适配包。第三方可以只依赖 `platform_kit_core` 与自己的原生 UI 包实现 kit：声明 kit id、提供控件 Builder / 弹层 Presenter / AppShell，并为自己的组件定义 Options。Host 模式下可用 `PlatformHostWrapper` 安装主题等 Provider。[扩展指南](extending.md)给出了接入示意；实际实现与 `harmony_ui` 版本由第三方包维护。

## 文档里的代码都能直接运行吗？

仓库内的四个发布包、`examples/gallery` 与 `tool/contract_suite` 都经过静态分析与测试；Gallery 是可运行的完整示例。文档中的短片段为了聚焦 API，可能省略 import、页面定义或宿主设置，例如 `HomePage`、第三方 Harmony 代码以及多语言示例需要的 `flutter_localizations` 依赖。完整可运行示例请先运行 Gallery。

## 有没有完整示例？

有。`examples/gallery` 支持 `PlatformApp` 与 `PlatformHost` 两种入口，可在 Web 上强制预览两种 kit，页面包含 8 个控件、2 个弹层、`overrides` 定制、原生详情路由与输入状态保留，并带有 Widget 交互测试。运行方式见[快速开始](quickstart.md)，部署说明见 [Gallery README](https://github.com/nillnil/platform_kit/blob/main/examples/gallery/README.md)。
