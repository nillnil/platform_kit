# PlatformKit

> 写一次语义，按运行环境交给原生组件。

**当前状态：v0.2.0 已在仓库内实现，尚未发布到 pub 或镜像站。** 四个发布包、Gallery、共享契约测试与文档都在本仓库中，可以通过 pub workspace 在本地运行和验证；在正式发布前，独立项目不能通过包源安装。

## 它解决什么问题

Flutter 的 `.adaptive` 构造器只覆盖少量控件。PlatformKit 提供一层可扩展的语义 API：业务页面写 `PlatformButton`、`PlatformTextField`、`PlatformAppBar`、`showPlatformDialog`，由运行环境选中的 **kit** 提供 Material、Cupertino 或第三方实现。同一套页面代码可以在不同原生壳下工作，也可以通过 `overrides` 或自定义 kit 做局部与全局定制。

```text
业务页面
  └─ PlatformButton / PlatformTextField / PlatformAppBar / showPlatformDialog ...
       └─ platform_kit_core
            ├─ 读取当前平台与显式选择规则
            ├─ 选择 kit（supports / resolve / fallback）
            └─ 调用 kit 能力（控件 Builder / 弹层 Presenter / App 壳）
                 ├─ platform_kit_material  → Material 控件与 MaterialApp
                 ├─ platform_kit_cupertino → Cupertino 控件与 CupertinoApp
                 └─ 第三方 kit              → 由第三方包实现同一组契约
```

## 最小示例

```dart
import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';

void main() {
  runApp(
    const PlatformApp(
      kits: [MaterialKit(), CupertinoKit()],
      title: 'PlatformKit Demo',
      home: Center(
        child: PlatformButton(label: '继续', onPressed: _continue),
      ),
    ),
  );
}

void _continue() {
  // 业务逻辑。
}
```

每个 kit 通过无参 `supports()` 判断是否匹配当前环境；应用可传 `resolve` 显式选择 kit，或用 `fallback` 兜底。选择顺序与 ColorOS / HyperOS 示例见 [App 与 Host 入口](guide/app-and-host.md#平台选择与显式选择)。App 模式的主题通过 `MaterialKit(theme: ..., darkTheme: ...)`、`CupertinoKit(theme: ...)` 与 `PlatformApp(themeMode: ...)` 配置，详见[主题、本地化、路由](guide/theme-i18n-routing.md)。

已有 `MaterialApp` 的应用不必更换入口，在 `builder` 中放入 `PlatformHost` 即可逐步替换页面组件：

```dart
MaterialApp(
  builder: (context, child) => PlatformHost(
    kits: const [MaterialKit(), CupertinoKit()],
    child: child!,
  ),
  home: const HomePage(),
);
```

## 四个包

| 包 | 角色 | 入口 |
|---|---|---|
| `platform_kit_core` | 语义 API、入口、平台解析、能力契约与 `overrides` 基类 | `package:platform_kit_core/platform_kit_core.dart`；kit 作者使用 `kit.dart` |
| `platform_kit_material` | Material 实现：`MaterialKit`、`MaterialAppShell`、8 个控件 Builder、2 个弹层 Presenter 及对应 Options | `package:platform_kit_material/platform_kit_material.dart` |
| `platform_kit_cupertino` | Cupertino 实现：`CupertinoKit`、`CupertinoAppShell`、8 个控件 Builder、2 个弹层 Presenter 及对应 Options | `package:platform_kit_cupertino/platform_kit_cupertino.dart` |
| `platform_kit` | 聚合包：依赖并重导出以上三个包 | `package:platform_kit/platform_kit.dart` |

两个第一方 kit 都需要时使用聚合包；只需要一种风格时安装 core 与对应的适配包。详细组合与版本规则见[四个包与安装](guide/packages.md)。

## 组件与入口

| 能力 | API |
|---|---|
| 按钮 | `PlatformButton`、`PlatformIconButton` |
| 输入与选择 | `PlatformTextField`、`PlatformSwitch`、`PlatformSlider`、`PlatformCheckbox` |
| 结构与应用栏 | `PlatformAppBar` |
| 状态指示 | `PlatformActivityIndicator` |
| 命令式弹层 | `showPlatformDialog<T>`、`showPlatformActionSheet<T>` |
| 应用入口 | `PlatformApp` / `PlatformApp.router`、`PlatformHost` |

每个第一方 kit 提供 App 壳、8 个控件 Builder 与 2 个弹层 Presenter，共 11 项能力。第三方 kit 在 Host 模式下还可以提供 `PlatformHostWrapper` 安装自己的 Provider。完整签名与行为见[语义组件与定制](guide/components.md)和[自定义与第三方 Kit](guide/extending.md)。

## 定制方式

- **单次或单页面定制**：给任意语义组件或弹层传入 `overrides`，放入当前 kit 的 Options，例如 `MaterialButtonOptions` 或 `CupertinoTextFieldOptions`。`transform` 先改写 Spec，`build` / `present` 再包裹或替换默认实现；不匹配当前 kit 的 Options 会被忽略。示例见[语义组件与定制](guide/components.md#overrides-定制单个组件)。
- **跨应用统一替换**：继承 `MaterialKit` / `CupertinoKit`，覆写对应的能力 getter，页面代码保持不变。步骤见[自定义与第三方 Kit](guide/extending.md)。

## 当前边界

- 不提供统一的主题 token 或 `PlatformThemeData`：Host 模式由宿主 App 管理主题；App 模式用 `themeMode` 与 `MaterialKit(theme: ..., darkTheme: ...)`、`CupertinoKit(theme: ...)` 配置主题。详见[主题、本地化、路由](guide/theme-i18n-routing.md)。
- 提供 `PlatformAppBar`，但未提供 `PlatformScaffold`、标签页、底部导航等组件；`PlatformAppBar` 需要放入宿主或 kit 对应的原生页面骨架（`Scaffold` / `CupertinoPageScaffold`）。
- 不镜像原生控件的全部参数；特殊需求请使用 `overrides`、原生控件或自定义能力。
- 仓库内不提供 Harmony 第一方实现；[扩展指南](guide/extending.md)中的 Harmony 片段是第三方接入示意。

## 本地运行与校验

```powershell
flutter pub get
dart tool/verify.dart
cd examples/gallery
flutter run -d chrome
flutter run -d chrome --dart-define=PLATFORM_KIT_PREVIEW=cupertino
flutter run -d chrome --dart-define=PLATFORM_KIT_USE_HOST=true
```

`tool/verify.dart` 依次检查格式、静态分析、导出边界、文档链接、全部测试、Gallery 测试与 Web release 构建。部署 Gallery 时复制 `build/web/`；挂在 `/gallery/` 子路径时使用 `flutter build web --release --base-href /gallery/` 构建。

## 文档导航

1. [快速开始](guide/quickstart.md)：安装选择、最小应用、预览与本地运行。
2. [四个包与安装](guide/packages.md)：包组合、本地 workspace 与发布顺序。
3. [App 与 Host 入口](guide/app-and-host.md)：入口选择、平台解析、预览与缺失能力诊断。
4. [语义组件与定制](guide/components.md)：组件列表、参数、`overrides` 与页面骨架用法。
5. [主题、本地化、路由](guide/theme-i18n-routing.md)：哪些交给宿主或原生壳，哪些由 kit 处理。
6. [从已有 App 迁移](guide/migration.md)：保留宿主逐步替换，以及切换 `PlatformApp` 前的检查项。
7. [自定义与第三方 Kit](guide/extending.md)：实现能力、Options、解析规则与第三方 kit。
8. [常见问题](guide/faq.md)与[路线图](guide/roadmap.md)。
