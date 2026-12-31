# 从已有 App 迁移

PlatformKit 不替换 Flutter 自带的 `MaterialApp`、`Scaffold` 或具体控件，它提供另一组语义 API。迁移的目标是让页面不再关心当前使用哪套原生实现，而不是一次改完全部代码。

## 先了解三件事

1. **调用点需要改动。** `ElevatedButton(...)`、`CupertinoButton(...)` 是具体控件，`PlatformButton` 是另一个 API；只改 import 或主题不会让前者变成后者。
2. **语义参数不完全相同。** `PlatformButton` 提供 `variant`、`size`、`loading` 等共享语义；原生样式需要逐处判断是映射到语义参数、使用 `overrides`，还是保留原生控件。
3. **页面骨架与主题仍归属原生壳。** Host 模式保留你的 `MaterialApp`、主题、本地化与路由；切换到 `PlatformApp` 后，Cupertino 环境创建的是 `CupertinoApp`，依赖 Material 祖先的页面需要先处理。

因此推荐路径是：**保留现有 App 入口，先通过 `PlatformHost` 逐页迁移。**

## 第 1 步：在现有 MaterialApp 中放入 PlatformHost

保留 `MaterialApp` 的全部参数，只在 `builder` 中增加 `PlatformHost`：

```dart
import 'package:material_ui/material_ui.dart';
import 'package:platform_kit/platform_kit.dart';

MaterialApp(
  title: '旧应用',
  theme: ThemeData(/* ... */),
  darkTheme: ThemeData(/* ... */),
  themeMode: ThemeMode.system,
  home: const HomePage(),
  builder: (context, child) {
    return PlatformHost(
      kits: const [MaterialKit(), CupertinoKit()],
      child: child!,
    );
  },
);
```

示例使用独立的 `material_ui` 包中的 `MaterialApp` 与主题类型。存量应用可以继续使用原有的 Flutter 内置 UI 库完成迁移；新代码或希望消除弃用警告的项目可改用 `material_ui`，并把它加入直接依赖，见[环境与原生 UI 包](packages.md#环境与原生-ui-包)。

这一步不改变页面行为：`PlatformHost` 只在内层解析并安装当前 kit，供后续的 `Platform*` 组件与弹层使用。多个 `MaterialApp`（例如独立模块）需要分别在 `builder` 中接入。若 `PlatformHost` 不放在 `MaterialApp.builder`，要确保页面与弹层都位于它的子树内。

## 第 2 步：逐页替换高频组件

先替换参数差异较小的组件，例如 `PlatformButton`、`PlatformSwitch`、`PlatformSlider`、`PlatformCheckbox`、`PlatformActivityIndicator`；再处理文本输入、应用栏与弹层。

可以保留原生控件，同一页面允许同时出现 `PlatformButton` 与 `SegmentedButton`。对于单次定制，优先使用 `overrides`：

```dart
PlatformButton(
  label: '保存',
  onPressed: save,
  overrides: const <Object>[
    MaterialButtonOptions(transform: _shortenLabel),
  ],
);
```

`PlatformAppBar` 可用于替代页面顶部的 `AppBar`，但它不会创建页面骨架：Material 页面继续使用 `Scaffold(appBar: PlatformAppBar(...))`，Cupertino 页面使用 `CupertinoPageScaffold(navigationBar: PlatformAppBar(preferredHeight: 44, ...))`。页面骨架分支建议收敛在少数壳组件中，具体写法见[语义组件与定制](components.md#platformappbar)。

在 Widget 测试中，可以通过 `resolve` 直接指定目标 kit，或用 `debugDefaultTargetPlatformOverride` 在挂载前覆盖当前平台，以同时验证两个 kit：

```dart
PlatformHost(
  kits: const [MaterialKit(), CupertinoKit()],
  resolve: () => const CupertinoKit(),
  child: child,
);
```

## 第 3 步：处理旧包装组件

如果项目里已有自己的按钮或表单封装，有两种低风险做法：

- **只改内部实现**：保留旧组件名和页面调用，在它的 `build` 中组合 `PlatformButton` 等语义组件。
- **逐个替换调用点**：对暴露大量自定义参数、或必须保留原生样式的封装，直接改用语义组件、`overrides` 或原生控件。

不建议让旧包装同时接收两套原生参数并在内部做平台判断；那会把参数镜像问题搬到业务层。

## 第 4 步：评估是否切换到 PlatformApp

满足以下条件时，再考虑把入口换成 `PlatformApp`：

- 页面使用的结构组件能在两套原生壳下工作。当前可以用 `PlatformAppBar`，但没有 `PlatformScaffold`、标签页与底部导航等抽象；带 `Scaffold` 或 `TabBar` 的页面需要自行处理页面骨架，或继续停留在 Host 模式。
- 主题已按 kit 配好：`MaterialKit(theme: ..., darkTheme: ...)` 接收 `ThemeData`，`CupertinoKit(theme: ...)` 接收 `CupertinoThemeData`，`PlatformApp(themeMode: ...)` 控制 Material 壳的亮暗模式；需要沿用宿主的主题管理方式时继续使用 Host 模式。
- 页面在 Material 与 Cupertino 环境下都验证过布局、禁用态、弹层返回值与无障碍标签。

切换后：

```dart
PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  title: '旧应用',
  home: const HomePage(),
);
```

Host 模式本身是完整的长期接入方式，不是只能临时使用的过渡方案。

## 常见限制与应对

| 限制 | 影响 | 应对 |
|---|---|---|
| 没有 `PlatformScaffold`、标签页、底部导航 | 带页面骨架的旧页面不能原样切到 Cupertino 壳 | 保留 Host 模式；`PlatformAppBar` 放进对应的原生页面骨架，并把骨架分支收敛在壳组件 |
| 各 kit 的主题类型不同 | `ThemeData` 不能直接传给 `CupertinoKit` | 在 `MaterialKit` / `CupertinoKit` 构造时分别传入原生主题；需要宿主统一管理主题时保留 Host 模式 |
| 语义参数少于原生控件 | 高级样式不能一一对应 | 用 `overrides` 局部定制、保留原生控件，或继承 kit 替换能力 |
| 没有自动迁移工具 | 调用点需要手动替换或通过业务层薄包装 | 按页面分批迁移 |
| 第三方 kit 能力可能不全 | 调用时抛 `PlatformCapabilityMissing` | 限定在已实现的能力范围，或补齐能力与 Options |

## 迁移检查清单

- [ ] 每个 `MaterialApp` 的 `builder` 都已放入 `PlatformHost`，页面与弹层在其子树内；
- [ ] 已迁移页面调用 `Platform*` 组件；有意保留的原生控件有明确理由；
- [ ] 需要定制的地方优先评估了 `overrides`，没有为了局部外观复制整个 kit；
- [ ] 每个已迁移页面在 Material 与 Cupertino 环境下都验证过布局、禁用态、错误态、弹层返回值与无障碍；
- [ ] 若切换到 `PlatformApp`，已处理没有 `PlatformScaffold` 的页面骨架，并在对应 kit 中配置主题与 `themeMode`；
- [ ] 需要统一替换行为时，已按 kit 能力方式实现，没有在页面里重新写平台判断。

## 常见疑问

**能否让 `PlatformHost` 自动改写页面里的 `ElevatedButton`？**
不能。Dart 与 Flutter 没有在运行期替换其他包控件构造器的机制；必须修改调用点或使用代码改写工具。

**如果只改 import，页面能编译吗？**
不能。控件类型、构造参数、返回类型和依赖的祖先都不同；旧页面需要逐处迁移。

**只使用 Material 一个 kit，还值得迁移吗？**
如果已经确定只面向 Material，可以直接使用原生 Material 组件。如果需要统一页面语义、未来接入 Cupertino 或第三方 kit，则可以从 `PlatformHost` + 少量核心组件开始。
