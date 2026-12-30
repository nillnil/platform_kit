# 从已有 App 迁移

> **状态：** 迁移路径与限制对应 v0.1.0 已落地的实现；同名兼容包与自动 codemod 不在首版范围。下文 Host 与 App 示例使用当前公开 API。

## 先回答核心问题：能不能只改配置？

**不能。** 不存在“不动页面代码，只改一行配置就把全项目组件换成自适应组件”的开关。原因有三层：

1. **组件调用必须能被解析到语义组件。** 普通 `ElevatedButton(...)`、`CupertinoButton(...)` 是具体控件；`PlatformButton` 是另一个 API，页面必须改成调用它（或通过一个与旧名同名的兼容层转过去）。导入路径或主题设置不会自动把前者变成后者。
2. **语义不同，不只是名字不同。** 比如 `PlatformButton` 有 `variant`、`size`、`loading`，没有 Material `ButtonStyle` 的全套参数。旧页面对样式、内容槽位、弹层自定义内容的使用，需要逐处判断是改用语义 API 还是保留原生控件。
3. **壳不同。** `PlatformApp` 在 iOS 上创建 `CupertinoApp`；依赖 `Scaffold`、`Material`、Material 路由参数或 Material 专属主题的旧页面会缺祖先、缺本地化或出现行为差异。全局替换入口不能保证旧页面在 CupertinoApp 下正常工作。

所以迁移是按页面逐步进行的工程，而不是配置项。v0.3 给出的路线是：**先 `PlatformHost` 渐进迁移页面，再考虑是否切到 `PlatformApp`。**

## 四种设想的对比

| 方案 | 做法 | 代价 | v0.3 结论 |
|---|---|---|---|
| A. `PlatformHost` 渐进迁移 | 保留官方 `MaterialApp`，在 `builder` 挂 `PlatformHost`；逐页替换组件 | 页面仍需要改调用与少量参数；App 外壳暂时不变 | **首版提供，推荐** |
| B. 同名 facade / 兼容迁移包 | 做一个包，把旧组件名重新导出为 `PlatformXxx` 的薄包装，使部分旧页面可以只在 import 层切换 | 要长期维护旧 API 表；只覆盖核心组件，旧参数无法完全兼容；会保留两套名字 | 后续可选，不在首版 |
| C. 自动迁移工具（codemod） | 按组件用 AST 改写构建器参数，生成可审阅 diff | 需要逐组件规则，复杂参数/样式难以自动映射；易产生“编译通过但样式不对” | 后续可选，不在首版 |
| D. 纯配置全局替换 | 改主题或入口配置，让所有旧控件自动变 | 不存在这样的机制 | 不成立 |

## 推荐路径：分阶段用 `PlatformHost`

### 第 1 步：引入依赖与 Host，不改变页面

保留现有一个或多个 `MaterialApp` 的首页、主题、本地化、路由、导航键、builder 等参数，只在 `builder` 里包上 `PlatformHost`。平台归属交给 core 预设，无需先写 `resolve`：

```dart
import 'package:flutter/material.dart';
import 'package:platform_kit/platform_kit.dart';

// 之前：
// MaterialApp(
//   title: '旧应用',
//   theme: ThemeData(...),
//   home: const HomePage(),
// );

// 之后：官方参数原样保留，只增加 builder。
MaterialApp(
  title: '旧应用',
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

此时页面完全没变，应用行为与接入前一致；`PlatformHost` 只是在内层选定一个 kit。

> 多个 `MaterialApp`（例如分包模块）要分别接 Host。放在其他位置而不是 `MaterialApp.builder` 时，需要自行确认页面和后续弹层都在该子树内。

### 第 2 步：逐页替换高频语义组件

先替换收益最高、参数差异最小的组件，例如按钮、开关、滑杆、活动指示器；再替换文本输入与弹层。每个页面在 Material 宿主下都能验证两种 kit：

```dart
PlatformHost(
  kits: const [MaterialKit(), CupertinoKit()],
  environment: const PlatformEnvironment(platform: TargetPlatform.iOS),
  child: child!,
);
```

这类环境覆盖适合 widget test 与截图对比；实际运行仍使用默认环境。保留原生控件是允许的：你的页面可以同时有 `PlatformButton` 和 `SegmentedButton`，后者保持原生 Material 实现，不被强制转换。

### 第 3 步：处理旧包装组件与自定义组件

如果项目里已经有一批自己的包装组件（例如旧的按钮基类、表单封装），有两种低风险做法：

- **只改内部实现**：保留旧组件名与页面调用，把它的 `build` 改为组合或委托给 `PlatformButton` 等语义组件。这样旧页面的 import 与调用都不动，但组件内部可以选择性采用新语义；这是业务代码层的迁移，不是 PlatformKit 的库能力。
- **逐个替换调用点**：对旧包装暴露了自定义参数、但你希望获得原生形态的页面，直接将调用点改为语义组件或原生 kit 控件。

不要为了“保留旧名字”让一个包装同时接受任意的 Material / Cupertino 参数并自己做运行时判断；那会把参数镜像问题搬到业务层，更难维护。

### 第 4 步：评估是否切换到 `PlatformApp`

当页面已经满足以下条件时，再考虑把入口从“官方 `MaterialApp` + `PlatformHost`”换成 `PlatformApp`：

- 页面不再依赖 `Scaffold`、`Material`、Material-only 的祖先或本地化、Material 专属的路由参数；
- 页面用到的结构型布局能在 `CupertinoApp` 下工作（当前首批还没有 `PlatformScaffold` / `PlatformAppBar`，所以多数带页面骨架的存量页面暂时不满足）；
- 主题需求已经明确，且能接受设计基线当前的主题边界（`PlatformApp` 尚无应用级主题参数）；
- 已为 Material / Cupertino 两套分支补了回归测试。

切换示意（当前 API）：

```dart
PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  title: '旧应用',
  home: const HomePage(),
);
```

如果不满足上述条件，**停留在 Host 模式没有关系**：它本来就是设计基线推荐给存量应用的长期稳定入口，不是临时过渡品。

## 当前已知限制

| 限制 | 影响 | 应对 |
|---|---|---|
| 首批没有结构型组件 | 使用 `Scaffold`、AppBar、TabBar 等的页面不能直接切到 `CupertinoApp` | 继续 Host 模式；结构组件待设计确认 |
| `PlatformApp` 没有主题参数 | 旧应用的 `ThemeData` 无法直接传入 `PlatformApp` | 保留 Host 模式；主题方案待确认 |
| 语义组件参数少于原生控件 | 旧页面的样式/高级参数不能一一对应 | 用原生控件逃生口，或扩展 kit 能力；不要盲目删除样式 |
| 没有自动迁移工具 | 页面调用必须手动替换或业务层薄包装 | 按页面分批替换；后续再评估 codemod / facade |
| 第三方 kit 能力可能不全 | 缺失的能力在调用时抛 `PlatformCapabilityMissing` | 先限定在该 kit 支持的能力范围，或补能力实现 |

## 迁移检查清单

- [ ] 所有 `MaterialApp` 宿主都已在 `builder` 中挂 `PlatformHost`，且页面与弹层位于其子树内；
- [ ] 新页面调用使用语义组件；必须保留的原生控件有明确理由，而不是遗漏改写；
- [ ] 涉及的旧包装组件已经选择“改内部实现”或“改调用点”，没有两套名字长期并行且无负责人；
- [ ] 每个已迁移页面在 Material 与 Cupertino 环境下都验证过：布局、禁用态、错误态、弹层返回值、无障碍标签；
- [ ] 未使用 `PlatformScaffold` 等尚不存在的 API；切到 `PlatformApp` 之前重新核对结构组件能力；
- [ ] 使用镜像站拉取依赖；发布前不要假设四个包能从 pub 直接安装（仓库内通过 workspace，或使用路径 / Git 依赖）。

## 常见疑问

**能否让 `PlatformHost` 自己把页面里的 `ElevatedButton` 重写成自适应按钮？**
不能。Dart / Flutter 没有在运行期替换其他包控件构造器的机制；这需要改调用点或代码改写工具。这是 A 方案需要逐页改代码的原因，也是 B、C 两种方案被列为后续可选项的原因。

**如果只改 import，页面能编译吗？**
不能。即使通过同名 facade 保留了类型名，构造函数参数、返回类型和依赖的祖先也会影响旧页面；Dart 的静态类型会直接暴露这些差异。把“名字一样”当成“无需改动”会低估迁移量。

**我只有 Material 一个 kit，迁移有意义吗？**
有：语义组件带来统一的页面写法，未来加 Cupertino 或第三方 kit 时页面无需重写；但如果你确定永远只面向 Material，也可以直接使用原生 Material 组件，不必强行采用这一层。
