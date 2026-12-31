# 四个包与安装

> 当前版本 `0.2.0` 已在仓库内实现，尚未发布到 pub 或镜像站。在仓库内直接使用根目录的 pub workspace；下面的包源依赖片段用于正式发布后。

## 包组成

PlatformKit 把语义与规则放在 core，把原生实现放在各自的适配包。业务只依赖聚合包，或按需组合 core 与单个适配包；第三方 kit 只依赖 core。

环境要求为 Flutter >= 3.47.0、Dart SDK ^3.13.0。Flutter 3.47 起内置的 `material.dart` / `cupertino.dart` 库已弃用，Material 与 Cupertino 的原生类型和控件改由独立的 `material_ui`、`cupertino_ui` 包提供，第一方适配包与示例均使用这两个独立包。

| 包 | 职责 | 依赖 |
|---|---|---|
| `platform_kit_core` | 语义组件、`PlatformApp` / `PlatformHost` 入口、平台选择规则（`supports()`、`resolve`、`fallback`）、能力契约、`PlatformKit` / `PlatformKitIds`、`overrides` 基类 | Flutter SDK、`cupertino_ui` |
| `platform_kit_material` | `MaterialKit`、`MaterialApp` 壳、8 个控件 Builder、2 个弹层 Presenter 与对应 Options | core、Flutter SDK、`material_ui` |
| `platform_kit_cupertino` | `CupertinoKit`、`CupertinoApp` 壳、8 个控件 Builder、2 个弹层 Presenter 与对应 Options | core、Flutter SDK、`cupertino_ui` |
| `platform_kit` | 聚合包，依赖并重导出上面三个包 | core、material、cupertino |

依赖方向：

```text
platform_kit ──▶ core、material、cupertino
platform_kit_material  ──▶ core + material_ui
platform_kit_cupertino ──▶ core + cupertino_ui
core ──▶ Flutter SDK + cupertino_ui
第三方 kit（例如 platform_kit_harmony）──▶ core + 自己的原生 UI 包
```

适配包之间互不依赖。core 不依赖任何 PlatformKit UI 适配包；它唯一的 UI 库依赖是 `cupertino_ui`，仅用于 `PlatformAppBar` 实现 `ObstructingPreferredSizeWidget` 接口，使该语义应用栏可以直接作为 `CupertinoPageScaffold.navigationBar`。core 不导入 Cupertino 控件。

### 环境与原生 UI 包

应用只需要在**直接 import** `material_ui` / `cupertino_ui` 中的类型或控件时，才需要把它们写成自己的直接依赖。例如自定义 `ThemeData` 主题或使用原生 `Scaffold` / `CupertinoPageScaffold` 时：

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.14.0
  cupertino_ui: ^1.1.8
  platform_kit: ^0.2.0
```

只使用 `PlatformApp`、平台语义组件与第一方 kit 时，聚合包会带入所需实现。

## 选择要安装的包

### 同时支持 Material 与 Cupertino（推荐）

在正式发布后，独立项目只需要一个直接依赖：

```yaml
dependencies:
  flutter:
    sdk: flutter
  platform_kit: ^0.2.0
```

```dart
import 'package:platform_kit/platform_kit.dart';

PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  home: const HomePage(),
);
```

聚合包会带入并重导出 core、Material 与 Cupertino 的公开 API。

### 只使用 Cupertino

```yaml
dependencies:
  flutter:
    sdk: flutter
  platform_kit_core: ^0.2.0
  platform_kit_cupertino: ^0.2.0
```

```dart
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';

PlatformApp(
  kits: const [CupertinoKit()],
  home: const CupertinoOnlyPage(),
);
```

`kits` 里只有一个 `CupertinoKit()` 时，所有平台都会使用它，不需要额外的 `resolve`。

### 只使用 Material

```yaml
dependencies:
  flutter:
    sdk: flutter
  platform_kit_core: ^0.2.0
  platform_kit_material: ^0.2.0
```

```dart
import 'package:platform_kit_material/platform_kit_material.dart';

PlatformApp(
  kits: const [MaterialKit()],
  home: const MaterialOnlyPage(),
);
```

### 两个适配包都要，但不用聚合包

依赖 `platform_kit_core`、`platform_kit_material` 与 `platform_kit_cupertino`，按需导入三个入口。两个适配包导出的 core 声明是同一套类型，不是两套同名实现。

## 在仓库内开发

仓库根 `pubspec.yaml` 用 pub workspace 管理四个发布包、`tool/contract_suite` 和 `examples/gallery`。成员包以 `resolution: workspace` 在本地互相解析，因此**不需要先把包发布到包源**。

```powershell
$env:PUB_HOSTED_URL = "https://pub-web.flutter-io.cn/"
flutter pub get
```

在仓库内修改代码、运行测试或启动 Gallery 时，都从仓库根工作区解析依赖。不要在成员包中把 `resolution` 改回独立解析；也不要因为包源上没有 `0.2.0` 而把本地 workspace 依赖替换成包源约束。

## 版本与发布

- 四个发布包当前均为 `0.2.0`，之后各自独立维护语义化版本。
- 修复某个适配包时只需发布该包；`platform_kit` 对适配包使用 `^0.2.0` 约束，应用执行 `flutter pub get` 即可获得兼容更新。
- `platform_kit` 仅在自身公开 API、文档、支持范围或最低依赖版本变化时发布新版本。
- 当 `platform_kit_core` 发生不兼容变更时，需要同步发布兼容的适配包并提升 `platform_kit` 的依赖约束。
- 发布顺序是 `platform_kit_core` → `platform_kit_material` / `platform_kit_cupertino` → `platform_kit`。
- 发布前需要复查四个包在目标包源上的状态；仓库内通过 `dart pub publish --dry-run` 检查打包内容。
- 本地依赖解析以 `https://pub-web.flutter-io.cn/` 为准；`FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` 可单独用于 SDK 工件下载。
