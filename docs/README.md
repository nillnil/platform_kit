# PlatformKit

> 写一次语义，按运行环境交给原生组件。

**当前状态：v0.1.0 实现已落地，尚未发布到 pub 或镜像站。** 四个发布包、`examples/gallery`、共享契约测试和文档都在本仓库中；可以按下面的说明在本地 workspace 中运行和验证，但暂时不能通过 `pubspec.yaml` 的 `^0.1.0` 从包源安装。发布前会重新核对包名与版本。

## 它解决什么问题

Flutter 让同一份 Dart 代码跑在多个平台，但“同一份代码”不等于“每个平台都像原生应用”。`Switch.adaptive`、`AlertDialog.adaptive` 只覆盖了少数控件；业务里大量的按钮、表单、弹层仍然要在 `Material` 与 `Cupertino` 之间手动分支，切到第三方 UI 套件时还要再写一遍。

PlatformKit 提供一层**克制的语义 API**：业务写 `PlatformButton`、`PlatformTextField`、`showPlatformDialog`，由运行环境选中的 **kit** 决定实际使用哪套原生实现。

```text
业务页面
  └─ PlatformButton / PlatformTextField / showPlatformDialog ...
       └─ platform_kit_core
            ├─ 解析运行环境（平台、是否 Web、显式覆盖）
            ├─ 按约定选择 kit
            └─ 调用 kit 的「能力」（控件 Builder / 弹层 Presenter / App 壳）
                 ├─ platform_kit_material  → Material 控件与 MaterialApp
                 ├─ platform_kit_cupertino → Cupertino 控件与 CupertinoApp
                 └─ 第三方 kit              → 由第三方包实现同一组契约
```

聚合包 `platform_kit` 依赖并重导出 core、Material 适配包、Cupertino 适配包；需要哪些平台，就装哪些包。

## 本地运行

仓库根 `pubspec.yaml` 是 pub workspace，六个成员通过 `resolution: workspace` 与 `^0.1.0` 约束在本地互解析。

```powershell
flutter pub get
cd examples/gallery
flutter run -d chrome
flutter run -d chrome --dart-define=PLATFORM_KIT_PREVIEW=cupertino
flutter run -d chrome --dart-define=PLATFORM_KIT_USE_HOST=true
flutter build web --release
```

- 默认以 `PlatformApp` 启动 Gallery；`PLATFORM_KIT_USE_HOST=true` 改用 `MaterialApp` + `PlatformHost`。
- `PLATFORM_KIT_PREVIEW=material` 或 `cupertino` 强制选择对应 kit。
- 部署时复制 `build/web/` 而不是 `web/`；子路径 `/gallery/` 需用 `flutter build web --release --base-href /gallery/` 构建。
- 完整校验命令见[快速开始](guide/quickstart.md)与[仓库根 README](../README.md)。

## 四个包

| 包 | 角色 | 主要依赖 | 入口 |
|---|---|---|---|
| `platform_kit_core` | 语义 API、入口、平台归属与解析规则、能力契约 | Flutter SDK | `package:platform_kit_core/platform_kit_core.dart`（组件与入口）；`kit.dart` 供 kit 作者使用 |
| `platform_kit_material` | Material 实现：`MaterialKit` 与 `MaterialApp` 壳 | core、Flutter SDK | `package:platform_kit_material/platform_kit_material.dart` |
| `platform_kit_cupertino` | Cupertino 实现：`CupertinoKit` 与 `CupertinoApp` 壳 | core、Flutter SDK | `package:platform_kit_cupertino/platform_kit_cupertino.dart` |
| `platform_kit` | 聚合包：一次引入同时获得 core 与两个第一方 kit | core、material、cupertino | `package:platform_kit/platform_kit.dart` |

只用 Cupertino：引入 `platform_kit_core` + `platform_kit_cupertino`，并且 `kits` 里只放 `CupertinoKit()`。只用 Material 同理。两个都要、又不想逐个管理依赖：引入聚合包 `platform_kit`。详见[四个包与安装](guide/packages.md)。

## 两个使用入口

| 入口 | 适用场景 | 要点 |
|---|---|---|
| `PlatformApp` / `PlatformApp.router` | 新应用，或已确认页面不依赖 Material 宿主外壳的存量应用 | 由 kit 的 AppShell 创建 `MaterialApp` / `CupertinoApp` / 第三方原生壳；只定义共享的 App 级参数，不镜像两套原生 App 的全部参数 |
| `PlatformHost` | 已有 `MaterialApp` 的应用渐进接入 | 放进官方 App 的 `builder`，包住 Navigator；宿主保留全部官方参数与默认行为，页面逐个替换为语义组件 |

两者都使用同一套解析规则：iOS / macOS 默认 Cupertino，Android / Windows / Linux / Fuchsia 默认 Material，Web 不单独成为一种风格，而是跟随浏览器所在宿主系统。解析顺序和覆盖方式见[App 与 Host 入口](guide/app-and-host.md)。

## 首版刻意不做什么

- **不做统一主题系统。** 主题由原生壳和原生主题选项负责，core 里没有自造的 `ThemeData` / `CupertinoThemeData` / 主题 token 层。详见[主题、本地化、路由](guide/theme-i18n-routing.md)。
- **不镜像原生控件的全部参数。** `PlatformButton` 只暴露跨 kit 能说清楚的语义；单个 kit 特有的高级参数直接使用该 kit 的原生控件。详见[首批语义组件](guide/components.md)。
- **首批不包含结构型组件。** `PlatformScaffold`、`PlatformAppBar`、标签页、底部导航等仍在待确认范围；这也是存量 App 建议先走 `PlatformHost` 的原因之一。详见[从已有 App 迁移](guide/migration.md)。
- **不提供 Harmony 第一方实现。** 第三方包可以只依赖 `platform_kit_core` 接入 `harmony_ui` 等第三方 UI，示例见[自定义与第三方 Kit](guide/extending.md)。

## 首批范围

首批组件为 6 个控件与 2 个命令式弹层：

| 语义 API | 说明 |
|---|---|
| `PlatformButton` / `PlatformIconButton` | 带 loading、强调层级和视觉尺寸的按钮 |
| `PlatformTextField` | 单行文本输入，控制 controller 的生命周期 |
| `PlatformSwitch` / `PlatformSlider` | 开关与滑杆 |
| `PlatformActivityIndicator` | 活动指示器 |
| `showPlatformDialog<T>` | 返回 `Future<T?>` 的确认 / 提示对话框 |
| `showPlatformActionSheet<T>` | 返回 `Future<T?>` 的操作表 |

以及 `PlatformApp` / `PlatformApp.router`、`PlatformHost` 两个入口，和 App 壳 / Host 包装能力、8 项组件能力契约（6 个 Builder + 2 个 Presenter）。完整签名以[设计基线 §7](design.md)与各包公开源码为准；组件文档会注明实现时的具体约定。

## 验证与测试

已验证内容：

- `dart format` 全仓库无改动；
- `flutter analyze` 覆盖四个发布包、Gallery 与 `tool/contract_suite`，无问题；
- `platform_kit_core` 单元测试、两个第一方 kit 的共享契约与集成测试、Gallery 交互测试全部通过；
- Gallery 的 Web 构建通过；
- 本地 Markdown 链接检查通过；
- 入口导出边界检查通过（单 kit 入口互不泄漏、`kit.dart` 可独立实现第三方 kit）；
- 四个发布包 `dart pub publish --dry-run` 通过（发布步骤本身未执行）。

一键运行：

```powershell
dart tool/verify.dart
```

## 从哪里开始读

1. [快速开始](guide/quickstart.md)：最小 `PlatformApp` 示例、运行方式与 Gallery。
2. [四个包与安装](guide/packages.md)：包选择、入口导入、版本与发布顺序。
3. [App 与 Host 入口](guide/app-and-host.md)：两个入口怎么选、怎么解析平台、怎么用环境覆盖做预览与测试。
4. [首批语义组件](guide/components.md)：组件列表、控件映射与参数边界。
5. [从已有 App 迁移](guide/migration.md)：为什么不能纯配置全局替换，以及推荐的渐进迁移路径。
6. [自定义与第三方 Kit](guide/extending.md)：改平台归属、替换单个组件、实现第三方 kit（含 Harmony 示意）。
7. [常见问题](guide/faq.md)与[当前状态与路线图](guide/roadmap.md)：Flutter 内置 `.adaptive` 覆盖范围、迁移疑问与后续阶段。
8. [设计基线 v0.3](design.md)：完整设计决策、契约、仓库结构、ADR 与未决问题。

## 发布状态

- 四个发布包当前均为 `0.1.0`，锁步发版；`platform_kit_core` 仅依赖 Flutter SDK，适配包依赖 core，聚合包依赖三个包。
- 包名此前通过镜像站 `https://pub-web.flutter-io.cn/` 查询为未占用，但**没有被预留**；正式发布前会再次核对。
- 本文档中的签名与行为以当前仓库源码与测试为准。Harmony 适配片段、使用 `flutter_localizations` 的多语言片段属于示意或需应用自行添加 SDK 依赖，不能直接当作已包含的依赖。

> 仍未定的设计问题（App 模式原生主题入口、结构型组件、按钮层级细节、弹层 dismissed 语义、第三方预览扩展点等）列在[设计基线 §10](design.md)。当前 v0.1.0 的实现选择是：不做主题参数、不做结构组件、空 actions 同步抛 `ArgumentError`、缺失能力抛 `PlatformCapabilityMissing`。
