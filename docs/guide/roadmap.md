# 当前状态与路线图

> 路线图为规划，不是交付承诺。每阶段开始前会先确认上一阶段的验收项。

## 现在在哪里

| 项目 | 状态 |
|---|---|
| 设计基线 v0.3（四包、双入口、首批语义组件、迁移与扩展边界） | 已形成文档，见[设计基线](../design.md) |
| Docsify 文档站与使用指南 | 已创建，内置链接检查通过 |
| 包名在镜像站的占用检查 | 已查询为未占用，但尚未预留；发布前复查 |
| `packages/` 四包代码工程 | 已实现，版本 `0.1.0` |
| `examples/gallery/` | 已实现可运行 Gallery（PlatformApp 与 PlatformHost 双入口、6 控件、2 弹层、原生详情路由），含 Web 平台脚手架 |
| `tool/contract_suite/` | 共享契约与集成测试已落地并通过 |
| 格式、静态分析、Web 构建、发布 dry-run | 本地均已通过 |
| 发布到 pub / 镜像站 | **尚未发布**；当前通过 workspace 本地解析 |

## 已完成阶段

### 阶段 0：文档评审与设计决策

- 确定四包结构、双入口、首批范围、平台预设、共享契约与迁移路径；
- 设计基线 v0.3 与 Docsify 文档站已落地。

**验收：** 设计文档、导航与页面链接检查通过。

### 阶段 1：`platform_kit_core`

- 实现 `PlatformEnvironment`、`PlatformKitId`、`PlatformKit`、`PlatformKitScope` 与选择顺序；
- 定义 6 个控件、2 个弹层、`PlatformAppShell`、`PlatformHostWrapper` 的 Spec 与能力契约；
- 实现 `PlatformApp` / `PlatformApp.router` / `PlatformHost` 的装配与错误诊断；
- 解析、入口与能力缺失路径具备测试；core 不依赖 Material / Cupertino。

### 阶段 2：两个第一方适配包

- `platform_kit_material`：`MaterialKit`、`MaterialApp` / `MaterialApp.router` 壳、6 个 Builder、2 个 Presenter；
- `platform_kit_cupertino`：`CupertinoKit`、`CupertinoApp` / `CupertinoApp.router` 壳、6 个 Builder、2 个 Presenter；
- 两个 kit 运行同一套契约与集成测试，覆盖 App 壳、Host 包装、弹层、组件语义、文本框生命周期与错误输入。

### 阶段 3：聚合包与工程化

- `platform_kit` 聚合包只做依赖与重导出；
- 配置 pub workspace、严格分析规则、文档链接检查与一键校验脚本；
- 四个发布包通过 `dart pub publish --dry-run`，版本锁步为 `0.1.0`。

### 阶段 4：Gallery 示例

- `examples/gallery` 支持 `PlatformApp` 与 `PlatformHost` 两种接入（`PLATFORM_KIT_USE_HOST=true`），可强制预览两种 kit；
- 展示 6 个控件与 2 个弹层的交互（含禁用、错误、loading、不同返回值），包含原生详情路由、主题与本地化参数示例；
- Gallery 有 Widget 交互回归测试，Web 构建通过。

## 后续工作

### 阶段 5：发布准备

- 在镜像站复查四个包名与版本占用；
- 按 core → 适配包 → 聚合包顺序发布（或在确认需要时采用预发布通道）；
- 发布后将文档状态从“尚未发布”更新为实际版本与安装命令，并在干净环境中验证聚合包安装。

**验收：** 用户能按文档完成安装；已发布版本与文档、示例一致。

## 暂不在路线图中的内容

- 第一方 Harmony / 第三方 UI 适配实现（由第三方按 core 契约提供）；
- 同名 facade 迁移包、自动 codemod 工具（后续可选，见[迁移指南](migration.md)）；
- 统一主题 token 系统；
- Flutter 全部原生控件的语义封装；
- 结构型组件（`PlatformScaffold`、`PlatformAppBar` 等）与 `PlatformApp` 原生主题入口——仍待真实应用反馈后立项。

## 如何参与评审

当前最有价值的反馈是真实应用层面的：哪些开放问题会阻碍落地、首批语义组件是否覆盖你的高频场景、迁移路径是否符合存量项目情况。请优先评审[设计基线](../design.md) 与[从已有 App 迁移](migration.md)。
