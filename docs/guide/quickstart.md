# 快速开始

> **安装说明：** 四个包当前尚未发布到 pub 或镜像站。在仓库中按 [仓库根 README](https://github.com/nillnil/platform_kit#readme) 使用 pub workspace 运行；下面“发布后依赖”的片段要等正式发布后才能写进独立项目。

## 读完这一页你会得到什么

一个使用 `PlatformApp` 的最小应用：同一个 `DemoPage` 在 Android / Windows / Linux / Fuchsia 上由 `MaterialKit` 渲染，在 iOS / macOS 上由 `CupertinoKit` 渲染。页面里没有平台判断，也不依赖 `Scaffold` 或 Material 专属祖先。

## 先选包

依赖入口（只引入需要的包）：

| 你的情况 | 安装的包 | 引入的入口 |
|---|---|---|
| 两个第一方 kit 都要用 | 聚合包 `platform_kit` | `package:platform_kit/platform_kit.dart` |
| 只要 Cupertino | `platform_kit_core` + `platform_kit_cupertino` | `package:platform_kit_cupertino/platform_kit_cupertino.dart` |
| 只要 Material | `platform_kit_core` + `platform_kit_material` | `package:platform_kit_material/platform_kit_material.dart` |

详细的包结构、版本规则与发布顺序见[四个包与安装](packages.md)。安装时使用镜像站：

```powershell
$env:PUB_HOSTED_URL = "https://pub-web.flutter-io.cn/"
```

正式发布到包源后，聚合包的 `pubspec.yaml` 依赖可以写成：

```yaml
dependencies:
  flutter:
    sdk: flutter
  platform_kit: ^0.2.0
```

## 最小应用

```dart
import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';

void main() {
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PlatformApp(
      kits: const [MaterialKit(), CupertinoKit()],
      title: 'PlatformKit Demo',
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  bool _enabled = true;
  String _result = '尚未操作';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('当前状态：${_enabled ? "已开启" : "已关闭"}'),
          PlatformSwitch(
            value: _enabled,
            semanticLabel: '示例开关',
            onChanged: (value) => setState(() => _enabled = value),
          ),
          PlatformButton(
            label: '删除这条记录',
            variant: PlatformButtonVariant.destructive,
            onPressed: () async {
              final confirmed = await showPlatformDialog<bool>(
                context: context,
                title: '删除这条记录？',
                message: '此操作不可撤销。',
                actions: const [
                  PlatformAction<bool>(
                    label: '取消',
                    value: false,
                    role: PlatformActionRole.cancel,
                  ),
                  PlatformAction<bool>(
                    label: '删除',
                    value: true,
                    role: PlatformActionRole.destructive,
                  ),
                ],
              );
              if (!mounted) return;
              setState(() {
                _result = confirmed == true ? '已确认删除' : '已取消或关闭';
              });
            },
          ),
          Text(_result),
        ],
      ),
    );
  }
}
```

## 这段代码会发生什么

1. `runApp` 运行 `PlatformApp`。入口根据 `kits` 与当前平台选择 kit：在 Android 上 `MaterialKit.supports()` 为真，在 iOS 上 `CupertinoKit.supports()` 为真，因此分别选中对应的 kit。传入 `resolve` 时，它的非空返回值优先。
2. 被选中的 kit 通过 `PlatformAppShell` 能力创建自己的原生壳：Material 分支是 `MaterialApp`，Cupertino 分支是 `CupertinoApp`。`title`、`home` 等共享 App 参数由 `PlatformAppSpec` 传进去。
3. `DemoPage` 里的 `PlatformSwitch`、`PlatformButton` 和 `showPlatformDialog` 从上下文里拿到当前 kit，分别调用对应能力实现——Material 分支用 Material 控件与对话框，Cupertino 分支用 Cupertino 控件与对话框。
4. `showPlatformDialog<bool>` 返回弹层关闭前的值：确认时是 `true`，取消或关闭时是 `false` 或 `null`，页面按 `confirmed == true` 判断。

这里没有 `PlatformScaffold`，页面也不使用 `Scaffold`、`Material`、`MaterialLocalizations` 或主题相关的 Material API，因此它能在两种原生壳下工作。第一方 `MaterialAppShell` 会在 `builder` 内容外自动包一层 `Material`；`CupertinoAppShell` 不添加这层包装。如果页面依赖 `Scaffold` 或 Material 祖先，Cupertino 分支需改用 `CupertinoPageScaffold` 等原生骨架，或使用 Host 模式。

当前组件列表已包含按钮、图标按钮、文本框、开关、滑块、复选框、活动指示器与应用栏，以及对话框和操作表；其中 `PlatformAppBar` 可配合原生页面骨架在两种壳下使用。完整参数与示例见[语义组件与定制](components.md)。

## 在其他平台上预览

为了在 Android 模拟器上检查 iOS 形态，或者在调试时固定 kit，可以在应用自己的配置或 `resolve` 中选择 kit。例如用 Dart 编译期常量控制 `resolve`：

```dart
const bool useCupertinoPreview = bool.fromEnvironment('PREVIEW_CUPERTINO');

PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  resolve: () => useCupertinoPreview ? const CupertinoKit() : null,
  title: 'PlatformKit Demo · iOS 预览',
  home: const DemoPage(),
);
```

运行 `flutter run --dart-define=PREVIEW_CUPERTINO=true` 即可强制使用 Cupertino kit。如果只需要一种 kit，把 `kits` 改成只含 `CupertinoKit()` 即可：只有一个 kit 时，它会覆盖所有平台的默认选择。

`PlatformApp` 与 `PlatformHost` 使用完全相同的平台选择规则，细节见[App 与 Host 入口](app-and-host.md)。`resolve` 在入口挂载及 `kits` / `resolve` / `fallback` 变化时调用；如果规则会在运行中改变，请更新这些参数或重建入口。需要按厂商或 ROM（例如 ColorOS / HyperOS）选择自定义 kit 时，可以在 Kit 的 `supports()` 中使用自己的配置，也可以通过 `resolve: () => ...` 显式返回，细节见[平台选择与显式选择](app-and-host.md#平台选择与显式选择)。

## 在仓库中本地运行

四个包当前还没有发布到包源；在仓库根执行 `flutter pub get` 后，pub workspace 会用本地包解析。完整校验与 Gallery 运行命令见[仓库根 README](https://github.com/nillnil/platform_kit#readme)，快速体验：

```powershell
dart tool/verify.dart
cd examples/gallery
flutter run -d chrome
flutter run -d chrome --dart-define=PLATFORM_KIT_PREVIEW=cupertino
flutter run -d chrome --dart-define=PLATFORM_KIT_USE_HOST=true
```

`PLATFORM_KIT_PREVIEW=material` 或 `cupertino` 用于在同一设备上强制预览某个 kit；`PLATFORM_KIT_USE_HOST=true` 改用 `MaterialApp` + `PlatformHost` 接入方式。

## 如果页面已经依赖 Material 外壳

不要直接换成 `PlatformApp`。先保留现有的 `MaterialApp`，在它的 `builder` 里挂一个 `PlatformHost`，再把页面逐个迁移到语义组件：

```dart
MaterialApp(
  title: '现有应用',
  builder: (context, child) {
    return PlatformHost(
      kits: const [MaterialKit(), CupertinoKit()],
      child: child!,
    );
  },
  home: const HomePage(),
);
```

推荐步骤与限制见[从已有 App 迁移](migration.md)。

## 下一步

- 查组件列表、参数与单次定制：[语义组件与定制](components.md)。
- 了解主题、本地化与路由分别由谁负责：[主题、本地化、路由](theme-i18n-routing.md)。
- 需要接入 Harmony 或自定义原生套件：[自定义与第三方 Kit](extending.md)。
