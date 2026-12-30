# 四个包与安装

> **状态：** 四个包均已在仓库内实现，版本统一为 `0.1.0`，**尚未发布到 pub 或镜像站**。仓库内通过 pub workspace 本地解析；下文的 `^0.1.0` 依赖片段适用于正式发布后的独立项目。包名此前在镜像站查询为未占用，但没有预留，正式发布前会再次核对。

## 为什么是四个包

PlatformKit 把“语义与规则”和“具体原生实现”分开。只有 core 不依赖任何 UI 适配包；Material 与 Cupertino 各自独立，并且都只依赖 core；聚合包再依赖并重导出它们三个。这样可以只安装需要的部分，第三方 kit 也不需要依赖内置第一方实现。

| 包 | 职责 | 依赖 | 不包含 |
|---|---|---|---|
| `platform_kit_core` | 语义组件、`PlatformApp` / `PlatformHost` 入口、`PlatformEnvironment` 与 kit 选择规则、能力契约、`PlatformKit` / `PlatformKitId` | 仅 Flutter SDK | Material / Cupertino 控件实现、具体 `MaterialApp` / `CupertinoApp` 壳 |
| `platform_kit_material` | `MaterialKit`、`MaterialAppShell`、6 个控件 Builder、2 个弹层 Presenter | core、Flutter SDK | Cupertino 实现、对 `platform_kit_core` 契约以外组件的依赖 |
| `platform_kit_cupertino` | `CupertinoKit`、`CupertinoAppShell`、6 个控件 Builder、2 个弹层 Presenter | core、Flutter SDK | Material 实现 |
| `platform_kit` | 一次引入并导出 core 与两个第一方 kit；聚合包本身不写平台判断 | core、material、cupertino | 任何重复的业务逻辑或平台预设分支 |

依赖方向固定为：

```text
platform_kit ──依赖并重导出──▶ core、material、cupertino
platform_kit_material   ──▶ core
platform_kit_cupertino  ──▶ core
core ──▶ Flutter SDK
第三方 kit（例如 platform_kit_harmony）──▶ core + 自己的原生 UI 包
```

适配包之间不互相依赖；core 不反向依赖任何适配包。

## 安装组合

所有 `flutter pub get` 等命令都建议指向镜像站（仓库的 workspace 配置同样遵循这一来源）：

```powershell
$env:PUB_HOSTED_URL = "https://pub-web.flutter-io.cn/"
```

### 两个第一方 kit 都要：使用聚合包（推荐）

以下安装片段用于**正式发布后的独立项目**。当前在仓库内开发时，四个包由根 `pubspec.yaml` 的 pub workspace 提供，成员包使用 `resolution: workspace` 和 `^0.1.0` 约束在本地互解析；不要因为包源上还没有这些版本而把成员配置改回独立解析。

```yaml
dependencies:
  flutter:
    sdk: flutter
  platform_kit: ^0.1.0
```

```dart
import 'package:platform_kit/platform_kit.dart';

PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  home: const HomePage(),
);
```

聚合包会带入 `platform_kit_core`、`platform_kit_material`、`platform_kit_cupertino`，并重导出它们的公开 API。业务只需要这一个直接依赖。

### 只要 Cupertino

```yaml
dependencies:
  flutter:
    sdk: flutter
  platform_kit_core: ^0.1.0
  platform_kit_cupertino: ^0.1.0
```

```dart
// 适配包入口会转 export core 的公开 API。
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';

PlatformApp(
  kits: const [CupertinoKit()],
  home: const CupertinoOnlyPage(),
);
```

此时不要引用 `MaterialKit`：它属于没有安装的 `platform_kit_material`。`kits` 里只有一个 `CupertinoKit()` 时，所有平台都会使用它，不会因为 iOS 之外的预设是 `material` 而失败。

### 只要 Material

```yaml
dependencies:
  flutter:
    sdk: flutter
  platform_kit_core: ^0.1.0
  platform_kit_material: ^0.1.0
```

```dart
import 'package:platform_kit_material/platform_kit_material.dart';

PlatformApp(
  kits: const [MaterialKit()],
  home: const MaterialOnlyPage(),
);
```

### 两个都要但不用聚合包

直接依赖 `platform_kit_core` + `platform_kit_material` + `platform_kit_cupertino`，同时引入两个适配包入口：

```dart
import 'package:platform_kit_core/platform_kit_core.dart';
import 'package:platform_kit_material/platform_kit_material.dart';
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';
```

两个适配包都重导出同一份 core 声明，它们不是两套同名类型；但日常开发用聚合包入口更省事，也少了三个版本要对齐的负担。

## 版本与发布顺序

- 四个包使用**同一个版本号**，当前为 `0.1.0`（尚未发布）；适配包对 core、聚合包对 core 与适配包的依赖使用 caret 约束。
- 在 `0.x.y` 阶段直到 `1.0` 之前，跨包的破坏性变更也通过同步升版体现；不要单独升级一个适配包却保留旧 core。
- 发布顺序固定为：`platform_kit_core` → `platform_kit_material` / `platform_kit_cupertino` → `platform_kit`。如果聚合包先发，用户解析依赖时适配包还不存在。
- 发布前需要在镜像站重新核对四个包名与版本号；此前的 404 查询不代表名称预留。

## 包源与校验

本项目的依赖解析、元数据查询、发布前检查都以 `https://pub-web.flutter-io.cn/` 为准，不使用其他包源。当前仓库的 workspace 与四个包的 `pubspec.yaml` 已按这一来源验证。`FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` 可用于 Flutter SDK 工件下载，与 Dart 包源是两项独立配置。

## 关于“一次引入”

“一次引入”指**一个直接依赖**：安装聚合包 `platform_kit` 后，在 Dart 里只需 `import 'package:platform_kit/platform_kit.dart'`。它不是把两个 kit 合并成一个：两个适配包仍在依赖树中，core 的预设仍然只在两个 kit 都在 `kits` 里时才生效。只装一个适配包时，单 kit 规则会让它覆盖所有平台。
