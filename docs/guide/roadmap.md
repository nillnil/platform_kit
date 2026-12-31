# 当前状态与路线图

> 路线图为规划方向，不构成发布承诺。

## 当前状态

| 项目 | 状态 |
|---|---|
| 四个发布包 | 已实现，版本 `0.2.0`，尚未发布到 pub 或镜像站 |
| 语义 API | 8 个控件、2 个弹层、`PlatformApp` / `PlatformHost` 两种入口 |
| 单次定制 | 全部控件与弹层支持 `overrides` 和对应 `Options` |
| Gallery | 支持 App / Host 双入口、强制预览双 kit、8 控件、2 弹层、overrides 与原生详情路由 |
| 工程校验 | 格式检查、静态分析、导出边界、文档链接检查、core 与契约测试、Gallery 测试、Web 构建均通过 |
| 文档站 | Docsify 文档与使用指南已同步当前实现 |

## 已完成

### 基础架构

- 四包结构：`platform_kit_core`、`platform_kit_material`、`platform_kit_cupertino`、聚合包 `platform_kit`。
- 可继承的 `PlatformKit`（无参 `supports()`、可选 `id`）、`PlatformKitIds`、`PlatformKitScope`，以及 `resolve` / `fallback` 选择顺序。
- `PlatformApp` / `PlatformApp.router` / `PlatformHost` 装配与缺失能力诊断。
- Material、Cupertino 两个第一方实现，以及 AppShell、HostWrapper 能力。

### 组件与定制

- 控件：`PlatformButton`、`PlatformIconButton`、`PlatformTextField`、`PlatformSwitch`、`PlatformSlider`、`PlatformCheckbox`、`PlatformActivityIndicator`、`PlatformAppBar`。
- 弹层：`showPlatformDialog`、`showPlatformActionSheet`。
- 定制：所有语义控件与弹层支持 `overrides: List<Object>`；每个第一方 kit 导出 10 个对应 `Options` 类，支持 `transform` 与 `build` / `present` 钩子。
- TextField 自动管理 controller / focusNode 生命周期；弹层支持返回值、屏障关闭与禁用操作；应用栏支持原生骨架与 `preferredHeight`。

### 示例与工程化

- `examples/gallery`：`PlatformApp` 与 `PlatformHost` 双入口；通过 `--dart-define=PLATFORM_KIT_PREVIEW=cupertino` 预览 Cupertino，通过 `PLATFORM_KIT_USE_HOST=true` 使用 Host 模式；展示 8 个控件、2 个弹层、overrides、`PlatformAppBar`、复选框三态与原生详情路由。
- `tool/contract_suite`：两个第一方 kit 运行同一套契约与集成测试；`tool/check_docs.dart` 检查文档链接；`tool/verify.dart` 一键执行校验。
- 四个发布包通过 `dart pub publish --dry-run`，当前版本均为 `0.2.0`。

## 后续方向

### 发布

- 复查四个包名与版本在目标包源的状态；
- 按 core → 适配包 → 聚合包顺序发布；
- 发布后在干净项目验证安装，并把文档中的安装说明切换到实际包源版本。

### 后续组件与适配

- 页面骨架与导航：评估 `PlatformScaffold`、标签页、底部导航等结构组件，让带页面骨架的页面更容易在 App 模式下切换原生壳。
- 主题与本地化：MaterialKit / CupertinoKit 已支持原生主题对象与 `PlatformApp(themeMode: ...)`；后续继续完善自定义壳与更多本地化场景。
- 更多控件：日期/时间选择、提示条、下拉刷新等，取决于多端语义能否保持一致。
- 第三方适配：由社区或业务方按 core 契约实现 Harmony 等平台，仓库不内置第一方适配。
- 迁移工具：评估同名 facade 迁移包与自动 codemod 的可选支持。

## 反馈

真实应用中的高频页面模式、跨 kit 行为差异、迁移阻塞点，比“再多封装一个控件”更有助于确定优先级。欢迎结合[迁移指南](migration.md)与[扩展指南](extending.md)提出场景和约束。
