# App 与 Host 入口

> **安装说明：** 四个包尚未发布，当前通过仓库的 pub workspace 本地使用。

## 两个入口，一套解析规则

PlatformKit 同时提供 `PlatformApp` 与 `PlatformHost`。它们解决的是两个不同阶段的问题：

| | `PlatformApp` / `PlatformApp.router` | `PlatformHost` |
|---|---|---|
| 谁拥有 App 壳 | 被选中的 kit 通过 `PlatformAppShell` 创建原生壳 | 应用自己的官方 `MaterialApp`（或其他宿主） |
| 适用场景 | 新应用；或页面不依赖 Material 外壳的存量应用 | 已有 `MaterialApp` 的渐进迁移；需要完全掌控官方 App 参数 |
| App 级参数 | 共享语义参数 + 原生壳默认值 | 全部由官方 App 原样提供 |
| 路由形态 | 普通模式或 `.router` 模式 | 宿主自己的 `routes` / `onGenerateRoute` / `routerConfig` |
| 主题 | kit 原生壳的默认主题；不支持应用级主题参数 | 由宿主官方 App 与原位主题负责 |
| 前置要求 | kit 必须提供 `PlatformAppShell` | 不需要 App 壳；有 `PlatformHostWrapper` 时自动调用 |

共同点：

- 用同一个解析器根据 `PlatformEnvironment` 选择 kit；
- 都挂载 `PlatformKitScope`，让页面和命令式弹层能找到当前 kit；
- 都校验 `kits`：空列表或重复的 `PlatformKitId` 抛 `ArgumentError`。

## 平台预设归属

core 保留平台预设，不需要应用每次都写映射：

| 运行环境（`TargetPlatform`） | 预设 kit id |
|---|---|
| `iOS`、`macOS` | `cupertino` |
| `Android`、`Windows`、`Linux`、`Fuchsia` | `material` |
| web | 跟随浏览器所在宿主的 `TargetPlatform`，使用上面同一张表；没有单独的 Web 平台枚举值 |

`PlatformEnvironment.isWeb` 只是环境能力标记，不参与默认选择，但会传给 `resolve` 供自定义规则使用。core 为 `cupertino` / `material` 提供预设 id；第三方自定义 id（例如 `ohos`）不在预设表里，需要通过 `resolve` 显式返回，或者复用内置 id 并承担对应责任。

### 选择顺序（两个入口完全相同）

1. 校验 `kits` 非空且每个 `PlatformKitId` 最多出现一次；空列表与重复 id 抛 `ArgumentError`。
2. 计算 `env = environment ?? PlatformEnvironment.current()`；默认取当前 `defaultTargetPlatform` 等运行环境信息。
3. 如果提供了 `resolve`，调用 `resolve(env)`；返回值非空就直接使用（显式规则优先于一切预设）。
4. 否则按 `env.platform` 查预设 id，在 `kits` 中找到相同 id 的 kit，命中则使用。
5. 预设没命中时，若有 `fallback`，使用它。
6. 仍然没有时，若 `kits` 只有一个元素，使用它（单 kit 规则优先于“预设未命中就报错”）。
7. 都不满足则抛出 `StateError`，错误信息包含环境、期望 id、可用 id 与处理建议。

一个示例：

```dart
const material = MaterialKit();
const cupertino = CupertinoKit();

PlatformApp(
  kits: [material, cupertino],
  resolve: (env) {
    if (env.isWeb) {
      return cupertino; // Web 上强制 Cupertino；其他平台交给预设。
    }
    return null;
  },
  home: const HomePage(),
);
```

`environment` 可以用于测试或预览（见[快速开始](quickstart.md)）；`resolve` 可以只覆盖某一个平台，也可以用于识别 core 不知道的第三方平台。

## 使用 `PlatformApp`

```dart
import 'package:platform_kit/platform_kit.dart';

PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  title: 'PlatformKit Demo',
  home: const DemoPage(),
);
```

`PlatformApp` 不自己判断平台然后 `if (iOS) CupertinoApp else MaterialApp`。它完成 kit 选择后，从当前 kit 获取 `PlatformAppShell` 能力，把共享参数打包为 `PlatformAppSpec`，由壳自己创建并返回原生 App：

```text
PlatformApp（参数 + kits）
  → 解析 kit
  → PlatformKitScope（当前 kit）
  → PlatformAppShell.buildApp(context, spec)
       ├─ MaterialAppShell → MaterialApp(...)
       ├─ CupertinoAppShell → CupertinoApp(...)
       └─ 第三方壳 → 第三方原生 App
```

`PlatformAppSpec` 只包含共享 App 参数，不包含 `kits`、`resolve`、`fallback`、`environment` 这类选择参数。共享参数限于：`title`、`home`、`routes`、`initialRoute`、`onGenerateRoute`、`onGenerateInitialRoutes`、`onUnknownRoute`、`navigatorKey`、`navigatorObservers`、`builder`、`locale`、`localizationsDelegates`、`supportedLocales`、`localeListResolutionCallback`、`localeResolutionCallback`、`debugShowCheckedModeBanner`、`restorationScopeId`。`PlatformApp.router` 使用同一套选择参数与 `routerConfig`，不提供普通模式的路由字段。

`builder`、`navigatorKey`、本地化回调等参数通过 `PlatformAppSpec` 传给原生壳。当前实现中，`MaterialAppShell` 会把 `builder` 的内容包在 `Material` 中（因此页面即使没有 `Scaffold` 也有 Material 祖先），`CupertinoAppShell` 不做这层额外包装；这一差异由共享集成测试覆盖。

### App 模式的边界

- `PlatformApp` 在 iOS / macOS 上用 `CupertinoApp`。因此页面必须是能在没有 Material 祖先的壳里工作的页面；依赖 `Scaffold`、`Material` 祖先、Material 专属 API 或 Material 本地化的旧页面不能直接搬过去。Android 等 Material 分支的 `MaterialAppShell` 会自动补 `Material` 包装，但这只解决 Material 分支的祖先问题。`PlatformAppBar` 已可用于替代表层 AppBar，但需要与原生页面骨架配合；目前还没有 `PlatformScaffold` 等结构组件，所以带 `Scaffold` 的存量应用优先用 `PlatformHost` 做渐进迁移。
- `PlatformApp` 不提供应用级主题参数。它调用壳时使用原生壳与原生默认主题；应用级主题选项如何暴露保留为后续设计议题，见[主题、本地化、路由](theme-i18n-routing.md)。
- 路由交给壳的原生 Navigator / Router，页面转场由原生壳决定。没有 `PlatformPage`、`PlatformRoute` 或页面转场适配层。

## 使用 `PlatformHost`

已有基于 `MaterialApp` 的应用不需要重建入口，也不需要交出 `title`、`theme`、路由、本地化等参数。只需要在官方 `MaterialApp.builder` 里包一层：

```dart
MaterialApp(
  title: '现有应用',
  theme: ThemeData(...),
  darkTheme: ThemeData(...),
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

`MaterialApp.builder` 的 `child` 是包住 Navigator / Router 的焦点与路由子树；`home`、`routes` 或 `routerConfig` 存在时它非空。把 `PlatformHost` 放在这里，页面 push 出来的弹层都在 `PlatformHost` 的子树里，所以 `showPlatformDialog` / `showPlatformActionSheet` 能通过 `context` 找到当前 kit。若某个宿主不提供路由、导致 `child` 为 `null`，需要自行提供路由子树后再包 `PlatformHost`。

如果是普通路由应用，页面里的 `Navigator.push` 等仍由宿主标准 API 负责；PlatformKit 只接管语义组件的实现与命令式弹层。`showPlatformDialog` 内部通过 `Navigator.of(context)` 对应的覆盖层显示原生对话框。

### Host 模式下的 iOS

在 Android 与 iOS 共用的 `MaterialApp` 里，iOS 侧仍然是 `MaterialApp` 外壳，不会换成 `CupertinoApp`；但 `CupertinoKit` 的语义组件会创建 Cupertino 控件、Cupertino 对话框或操作表。`MaterialApp` 本身提供 Cupertino 控件需要的主题、滚动、文字方向与本地化等基础环境，并支持通过 `ThemeData.cupertinoOverrideTheme` 调整 Cupertino 主题。代价是 App 级外观不是完整 `CupertinoApp`；换来的是应用不改入口即可渐进迁移。

### Host 与原生 Provider

如果某个第三方 kit 的控件需要原生 InheritedWidget Provider（例如 `harmony_ui` 的 `OhosTheme`），该 kit 可以实现 `PlatformHostWrapper` 能力；`PlatformHost` 检测到后会按 `capabilities` 的声明顺序调用每个 `wrapHost(context, child)`，把 Provider 包在路由子树外。普通第一方 kit 不需要额外的 `PlatformHostWrapper`。示意代码见[自定义与第三方 Kit](extending.md)。

## 能力缺失时

- 用 `PlatformApp` 但选中的 kit 没有 `PlatformAppShell`（例如第三方 kit 只面向 Host）：抛出 `PlatformCapabilityMissing`，错误包含 kit id 与缺失能力类型；改用 `PlatformHost`，或为 kit 补上 `PlatformAppShell`。
- 某个 kit 没有实现即将用到的控件/弹层能力：在调用那个语义组件时抛出 `PlatformCapabilityMissing`，不会静默回退到 Material 或 Cupertino。
- 平台解析找不到 kit：在构建入口时抛出 `StateError`，按提示添加 `resolve`、`fallback` 或补齐 `kits`。

## 预览与测试覆盖

两种入口都接受 `environment`（`PlatformEnvironment` 重写）与 `kits` / `resolve` / `fallback`。把 `environment` 固定为某个平台，就可以在同一台设备或同一个 widget test 中渲染并断言目标分支。不要用全局可变状态保存当前 kit；kit 由 `PlatformKitScope` 从 `kits`/解析结果提供，同一进程内不同测试、不同子树可以拥有不同选择。

Gallery 另外提供构建期开关用于手动预览：`--dart-define=PLATFORM_KIT_PREVIEW=material` 或 `cupertino` 固定 kit，`--dart-define=PLATFORM_KIT_USE_HOST=true` 切换到 Host 入口。它们只是 Gallery 自己构造 `PlatformEnvironment` / 装配方式的示例，不属于库的 API。
