# 主题、本地化、路由

> **安装说明：** 四个包尚未发布，当前通过仓库的 pub workspace 本地使用。

## 一句话总结

PlatformKit **不做统一的主题系统**。主题由原生壳和原生主题选项负责；本地化在 `PlatformHost` 模式下由宿主官方 App 负责，在 `PlatformApp` 模式下由当前 kit 的原生壳处理；路由交给原生 Navigator / Router。core 不定义自己的颜色、文字样式、`ThemeData` 或 `CupertinoThemeData`。

## 主题

### 为什么没有 `PlatformThemeData`

Material 有 `ThemeData` / `ColorScheme`，Cupertino 有 `CupertinoThemeData`，第三方套件（例如 `harmony_ui`）又有自己的主题 Provider。用一套自定义 token 去覆盖它们，既难以保持原生完整外观，也要持续跟随每个原生套件更新。PlatformKit 的取舍是：

- core 不定义主题类型，不读取也不改写宿主主题；
- 语义组件读取当前所在原生环境已有的主题与系统设置；
- 第三方主题 Provider 由第三方 kit 的原生壳或 Host Wrapper 负责接入。

### `PlatformHost` 模式：宿主完全拥有主题

应用继续使用官方 `MaterialApp(theme: ..., darkTheme: ..., themeMode: ...)`，全部参数原样保留。`PlatformHost` 只负责选择 kit 和提供语义组件作用域，不会插入另一套主题：

- `MaterialKit` 的控件读取宿主 `ThemeData`；
- `CupertinoKit` 的控件读取 Cupertino 主题。`MaterialApp` 本身为 Cupertino 控件提供必要的主题与本地化基础环境，其 Cupertino 主题由 `Theme.of(context)` 派生；可以在 `ThemeData.cupertinoOverrideTheme` 里覆盖 Cupertino 颜色等细节。
- 如果某个第三方 kit 的控件需要自己的原生 Provider（例如 `harmony_ui` 的 `OhosTheme`），该 kit 实现 `PlatformHostWrapper`，由 `PlatformHost` 在路由子树外调用 `wrapHost`。这只影响该 kit，不改变其他 kit 或 core。

## 亮暗模式

在 Host 模式下，亮暗选择由宿主负责（`themeMode`、`ThemeData.brightness` 等）；语义组件使用宿主与原生控件决定的外观。第三方 Provider 需要跟随亮暗时，由它的 `wrapHost` / 原生壳从上下文读取（例如 `MediaQuery.platformBrightnessOf(context)` 或宿主主题），实现方负责与宿主模式对齐。core 不提供全局或语义层的 `brightness` 配置。

## `PlatformApp` 模式：主题由 kit 的原生壳负责

`PlatformApp` 的共享参数中**没有** `theme`、`darkTheme` 或 `themeMode`。原因是 Material 与 Cupertino 的主题对象类型、层级和语义不同，强行用同一个参数接收会回到“自造统一主题”或“镜像所有原生参数”的老问题。

当前约定是：

- `PlatformApp` 交给 kit 的 `PlatformAppShell` 创建原生壳时，使用该壳的原生默认主题与原生能力；
- 第三方 kit 若需要自己的主题 Provider，可在它的 `PlatformAppShell.buildApp` 实现里安装（例如用 `OhosTheme` 包住原生应用内容）；
- **应用级主题选项当前未提供**：`PlatformApp` 使用对应原生壳的默认主题，不能向 Material 壳传 `ThemeData` 或向 Cupertino 壳传 `CupertinoThemeData`。需要自定义应用级主题时，使用 `PlatformHost` 模式，由宿主官方 App 管理主题。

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

这些值通过 `PlatformAppSpec` 传给 kit 的原生壳。当前实现把应用传入的 `localizationsDelegates`、`supportedLocales` 与 locale 回调原样传给原生 `MaterialApp` / `CupertinoApp`，不做额外的合并或去重；传入 `null` 时使用原生 App 的默认 delegates。需要显式支持多语言时，应用负责在列表中包含所需的全部 delegates，写法和普通 Flutter 应用一致：

```dart
import 'package:flutter/material.dart';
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
| 颜色、字体、形状、亮暗 | 宿主官方 App / `ThemeData` / `CupertinoThemeData` | kit 的原生壳与原生默认主题；不支持应用级主题参数 | 否 |
| 第三方主题 Provider | 第三方 kit 的 `PlatformHostWrapper` | 第三方 kit 的 `PlatformAppShell` | 否 |
| 本地化 delegate 与 locale | 宿主官方 App | `PlatformAppSpec` 传给壳，壳按原生应用处理 | 只传递 Flutter 已有类型 |
| 路由与页面转场 | 宿主自己的路由配置 | 壳创建的原生 `MaterialApp` / `CupertinoApp` 路由 | 否 |
| Navigator / Router 实例 | 宿主 | 壳创建后通过共享参数配置 | 否 |

## 当前边界

- `PlatformApp` 不使用 unified token，也不提供应用级主题参数；需要 `ThemeData` 与 `ThemeMode` 时使用 Host 模式。
- 第三方 kit 的主题 Provider 需要在 `PlatformAppShell` 或 `PlatformHostWrapper` 中自行安装，并自行跟随宿主亮暗模式。
- 本地化 delegates 原样传递，不合并、不去重；应用需要显式提供所有所需 delegates。

更多定制方式见[自定义与第三方 Kit](extending.md)。
