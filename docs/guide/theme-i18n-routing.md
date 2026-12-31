# 主题、本地化、路由

> **安装说明：** 四个包尚未发布，当前通过仓库的 pub workspace 本地使用。

## 一句话总结

主题使用各原生套件的主题类型：`ThemeData` 给 Material，`CupertinoThemeData` 给 Cupertino，第三方套件使用自己的主题 Provider。`PlatformHost` 模式由宿主官方 App 管理主题；`PlatformApp` 模式通过 `themeMode` 和各 kit 的主题参数配置主题，由 kit 的原生壳应用。本地化与路由同样交给原生 App / Navigator / Router。

## 主题

### 使用原生主题类型

PlatformKit 不定义统一的 `PlatformThemeData` 或颜色 token。Material 使用 `ThemeData` / `ColorScheme`，Cupertino 使用 `CupertinoThemeData`，第三方套件（例如 `harmony_ui`）使用自己的主题 Provider。约定如下：

- core 只传递 `themeMode`，不定义 `ThemeData` 或 `CupertinoThemeData`；
- 语义组件读取当前原生环境的主题与系统设置；
- 第一方 kit 接受各自的原生主题对象，第三方主题 Provider 由第三方 kit 的原生壳或 Host Wrapper 接入。

### `PlatformHost` 模式：宿主完全拥有主题

应用继续使用官方 `MaterialApp(theme: ..., darkTheme: ..., themeMode: ...)`，全部参数原样保留。`PlatformHost` 只负责选择 kit 和提供语义组件作用域，不会插入另一套主题：

- `MaterialKit` 的控件读取宿主 `ThemeData`；
- `CupertinoKit` 的控件读取 Cupertino 主题。`MaterialApp` 本身为 Cupertino 控件提供必要的主题与本地化基础环境，其 Cupertino 主题由 `Theme.of(context)` 派生；可以在 `ThemeData.cupertinoOverrideTheme` 里覆盖 Cupertino 颜色等细节。
- 如果某个第三方 kit 的控件需要自己的原生 Provider（例如 `harmony_ui` 的 `OhosTheme`），该 kit 实现 `PlatformHostWrapper`，由 `PlatformHost` 在路由子树外调用 `wrapHost`。这只影响该 kit，不改变其他 kit 或 core。

### 亮暗模式

- Host 模式：由宿主官方 App 的 `themeMode`、`ThemeData.brightness` 等控制。
- App 模式：`PlatformApp` / `PlatformApp.router` 的 `themeMode` 接受 `PlatformThemeMode.system`（默认）、`PlatformThemeMode.light`、`PlatformThemeMode.dark`，并写入 `PlatformAppSpec.themeMode` 交给当前 kit 的 `PlatformAppShell`。
- `MaterialAppShell` 将 `PlatformThemeMode` 映射为 Flutter 的 `ThemeMode`，配合 `theme` / `darkTheme` 生效；`CupertinoAppShell` 将 `theme` 传给 `CupertinoApp`，亮暗跟随系统与 Cupertino 原生行为。
- 第三方 Provider 需要跟随亮暗时，由 `wrapHost` / 原生壳从上下文读取（例如 `MediaQuery.platformBrightnessOf(context)` 或宿主主题）。

### `PlatformApp` 模式：通过 kit 配置主题

`PlatformApp` 本身只接收跨套件通用的 `themeMode`。具体主题在构造 kit 时传入：

- `MaterialKit(theme: ..., darkTheme: ...)` 接收 `ThemeData?`，由 `MaterialAppShell` 传给 `MaterialApp.theme` 与 `MaterialApp.darkTheme`；
- `CupertinoKit(theme: ...)` 接收 `CupertinoThemeData?`，由 `CupertinoAppShell` 传给 `CupertinoApp.theme`；
- 第三方 kit 在自身构造函数中接收自己的主题对象，并在 `PlatformAppShell.buildApp` 中应用；需要 Provider 时用它包住原生应用内容。

示例：

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platform_kit/platform_kit.dart';

final material = MaterialKit(
  theme: ThemeData.light(useMaterial3: true),
  darkTheme: ThemeData.dark(useMaterial3: true),
);
final cupertino = CupertinoKit(
  theme: const CupertinoThemeData(brightness: Brightness.light),
);

PlatformApp(
  kits: [material, cupertino],
  themeMode: PlatformThemeMode.dark,
  home: const HomePage(),
);
```

`theme` 与 `darkTheme` 都传 `null` 时使用对应原生壳的默认主题；只传其中一个时，另一侧同样使用原生默认值。

示例使用 `material_ui` 与 `cupertino_ui` 中的原生主题类型；独立应用直接 import 它们时，需要把对应包加入依赖，见[环境与原生 UI 包](packages.md#环境与原生-ui-包)。

继承第一方 kit 时可以通过 `super.theme`、`super.darkTheme` 保留主题参数：

```dart
final class CompanyMaterialKit extends MaterialKit {
  const CompanyMaterialKit({super.theme, super.darkTheme});

  @override
  PlatformButtonBuilder get buttonBuilder => const CompanyButtonBuilder();
}
```

## 本地化（i18n）

### `PlatformHost` 模式

沿用宿主官方 App 的 `localizationsDelegates`、`supportedLocales` 与 locale 回调，`PlatformHost` 不接管这些参数。如果迁移后页面用到需要 Cupertino 本地化的组件，按普通 Flutter 应用的做法在宿主 App 中加上相应 delegate 即可。

### `PlatformApp` 模式

`PlatformApp` 的共享参数包含：

- `locale`
- `localizationsDelegates`
- `supportedLocales`
- `localeListResolutionCallback`
- `localeResolutionCallback`

这些值通过 `PlatformAppSpec` 传给 kit 的原生壳。应用传入的 `localizationsDelegates`、`supportedLocales` 与 locale 回调会原样传给原生 `MaterialApp` / `CupertinoApp`，不做额外的合并或去重；传入 `null` 时使用原生 App 的默认 delegates。需要显式支持多语言时，在列表中包含所需的全部 delegates：

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:platform_kit/platform_kit.dart';

PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  home: const HomePage(),
);
```

`flutter_localizations` 来自 Flutter SDK，使用上述多语言示例时需在应用的 `pubspec.yaml` 中加入 `flutter_localizations: { sdk: flutter }`；PlatformKit 自身不依赖也不自动引入它。

## 路由

### `PlatformHost` 模式

宿主自己的路由、路由表和 Router 配置不变。页面仍用宿主的 `Navigator` / `Router` API 跳转；PlatformKit 只根据所在 kit 构建语义控件与命令式弹层。页面转场、返回手势、系统返回行为都属于宿主的原生壳。

### `PlatformApp` 普通模式

共享参数把原生 App 的常见路由参数交给壳：`home`、`routes`、`initialRoute`、`onGenerateRoute`、`onGenerateInitialRoutes`、`onUnknownRoute`、`navigatorKey`、`navigatorObservers`、`builder`。壳把这些值传给自己的原生 App 构造器。

### `PlatformApp.router` 模式

使用 `routerConfig`，不混用普通模式的路由字段：

```dart
PlatformApp.router(
  kits: const [MaterialKit(), CupertinoKit()],
  routerConfig: appRouter,
  title: 'PlatformKit Demo',
);
```

`appRouter` 是应用自己的 Router 配置。PlatformKit 不提供 `PlatformRouter`，也不替换 `Page` 的转场实现：在 Material 分支由 `MaterialApp.router` 的原生转场决定，在 Cupertino 分支由 `CupertinoApp.router` 决定。需要自定义 `Page` 转场时，按对应原生壳的 Router API 自定义。

### 没有 `PlatformPage` / `PlatformRoute`

目前不提供页面包装器。页面过渡动画、手势返回与 Navigator 栈行为跟随被选中的原生壳；如果需要为某个 kit 单独定制页面转场，直接写该 kit 的原生 `Page` / `PageRoute`。PlatformKit 没有在原生导航体系外再包一层。

## 归属对照表

| 关注点 | `PlatformHost` 模式 | `PlatformApp` 模式 | core 是否定义类型 |
|---|---|---|---|
| 颜色、字体、形状、亮暗 | 宿主官方 App / `ThemeData` / `CupertinoThemeData` | `themeMode` 交给壳；`MaterialKit` 接受 `theme` / `darkTheme`，`CupertinoKit` 接受 `theme` | 仅通用 `PlatformThemeMode` |
| 第三方主题 Provider | 第三方 kit 的 `PlatformHostWrapper` | 第三方 kit 的 `PlatformAppShell` | 否 |
| 本地化 delegate 与 locale | 宿主官方 App | `PlatformAppSpec` 传给壳，壳按原生应用处理 | 只传递 Flutter 已有类型 |
| 路由与页面转场 | 宿主自己的路由配置 | 壳创建的原生 `MaterialApp` / `CupertinoApp` 路由 | 否 |
| Navigator / Router 实例 | 宿主 | 壳创建后通过共享参数配置 | 否 |

## 使用约定

- `PlatformApp` 不使用统一 token；主题对象通过 `MaterialKit` / `CupertinoKit` 或自定义 kit 传入。
- 第三方 kit 的主题 Provider 需要在 `PlatformAppShell` 或 `PlatformHostWrapper` 中自行安装，并自行跟随宿主亮暗模式。
- 本地化 delegates 原样传递，不合并、不去重；应用需要显式提供所有所需 delegates。

更多定制方式见[自定义与第三方 Kit](extending.md)。
