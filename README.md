# PlatformKit

给 Flutter 应用的一套跨平台语义组件层：业务代码使用 `PlatformButton`、`PlatformTextField`、`showPlatformDialog` 等语义 API，运行环境决定由 Material、Cupertino 还是第三方 kit 提供原生实现。

> **当前状态：** v0.1.0 实现已落地，四个发布包和 `examples/gallery` 均可通过本地 workspace 解析；静态分析与契约测试、Gallery 测试、Web 构建均已通过。**尚未发布到 pub 或镜像站**，因此不要在手写 `pubspec.yaml` 中依赖 `0.1.0`，直到正式发布。

## 包结构

| 包 | 角色 | 本地位置 |
|---|---|---|
| `platform_kit_core` | 语义组件、`PlatformApp` / `PlatformHost` 入口、平台归属与解析规则、能力契约 | [`packages/platform_kit_core`](packages/platform_kit_core) |
| `platform_kit_material` | Material 适配：`MaterialKit`、`MaterialApp` 壳、8 个控件 Builder 与 2 个弹层 Presenter | [`packages/platform_kit_material`](packages/platform_kit_material) |
| `platform_kit_cupertino` | Cupertino 适配：`CupertinoKit`、`CupertinoApp` 壳、8 个控件 Builder 与 2 个弹层 Presenter | [`packages/platform_kit_cupertino`](packages/platform_kit_cupertino) |
| `platform_kit` | 聚合包：依赖并重导出以上三个包 | [`packages/platform_kit`](packages/platform_kit) |

只做某个平台时只引入对应的 core + 适配包；两个第一方 kit 都需要时使用聚合包。第三方 kit（例如基于 `harmony_ui` 的适配包）只依赖 core，不属于本仓库首版交付。

## 快速开始

环境要求：Flutter >= 3.35.0、Dart SDK ^3.9.0。仓库根使用 pub workspace，包间版本约束 `^0.1.0` 由 workspace 的本地包解析。

```powershell
# 在仓库根解析整个 workspace
flutter pub get

# 静态分析与全部测试
flutter analyze
dart format --output=none --set-exit-if-changed packages tool examples
flutter test packages/platform_kit_core
flutter test tool/contract_suite
flutter test examples/gallery
```

运行本地 Gallery 示例（Web 平台脚手架已生成）：

```powershell
cd examples/gallery
flutter run -d chrome
flutter run -d chrome --dart-define=PLATFORM_KIT_PREVIEW=cupertino
flutter run -d chrome --dart-define=PLATFORM_KIT_USE_HOST=true
flutter build web --release
```

- `PLATFORM_KIT_PREVIEW=cupertino` 或 `material`：在任意宿主上强制预览对应 kit。
- `PLATFORM_KIT_USE_HOST=true`：改用 `MaterialApp` + `PlatformHost` 的嵌入方式；默认使用 `PlatformApp`。
- Gallery 覆盖 8 个语义控件、2 个弹层、`overrides` 定制、Host/App 双入口、原生详情路由与输入状态保留。
- 部署到 Nginx 时要复制 `examples/gallery/build/web/`（不是 `web/`）；若挂在 `/gallery/` 子路径，使用 `flutter build web --release --base-href /gallery/`，详见 [Gallery README](examples/gallery/README.md)。

## 自定义组件

`PlatformButton`、`PlatformTextField`、`showPlatformDialog` 等所有语义 API 都接受 `overrides: List<Object>`。传入当前 kit 对应的 Options 即可在既有组件上做局部定制，而不必另写一套 kit：

```dart
PlatformButton(
  label: '保存',
  onPressed: save,
  overrides: const [
    MaterialButtonOptions(transform: _shortenButtonLabel),
    CupertinoButtonOptions(transform: _shortenButtonLabel),
  ],
);
```

- `transform` 在渲染前改写 `Spec`，例如文案、尺寸或状态；`build`（弹层为 `present`）可以包裹或替换该 kit 的默认实现，同时仍能使用当前 kit 的默认主题、本地化与行为。
- 只有当前 kit 能识别的 Options 会生效，其他 kit 的 Options 被忽略；同一控件传入多个同类 Options 时使用第一个。
- 需要跨应用统一改变组件实现时，用 `PlatformKit` 替换对应的 Builder / Presenter 能力；两种扩展方式见[自定义与第三方 Kit](docs/guide/extending.md)。

## 文档

文档站使用 Docsify，源文件都在 [`docs/`](docs/)。本地预览（需要 Node.js，不必安装依赖）可用 `npx docsify-cli serve docs`，或用任意静态文件服务器指向 `docs/`，例如 `python -m http.server 8080 --directory docs`。首页是 `docs/README.md`。

- [文档站首页](docs/README.md)（在 Docsify 中渲染）
- [设计基线 v0.3](docs/design.md)（历史设计决策，文首有实现状态说明）
- [快速开始](docs/guide/quickstart.md)
- [四个包与安装](docs/guide/packages.md)
- [App 与 Host 入口](docs/guide/app-and-host.md)
- [主题、本地化、路由](docs/guide/theme-i18n-routing.md)
- [语义组件与定制](docs/guide/components.md)
- [从已有 App 迁移](docs/guide/migration.md)
- [自定义与第三方 Kit](docs/guide/extending.md)
- [常见问题](docs/guide/faq.md)
- [当前状态与路线图](docs/guide/roadmap.md)

## 仓库结构

```text
packages/                 四个发布包（core / material / cupertino / platform_kit）
examples/gallery/         可运行的 Gallery（PlatformApp 与 PlatformHost 双入口）
tool/contract_suite/      两个第一方 kit 共用的契约与集成测试
tool/check_docs.dart      本地 Markdown 链接检查
tool/check_export_surface.dart  入口导出边界检查
tool/verify.dart           一键本地校验（格式、分析、导出边界、测试、示例构建与文档）
docs/                     Docsify 使用文档与设计基线
.github/workflows/ci.yml  GitHub Actions 校验
```

示例与测试均使用 `publish_to: none`，不会进入发布包。`platform_kit_core` 只依赖 Flutter SDK；适配包只依赖 core；只有聚合包依赖全部三个包。

## 包源

依赖解析、版本检查与发布前检查统一使用镜像站：

```powershell
$env:PUB_HOSTED_URL = "https://pub-web.flutter-io.cn/"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
```

`FLUTTER_STORAGE_BASE_URL` 只影响 Flutter SDK 工件的下载；Dart / Flutter 包解析使用 `PUB_HOSTED_URL`。

## 设计原则（摘要）

- core 预设平台归属：iOS / macOS → Cupertino；Android / Windows / Linux / Fuchsia → Material；Web 跟随浏览器宿主 OS；`resolve` 可以覆盖预设，`fallback` 处理无归属场景。
- 主题、本地化与路由交还给原生壳：`PlatformHost` 内嵌官方 App，`PlatformApp` 由 kit 的原生壳负责；不做统一的 `PlatformKitThemeData`。
- 语义组件只暴露跨 kit 说得清的最小参数；单次定制用 `overrides` 或原生控件，跨应用统一替换用 kit 能力，不追求把 Flutter 的全部参数都包一遍。
- 增量接入优先：存量 App 先通过 `PlatformHost` 逐步替换；提供 `PlatformAppBar` 等页面组件，但 `PlatformScaffold` 仍未提供，整页切换前需确认页面骨架能在两套原生壳下工作。

完整决策与历史上下文见[设计基线 v0.3](docs/design.md)。
