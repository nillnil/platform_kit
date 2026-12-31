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
| 主题 | 通过 `themeMode` 与 `MaterialKit` / `CupertinoKit` 的主题参数配置 | 由宿主官方 App 与原位主题负责 |
| 前置要求 | kit 必须提供 `PlatformAppShell` | 不需要 App 壳；有 `PlatformHostWrapper` 时自动调用 |

共同点：

- 用同一套规则根据当前平台与显式配置选择 kit；
- 都挂载 `PlatformKitScope`，让页面和命令式弹层能找到当前 kit；
- 都校验 `kits`：空列表抛 `ArgumentError`；都支持 `kits`、`resolve` 与 `fallback`。

## 平台选择与显式选择

每个 Kit 都通过无参的 `supports()` 声明自己是否匹配当前环境。第一方 Kit 的匹配规则为：

| 运行环境（`TargetPlatform`） | 返回 `true` 的第一方 Kit |
|---|---|
| `iOS`、`macOS` | `CupertinoKit` |
| `Android`、`Windows`、`Linux`、`Fuchsia` | `MaterialKit` |
| Web | 跟随浏览器所在宿主平台的 `TargetPlatform`，使用上面同一张表；没有单独的 Web 平台枚举值 |

`PlatformKit.supports()` 是每个 Kit 必须实现的抽象方法，不接收环境参数。实现时可以直接使用 Flutter 的 `defaultTargetPlatform`、`kIsWeb`，也可以读取 Kit 自己保存的配置或检测结果。按厂商、ROM 或 Web 环境细分时，把判断条件放进 Kit 的 `supports()`。

`PlatformKit.id` 是可选的 `String`，只用于诊断或配置持久化，不参与选择；常用值见 `PlatformKitIds.material`、`PlatformKitIds.cupertino`。

### 选择顺序（两个入口完全相同）

1. 校验 `kits` 非空；空列表抛 `ArgumentError`。
2. 如果提供了 `resolve`，调用无参的 `resolve()`；返回值非空就直接使用。
3. 否则按 `kits` 的顺序，使用第一个 `kit.supports()` 为真的 Kit。
4. 没有匹配时，若有 `fallback`，使用它。
5. 仍然没有时，若 `kits` 只有一个元素，使用它（单 Kit 规则优先于“没有平台匹配就报错”）。
6. 都不满足则抛出 `StateError`，错误信息包含当前平台、候选 Kit 的诊断名称（`id` 或类型名），并提示使用 `resolve` 或 `fallback`。

多个 Kit 命中当前平台时，`kits` 中靠前的优先。可以把更具体的品牌 Kit 放在通用的 `MaterialKit` 之前，并让它只在自身条件成立时匹配。例如应用启动前检测 OEM，把结果作为是否启用的配置传入 Kit：

```dart
final class ColorOsKit extends MaterialKit {
  const ColorOsKit({required this.active});

  final bool active;

  @override
  bool supports() => active && super.supports();

  // 在这里覆写 buttonBuilder 等 getter 提供品牌组件。
}

final bool isColorOs = detectOem() == 'coloros'; // 由应用或 Kit 包提供同步检测。

PlatformApp(
  kits: [ColorOsKit(active: isColorOs), const MaterialKit(), const CupertinoKit()],
  home: const HomePage(),
);
```

`PlatformApp` 与 `PlatformHost` 在挂载时完成选择，并在 `kits`、`resolve` 或 `fallback` 变化时重新选择；这三者未变化的普通父组件重建不会重复调用 `resolve()`。如果每次 `build` 都创建新的 `resolve` 闭包，闭包身份变化也会触发重新选择。运行时切换规则时，请改变这些参数或重建入口。

### 用 `resolve` 显式选定任意 Kit

`resolve` 是应用控制“实际运行哪个 Kit”的统一入口，不接收 `BuildContext` 或环境参数。它可以在内部读取应用配置、启动前得到的检测结果或业务开关，并返回任意 `PlatformKit`；返回 `null` 时继续按 `supports()` 匹配。ColorOS、HyperOS 与原生 Android 的 `TargetPlatform` 都是 `android`，实际使用哪个 Kit 由应用或 Kit 包自己的配置与检测决定：

```dart
const material = MaterialKit();
const cupertino = CupertinoKit();
final bool isColorOs = detectOem() == 'coloros';
final brandKit = ColorOsKit(active: isColorOs);
final bool forceCupertino = loadPreviewFlag();

PlatformApp(
  kits: [brandKit, material, cupertino],
  resolve: () {
    if (forceCupertino) {
      return cupertino; // 按业务规则强制使用 Cupertino。
    }
    if (isColorOs) {
      return brandKit; // 品牌/ROM 检测由应用或 Kit 包负责。
    }
    return null; // 交回 supports() 匹配。
  },
  home: const HomePage(),
);
```

`resolve` 可以只覆盖某一个平台，也可以用于业务开关或设备厂商、ROM 判断。它不会在每次 `build` 时调用；输入变化时请更新 `resolve`、`kits` 或 `fallback`。

## 使用 `PlatformApp`

```dart
import 'package:platform_kit/platform_kit.dart';

PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  title: 'PlatformKit Demo',
  home: const DemoPage(),
);
```

`PlatformApp` 完成 kit 选择后，从当前 kit 获取 `PlatformAppShell` 能力，把共享参数打包为 `PlatformAppSpec`，由壳创建并返回原生 App：

```text
PlatformApp（参数 + kits）
  → 解析 kit
  → PlatformKitScope（当前 kit）
  → PlatformAppShell.buildApp(context, spec)
       ├─ MaterialAppShell → MaterialApp(...)
       ├─ CupertinoAppShell → CupertinoApp(...)
       └─ 第三方壳 → 第三方原生 App
```

`PlatformAppSpec` 只包含共享 App 参数，不包含 `kits`、`resolve`、`fallback` 这类选择参数。共享参数包括：`title`、`home`、`routes`、`initialRoute`、`onGenerateRoute`、`onGenerateInitialRoutes`、`onUnknownRoute`、`navigatorKey`、`navigatorObservers`、`builder`、`locale`、`localizationsDelegates`、`supportedLocales`、`localeListResolutionCallback`、`localeResolutionCallback`、`debugShowCheckedModeBanner`、`restorationScopeId`、`themeMode`。`PlatformApp.router` 使用同一套选择参数与 `routerConfig`，不提供普通模式的路由字段。

`builder`、`navigatorKey`、本地化回调等参数通过 `PlatformAppSpec` 传给原生壳。`MaterialAppShell` 会把 `builder` 的内容包在 `Material` 中（因此页面即使没有 `Scaffold` 也有 Material 祖先），`CupertinoAppShell` 不做这层额外包装。

### App 模式的边界

- `PlatformApp` 在 iOS / macOS 上用 `CupertinoApp`。因此页面必须是能在没有 Material 祖先的壳里工作的页面；依赖 `Scaffold`、`Material` 祖先、Material 专属 API 或 Material 本地化的旧页面不能直接搬过去。Android 等 Material 分支的 `MaterialAppShell` 会自动补 `Material` 包装，但这只解决 Material 分支的祖先问题。`PlatformAppBar` 已可用于替代表层 AppBar，但需要与原生页面骨架配合；目前还没有 `PlatformScaffold` 等结构组件，所以带 `Scaffold` 的存量应用优先用 `PlatformHost` 做渐进迁移。
- `PlatformApp` 通过 `themeMode` 以及 kit 构造参数配置主题：`MaterialKit(theme: ..., darkTheme: ...)`、`CupertinoKit(theme: ...)`。完整示例见[主题、本地化、路由](theme-i18n-routing.md)。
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

如果某个第三方 kit 的控件需要原生 InheritedWidget Provider（例如 `harmony_ui` 的 `OhosTheme`），该 kit 可以覆写 `hostWrappers` getter 返回 `PlatformHostWrapper` 列表；`PlatformHost` 会按列表顺序调用每个 `wrapHost(context, child)`，把 Provider 包在路由子树外。普通第一方 kit 不需要额外的 `PlatformHostWrapper`。示意代码见[自定义与第三方 Kit](extending.md)。

## 能力缺失时

- 用 `PlatformApp` 但选中的 kit 没有 `PlatformAppShell`（例如第三方 kit 只面向 Host）：抛出 `PlatformCapabilityMissing`，错误包含 kit 名称（可选 id 或类型名）与缺失能力类型；改用 `PlatformHost`，或为 kit 补上 `PlatformAppShell`。
- 某个 kit 没有实现即将用到的控件/弹层能力：在调用那个语义组件时抛出 `PlatformCapabilityMissing`，不会静默回退到 Material 或 Cupertino。
- 平台选择找不到 kit：在构建入口时抛出 `StateError`，按提示添加 `resolve`、`fallback` 或补齐 `kits`。

## 预览与测试覆盖

两种入口都接受 `kits` / `resolve` / `fallback`。在 Widget 测试中，可以在挂载前使用 `debugDefaultTargetPlatformOverride` 指定当前平台，或者传 `resolve: () => const CupertinoKit()` 直接选定目标 Kit；测试结束后记得把 `debugDefaultTargetPlatformOverride` 还原为 `null`。不要用全局可变状态保存当前 Kit；Kit 由 `PlatformKitScope` 从 `kits`/选择结果提供，同一进程内不同测试、不同子树可以拥有不同选择。

Gallery 提供构建期开关用于手动预览：`--dart-define=PLATFORM_KIT_PREVIEW=material` 或 `cupertino` 固定预览 Kit，`--dart-define=PLATFORM_KIT_USE_HOST=true` 切换到 Host 入口。这些开关由 Gallery 自己解析并装配入口，不属于库的 API。
