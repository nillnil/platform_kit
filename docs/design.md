# PlatformKit · v0.3 设计基线：包命名、四包结构、双入口与旧 App 迁移

> 状态：设计基线 v0.3（2026-12-30），保留立项时的设计决策与取舍，**不是当前 API 清单**。四包实现已在 `v0.1.0` 落地，尚未发布到包源；当前能力、参数与使用方式以[使用指南](guide/quickstart.md)和代码为准。
>
> **实现状态说明（2026-12-31）：** 当前代码以四个发布包 `packages/`、`examples/gallery/` 与 `tool/contract_suite/` 为准。与本文的初始范围相比，落地版本已扩展为 8 个语义控件（新增 `PlatformCheckbox` 与 `PlatformAppBar`）和 2 个弹层，所有控件与弹层都支持 `overrides` 及对应 `Options`（`transform` 加原生 `build` / `present` 钩子）；本文中“首批 6 个控件”等描述属于历史设计记录。其他已确定细节：`showPlatformDialog` / `showPlatformActionSheet` 的空 `actions` 同步抛 `ArgumentError`；`MaterialAppShell` 总是把 `builder` 的内容包在 `Material` 中，`CupertinoAppShell` 不额外添加 Material 祖先；`PlatformApp` 仍不提供应用级主题参数；`PlatformHost` 按 capabilities 顺序应用 `PlatformHostWrapper`；传入的本地化 delegate / locale 列表不做额外合并；`PlatformTextField` 在未传入 `controller` 时内部创建并释放，传入时由调用方释放。为了直接兼容 `CupertinoPageScaffold.navigationBar`，`PlatformAppBar` 实现了 Flutter SDK 提供的 `ObstructingPreferredSizeWidget` 接口；这是对下文“core 不 import cupertino”边界的唯一实现例外，不引入额外的 UI 包依赖。第三方 `harmony_ui` 片段仍是未编译示意，不是仓库交付或测试目标。文中的开放问题保留为后续设计议题，当前实现选择见使用指南。
> 本版重点回答三件事：
>
> 1. 包怎么命名、目录怎么摆：四个第一方包，其中一个是聚合包；
> 2. App 入口怎么设计：`PlatformApp` 和 `PlatformHost` 为什么都要、各自何时用；
> 3. 已有 App 怎么接进来：有没有纯配置做法，实际迁移路径是什么。
>
> 命名说明：2026-12-30 通过镜像站 API 查询，`platform_kit`、`platform_kit_core`、`platform_kit_material`、`platform_kit_cupertino` 均未查到同名包（API 返回 404）。PlatformKit 是项目与聚合包的名字；四个发布包统一使用 `platform_kit` 前缀。名称占用情况会变化，发布前需要重新核对。仓库根目录为 `platform_kit/`，根 `pubspec.yaml` 的 `name` 为 `platform_kit_workspace`，且不发布。

---

## 1. 一页摘要

- **四个第一方包**：`platform_kit_core`（核心）、`platform_kit_cupertino`、`platform_kit_material`（两个适配包）、`platform_kit`（聚合包）。聚合包只做依赖和重导出；装它一次，core、cupertino、material 三个包全部到位。
- **包名与品牌**：项目叫 **PlatformKit**，聚合包直接叫 `platform_kit`。它只依赖并重导出 `platform_kit_core`、`platform_kit_cupertino`、`platform_kit_material`；其他三个包各自只依赖 `platform_kit_core`。四个发布名在 2026-12-30 的镜像站查询中均返回 404，但这只是查询结果，不是名称预留。
- **两个 App 入口**：
  - `PlatformApp`：新 App 或准备完成迁移的 App 使用。它根据平台选 kit，并让当前 kit 构建对应的原生 App 壳（MaterialKit → `MaterialApp`，CupertinoKit → `CupertinoApp`，第三方 kit → 它自己的壳）。
  - `PlatformHost`：已有 App 或需要嵌入完整产品时使用。保留应用自己的 `MaterialApp` / `CupertinoApp`，只在 `builder` 中注入当前 kit。
  - 两者共用同一套 kit 解析、`PlatformKitScope` 和语义组件；区别只是“谁来创建 App 壳”。
- **core 预设平台归属**：iOS / macOS 默认归 `cupertino`，Android / Windows / Linux / Fuchsia 默认归 `material`；web 跟随浏览器所在宿主操作系统。传入对应 kit 后，应用默认不用写映射。
- **语义 API 由本库拥有**：`PlatformTextField` 等组件自己声明参数（`controller`、`focusNode`、`label`…），接受这些参数定义会与官方长期保持同名/同义；不提供自动镜像或自动透传。原生样式、主题、控制器之外的原生专属类型不进入 core；官方新增参数时，只要行为默认兼容，旧代码可以继续工作，是否需要吸收由 kit 决定。
- **主题边界**：本版不建立统一主题 token 系统，不恢复 v0.1 的 `PlatformThemeData`。`PlatformHost` 模式下主题归宿主 App；`PlatformApp` 模式下由各 kit 的原生 App 壳决定默认主题并提供各自的原生配置口。`PlatformApp` 的主题配置口具体形状列为待确认项，core 不接受 `ThemeData` / `CupertinoThemeData` / `OhosThemeData`。
- **旧 App 没有纯配置的一键切换**：不加任何组件改名，可以通过 `PlatformHost` 开始渐进接入；要变成 `PlatformApp` 的完整原生壳，必须先把页面从 Material 专属依赖中迁出来。首版不提供同名兼容入口或 codemod；它们列为后续可选的迁移工具，不阻塞库上线。
- **首批范围不变**：6 个控件 + 2 个弹层函数 + 宿主包装能力 + 新增的 App 壳能力；结构组件、表单状态、选择器等继续暂缓。

相对 v0.2 的主要变化：

| 项目 | v0.2 | v0.3 |
|---|---|---|
| 包结构 | 三包：核心 + Cupertino 适配 + Material 适配 | 四包：`platform_kit_core` + `platform_kit_cupertino` + `platform_kit_material` + 聚合包 `platform_kit` |
| App 入口 | 没有 `PlatformApp`，只有 `PlatformHost` | 双入口：`PlatformApp` + `PlatformHost` |
| App 级参数 | 全部交回宿主 | `PlatformApp` 承担跨 kit 的 App 级共享参数；原生专属参数仍留在 kit / 原生层 |
| 主题 | 全部交回宿主，没有库内主题入口 | 仍需宿主/原生主题；`PlatformApp` 模式下由 kit 的壳管；统一主题系统仍不做 |
| 迁移 | 未展开 | 专节说明：无纯配置全局替换；`PlatformHost` 渐进迁移，页面迁完后再切到 `PlatformApp` |
| 扩展 | kit 能力 + `resolve` | 增加 `PlatformAppShell` 能力；第三方 kit 可提供自己的 App 壳，其余机制不变 |
| 平台预设、web、语义契约 | v0.2 已确定 | 保持不变，只更新包名、入口与命名 |

---

## 2. 目标、非目标与原则

### 2.1 目标

- 新建应用只依赖一个聚合包，就能拿到 core、Material kit、Cupertino kit 和统一的 `PlatformApp`；也可以只依赖一个适配包，不引入另一个 kit。
- 已有应用保持自己的 `MaterialApp` / `CupertinoApp` 和已有页面结构，通过 `PlatformHost` 开始按页接入，不要求先大改根 App。
- 需要完整原生 App 壳的应用，用 `PlatformApp` 把 App 级共享参数交给当前 kit 的原生 App；core 不直接依赖 Material / Cupertino。
- 业务代码中不写平台判断来选择 UI 控件；默认平台归属由 core 预设，单个平台或单个组件可覆盖。
- 每个 kit 自己负责原生感：控件选择、尺寸与触控区、字体层级、动效、弹层结构。语义层不规定像素。
- 平台归属、单个组件能力、整个 kit、App 壳都可以扩展或替换，不需要修改 core 源码。
- core 只依赖 Flutter SDK 的基础库；第三方 kit 只依赖 core 的公开适配入口。

### 2.2 非目标（本版）

- 不追求各端像素一致；不建立跨平台圆角、间距、字号、阴影规范。
- 不包装所有 Flutter 控件。`Text`、`Icon`、`Row`、`Padding`、动画等基础原语直接使用 Flutter。
- 不提供官方 API 的自动镜像或“参数直通包装器”。进入语义 API 的每个参数都应是本库的显式设计决定。
- 不创建统一主题 token 系统、不拥有路由库、不接管应用业务状态。
- 不提供第一方 Harmony 实现，也不在 core 中硬编码 Harmony 检测。
- 不提供运行时动态加载 kit；kit 在编译期进入应用，运行期只做选择。
- 不做全局可变注册表；不使用全局 `currentMode` 状态。
- 首版不提供“改一行配置就把旧 App 全量替换为自适应组件”的迁移器；不承诺在 `CupertinoApp` 下兼容只认识 Material 的旧页面。

### 2.3 设计原则

1. **Semantic intent, native expression.** API 表达“做什么”：主操作、危险操作、打开确认框；不表达“长什么样”：elevation、圆角、墨水波纹。
2. **预设归属，不等于写死。** core 提供开箱即用的平台归属；实际选择顺序为 `resolve → 预设 → fallback → 单 kit`。
3. **一个能力，一个契约。** 每个语义组件对应一个能力；kit 由能力对象组成，不是不断膨胀的单一接口。
4. **不静默降级。** kit 要么实现某个能力的全部约定，要么不实现；调用到缺失能力时显式报错，不偷偷换成别的 kit 的实现。
5. **显式参数契约，原生类型留在 kit。** core 自己声明语义参数；原生样式、原生主题、平台专属配置类型只出现在 kit 包。同名不等于自动镜像：参数面由本库控制。
6. **显式注入。** 当前 kit 由 `PlatformApp` 或 `PlatformHost` 注入，通过 `InheritedWidget` 向下传递；测试和预览可以通过环境覆盖切换。
7. **逃生口是原生控件。** 单个页面需要平台特性时，直接使用原生控件；不为它把整套原生参数搬进语义 API。
8. **渐进采用。** 新 App 可以用完整入口；旧 App 可以先嵌入 `PlatformHost`，再逐页迁移；不强迫一次切根。

---

## 3. 语义层到底是怎么工作的

结论先行：**语义层只做四件事——接收语义参数、找到当前 kit、把参数整理为 Spec、调用 kit 实现的某个能力。** 它不决定外观，也不直接创建任何 Material / Cupertino 控件。

### 3.1 四个角色

以按钮为例，一个能力由以下四部分组成：

| 角色 | 所在位置 | 谁编写 | 职责 |
|---|---|---|---|
| 语义 Widget：`PlatformButton` | `platform_kit_core` 的 `platform_kit_core.dart` 入口 | 库 | 接收业务参数；取得当前 kit；生成 Spec；调用能力。 |
| Spec：`PlatformButtonSpec` | `platform_kit_core` 的 `kit.dart` 入口 | 库 | 不可变的语义数据：标签、回调、变体、加载态、调用方传入的 Widget 槽位。不含原生样式类型。 |
| 能力契约：`PlatformButtonBuilder` | `platform_kit_core` 的 `kit.dart` 入口 | 库 | 规定 kit 必须实现什么方法；同时是查找能力时使用的类型。 |
| Kit 实现：`MaterialButtonBuilder` / `CupertinoButtonBuilder` / 第三方实现 | 各自的 kit 包 | kit 作者 | 把 Spec 映射成原生 Widget；决定原生参数、默认值和原生视觉。 |

另外有两个贯穿全局的角色：

- **`PlatformKit`**：一个带 `id` 的容器，里面是一组能力对象。`MaterialKit`、`CupertinoKit` 和第三方 kit 都是不同配置的 `PlatformKit`。
- **`PlatformHost` / `PlatformApp` + `PlatformKitScope`**：应用选择其中一个入口。入口用同一套解析逻辑选出当前 kit，并通过 `PlatformKitScope` 把 kit 注入 Widget 树；App 模式下还会调用 kit 的 `PlatformAppShell` 创建原生 App。

```text
应用入口
  ├─ PlatformApp ── 选 kit ── 注入 PlatformKitScope ── 调用 PlatformAppShell 创建 MaterialApp / CupertinoApp / 第三方壳
  └─ PlatformHost ─ 选 kit ── 注入 PlatformKitScope ── 包在宿主 MaterialApp / CupertinoApp 的 Navigator 外层
                                    │
                                    ▼
                        PlatformButton / showPlatformDialog / …
                                    │
                                    ▼
                        kit.capability<能力契约>() ──► kit 包里的原生实现
```

### 3.2 最小机制

`PlatformKitId`、`PlatformKit`、`PlatformKitScope` 都很小。下面的代码是示意，用来固定类型关系：

```dart
@immutable
final class PlatformKitId {
  const PlatformKitId(this.value);

  final String value;

  static const material = PlatformKitId('material');
  static const cupertino = PlatformKitId('cupertino');

  @override
  bool operator ==(Object other) =>
      other is PlatformKitId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'PlatformKitId($value)';
}

class PlatformKit {
  const PlatformKit({required this.id, required this.capabilities});

  final PlatformKitId id;

  /// 能力对象列表。例如 MaterialButtonBuilder、CupertinoAppShell 等。
  final List<Object> capabilities;

  /// 按能力契约类型查找。找不到时返回 null，由调用方决定如何报错。
  T? capability<T extends Object>() {
    for (final capability in capabilities) {
      if (capability is T) return capability;
    }
    return null;
  }
}
```

`PlatformHost` / `PlatformApp` 在构建时把选中的 kit 写入 `PlatformKitScope`（一个 `InheritedWidget`）。语义 Widget 从 `context` 取得它：

```dart
class PlatformKitScope extends InheritedWidget {
  const PlatformKitScope({super.key, required this.kit, required super.child});

  final PlatformKit kit;

  static PlatformKit of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PlatformKitScope>();
    assert(scope != null, '当前 BuildContext 上方没有 PlatformKitScope，请确认已使用 PlatformApp 或 PlatformHost');
    return scope!.kit;
  }

  static PlatformKit? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlatformKitScope>()?.kit;

  @override
  bool updateShouldNotify(PlatformKitScope oldWidget) => kit != oldWidget.kit;
}
```

任何语义组件的 `build` 都只有同一种骨架：

```dart
final kit = PlatformKitScope.of(context);
final builder = kit.capability<PlatformButtonBuilder>();
if (builder == null) {
  throw PlatformCapabilityMissing(kit.id, PlatformButtonBuilder);
}
return builder.buildButton(context, spec);
```

它和下面这种“传统自适应组件”不同：

```dart
// 不采用：core 里写平台分支，所有 kit 的依赖都堆进 core。
if (Platform.isIOS) {
  return CupertinoButton(...);
}
return FilledButton(...);
```

采用能力契约后，新增一个 Harmony kit 只需要增加一个新的 kit 包和能力实现，core 的 `PlatformButton` 不用改；也不存在“core 里漏写某个平台分支”的问题。

### 3.3 端到端例子：`PlatformButton`

以下代码是示意，省略了尺寸、loading 指示器、图标排版等 helper，不是已经编译过的实现；目的只是展示每层边界。

**第一步：core 里的语义 Widget。**

```dart
class PlatformButton extends StatelessWidget {
  const PlatformButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = PlatformButtonVariant.primary,
    this.size = PlatformControlSize.medium,
    this.loading = false,
    this.leading,
    this.trailing,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final Widget? leading;
  final Widget? trailing;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final kit = PlatformKitScope.of(context);
    final builder = kit.capability<PlatformButtonBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformButtonBuilder);
    }

    return builder.buildButton(
      context,
      PlatformButtonSpec(
        label: label,
        // loading 或已禁用时，kit 一定收到不可点击的 onPressed。
        onPressed: loading ? null : onPressed,
        variant: variant,
        size: size,
        loading: loading,
        leading: leading,
        trailing: trailing,
        expand: expand,
      ),
    );
  }
}
```

这里没有任何 Material / Cupertino 类型，也没有平台判断。

**第二步：core 里的 Spec 和能力契约。**

```dart
@immutable
final class PlatformButtonSpec {
  const PlatformButtonSpec({
    required this.label,
    required this.onPressed,
    required this.variant,
    required this.size,
    required this.loading,
    this.leading,
    this.trailing,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final Widget? leading;
  final Widget? trailing;
  final bool expand;
}

abstract interface class PlatformButtonBuilder {
  Widget buildButton(BuildContext context, PlatformButtonSpec spec);
}
```

Spec 里放的是 `VoidCallback`、`String`、语义枚举、调用方传入的 `Widget`。这些都不属于某一种 UI 体系。

**第三步：Material kit 实现这个能力。**

```dart
final class MaterialButtonBuilder implements PlatformButtonBuilder {
  const MaterialButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    final colors = Theme.of(context).colorScheme;
    final child = _MaterialButtonContent(spec); // helper：loading、leading/trailing、尺寸

    return switch (spec.variant) {
      PlatformButtonVariant.primary => FilledButton(
          onPressed: spec.onPressed,
          child: child,
        ),
      PlatformButtonVariant.secondary => OutlinedButton(
          onPressed: spec.onPressed,
          child: child,
        ),
      PlatformButtonVariant.plain => TextButton(
          onPressed: spec.onPressed,
          child: child,
        ),
      PlatformButtonVariant.destructive => FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: spec.onPressed,
          child: child,
        ),
    };
  }
}
```

**第四步：Cupertino kit 实现同一个能力。**

```dart
final class CupertinoButtonBuilder implements PlatformButtonBuilder {
  const CupertinoButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    final isPlain = spec.variant == PlatformButtonVariant.plain;

    return CupertinoButton(
      onPressed: spec.onPressed,
      color: isPlain ? null : _cupertinoFill(context, spec.variant),
      padding: _cupertinoPadding(context, spec.size),
      child: spec.loading
          ? const CupertinoActivityIndicator()
          : _CupertinoButtonLabel(spec), // helper：文字、leading/trailing、危险操作文字色
    );
  }
}
```

两个 kit 都可以使用自己的原生参数、自己的默认尺寸、自己的颜色来源；它们只需要兑现“禁用、加载中不可点击、四种变体在语义上可区分、内容可访问”这些共同契约。

**一次调用实际走过的路径：**

```text
业务页面
  PlatformButton(label: '删除账号', variant: destructive, onPressed: ...)
        │
        ▼
PlatformKitScope.of(context)                     ← PlatformApp / PlatformHost 注入的当前 kit
        │
        ▼
kit.capability<PlatformButtonBuilder>()          ← 按契约类型取能力
        │
        ├─ MaterialKit → MaterialButtonBuilder
        │                   └─ FilledButton(style: error 配色, ...)
        │
        └─ CupertinoKit → CupertinoButtonBuilder
                            └─ CupertinoButton(...)
```

对应的外观由 kit 决定：

| 语义 | MaterialKit（示意） | CupertinoKit（示意） |
|---|---|---|
| `primary` | `FilledButton` | 填充式 `CupertinoButton` 样式 |
| `secondary` | `OutlinedButton` | 次级/有色 `CupertinoButton` 样式 |
| `plain` | `TextButton` | 无填充 `CupertinoButton` |
| `destructive` | `FilledButton` + `colorScheme.error` | 危险操作样式（颜色和排版由 kit 决定） |
| `loading` | `CircularProgressIndicator`，点击被禁用 | `CupertinoActivityIndicator`，点击被禁用 |
| `size` | Material 原生的最小尺寸 / padding | Cupertino 原生的 `minimumSize` / padding |

> `size` 表达的是相对的尺寸意图（小 / 中 / 大），不是跨端像素承诺。各 kit 按自己的规范映射。

### 3.4 和原生参数到底是什么关系

这一版把措辞说准确：**语义 API 的参数由本库显式声明，而不是官方 API 的镜像或反射。** 因此像 `PlatformTextField` 的 `controller`、`focusNode`、`label`、`obscureText` 这些字段与原生同名/同义是正常的，也是已经接受的设计；它们不会因为官方改了同名参数就自动失效。

需要区分三种变化：

1. **官方给 `TextField` 增加一个新的可选参数。** core 的 `PlatformTextField` 不增加字段，旧业务代码不用改；`MaterialTextFieldBuilder` 可以暂时原样把 Spec 映射到 `TextField`，继续得到官方的默认行为。是否把这个新能力提升成 core 语义，是单独的设计决定。
2. **官方修改某个内部控件的构造参数或默认样式。** 通常只需要 kit 包升级自己的映射实现，core 与业务代码不需要改；如果语义约定确实变了，才发 core 的语义版本。
3. **语义层自己决定新增一个参数。** 这是本库的显式 API 变化，需要设计、文档和两个内置 kit 的契约测试；不是被官方更新追着走的结果。

仍有成本要承认：每个语义字段都需要在 Material、Cupertino 和第三方 kit 中各自映射与测试；原生控件的某些能力不会自动出现在语义 API 里。这正是下面门槛存在的原因。

**进入核心语义 API 的门槛：**

- 这个参数表达的是业务意图，而不是某个平台的外观属性；
- 对所有首批 kit 都成立，或各 kit 能给出行为等价、可测试的实现；
- 不要求 core 认识原生主题、样式或原生专属控制器类型；
- 删掉它以后，业务代码仍能用原生逃生口完成同一件事。

**能力完整性规则：** 一个 kit 要么实现某个 capability 的全部语义约定，要么不实现它。比如一个只做 Material 按钮的 demo kit，可以只提供 `PlatformButtonBuilder`；页面用到 `PlatformSwitch` 时会得到清晰的 `PlatformCapabilityMissing`，而不是突然出现一个不同 kit 的开关。内置 kit 应实现首批清单中的全部能力，并由共享契约测试保证。

### 3.5 其他组件只是同一模式的重复

**文本输入** 同样有一个 `PlatformTextFieldSpec` 和 `PlatformTextFieldBuilder`。映射差异由各自 kit 处理：

| 语义字段 | MaterialKit | CupertinoKit |
|---|---|---|
| `label` | `InputDecoration.labelText` | 用作字段语义标签；字段名称的视觉呈现按 Cupertino 表单风格处理 |
| `hintText` | `InputDecoration.hintText` | `CupertinoTextField.placeholder` |
| `errorText` | `InputDecoration.errorText` | kit 负责错误提示的呈现与无障碍语义 |
| `controller` / `focusNode` / `keyboardType` / `textInputAction` / `onChanged` / `onSubmitted` | 直接使用原生控件对应能力 | 直接使用原生控件对应能力 |
| `obscureText` / `readOnly` | 原生属性 | 原生属性 |

这里没出现的 `prefix`、`suffix`、`clearButtonMode`、`maxLength` 等，不是遗漏，而是刻意不进入首批语义 API；它们各自在原生控件里的行为并不等价。

**弹层** 是“能力不一定返回 Widget”的例子。`showPlatformDialog` 本身就是一个能力调用：

```dart
Future<T?> showPlatformDialog<T>({
  required BuildContext context,
  required String title,
  String? message,
  required List<PlatformAction<T>> actions,
  bool barrierDismissible = true,
}) {
  final kit = PlatformKitScope.of(context);
  final presenter = kit.capability<PlatformDialogPresenter>();
  if (presenter == null) {
    throw PlatformCapabilityMissing(kit.id, PlatformDialogPresenter);
  }
  return presenter.presentDialog(
    context,
    PlatformDialogSpec<T>(
      title: title,
      message: message,
      actions: actions,
      barrierDismissible: barrierDismissible,
    ),
  );
}
```

- `MaterialDialogPresenter` 内部用 `showDialog` + `AlertDialog`。
- `CupertinoDialogPresenter` 内部用 `showCupertinoDialog` + `CupertinoAlertDialog`。
- 两者返回同一种业务结果：点选某个操作返回该操作的 `value`；点击遮罩或系统返回且允许关闭时返回 `null`。

操作表 `showPlatformActionSheet` 使用同样的 `PlatformActionSheetPresenter` 模式，Material 侧是底部操作列表，Cupertino 侧是 `CupertinoActionSheet`。

**App 壳** 是唯一一个“能力返回整个 App”的契约：`PlatformAppShell` 由 kit 实现，`PlatformApp` 负责选 kit 并把共享的 App 级参数作为 Spec 交给它。详见 §5.2 与 §7.4。

---

## 4. 包命名、边界与依赖

### 4.1 命名：PlatformKit 与四个包

**结论：**

| 角色 | 推荐发布名 | 本地目录 | 镜像站查询（2026-12-30） |
|---|---|---|---|
| 核心 | `platform_kit_core` | `packages/platform_kit_core/` | 未查到同名包（API 404） |
| Material 适配 | `platform_kit_material` | `packages/platform_kit_material/` | 未查到同名包（API 404） |
| Cupertino 适配 | `platform_kit_cupertino` | `packages/platform_kit_cupertino/` | 未查到同名包（API 404） |
| 聚合包 | **`platform_kit`** | `packages/platform_kit/` | 未查到同名包（API 404） |

理由：

- **品牌名 PlatformKit，聚合包与品牌同名。** 四个发布名统一使用 `platform_kit` 前缀：`platform_kit` 是聚合包，`platform_kit_core` 是核心，两个适配包分别是 `platform_kit_cupertino` 与 `platform_kit_material`。用户首选只记一个名字 `platform_kit`；只要单端时仍可按角色选适配包。
- **聚合包不叫 `kit` 的变体，避免概念冲突。** core 内已经有 `PlatformKit`，适配包里又有 `MaterialKit`、`CupertinoKit`；聚合包沿用项目名 `platform_kit`，一眼就能看出它是“整套 PlatformKit 的入口”，而不是又一个 kit 实现。
- **目录与发布名保持一致。** core 目录是 `packages/platform_kit_core/`，两个适配包是 `packages/platform_kit_cupertino/`、`packages/platform_kit_material/`，聚合包是 `packages/platform_kit/`。仓库根目录 `platform_kit/` 不是发布包；根 `pubspec.yaml` 的 `name` 用 `platform_kit_workspace` 且 `publish_to: none`。

> 名称可用性只是 2026-12-30 的镜像站 API 查询结果，不等于被保留。正式开始发布时需重新查询；决定采用后尽早发布占位。

### 4.2 四个包各自负责什么

| 包 | 依赖 | 入口与公开内容 | 不包含什么 |
|---|---|---|---|
| `platform_kit_core` | Flutter SDK，仅此而已 | `platform_kit_core.dart`：应用侧入口——`PlatformApp`、`PlatformHost`、环境类型、语义组件、弹层函数、公共基础类型。`kit.dart`：适配器侧入口——`PlatformKit`、`PlatformKitId`、`PlatformAppSpec`、`PlatformAppShell`、`PlatformHostWrapper`、各能力契约与 Spec、`PlatformCapabilityMissing`。 | 不 import `package:flutter/material.dart` / `package:flutter/cupertino.dart`；不依赖任何 kit；不包含具体原生控件。 |
| `platform_kit_cupertino` | `platform_kit_core` + Flutter SDK | `CupertinoKit`、`CupertinoAppShell`、6 个控件 Builder + 2 个弹层 Presenter；`platform_kit_cupertino.dart` 重导出 core 应用侧入口。 | 不依赖 `platform_kit_material`，不依赖 Material 库。 |
| `platform_kit_material` | `platform_kit_core` + Flutter SDK | `MaterialKit`、`MaterialAppShell`、6 个控件 Builder + 2 个弹层 Presenter；`platform_kit_material.dart` 重导出 core 应用侧入口。 | 不依赖 `platform_kit_cupertino`，不依赖 Cupertino 库。 |
| `platform_kit` | `platform_kit_core`、`platform_kit_cupertino`、`platform_kit_material`（+ Flutter SDK 以声明 Flutter 约束） | `platform_kit.dart` 重导出 core 应用侧入口、Cupertino 入口、Material 入口。 | 没有自己的逻辑、没有新的公开类型；不重导出 `kit.dart`。 |

**为什么需要第四个包：** 只有 core + 两个适配包时，想同时支持两端的用户要自己写三行依赖、管理三个版本；聚合包把这件事变成一行 `platform_kit: ^…`。它不复制代码，只依赖并重导出；“引入一次就带上三个包”指的就是它。同时，只要 Cupertino 的用户仍然不必下载 Material 包。

### 4.3 安装与引入方式

| 想做的事 | pubspec 里直接写 | 业务代码里的 import |
|---|---|---|
| Material + Cupertino 都要（推荐） | `platform_kit` | `package:platform_kit/platform_kit.dart` |
| 只用 Cupertino | `platform_kit_cupertino`（core 自动被拉入） | `package:platform_kit_cupertino/platform_kit_cupertino.dart` |
| 只用 Material | `platform_kit_material`（core 自动被拉入） | `package:platform_kit_material/platform_kit_material.dart` |
| 两个 kit 都要但不用聚合包 | `platform_kit_material` + `platform_kit_cupertino` | 分别 import 两个包 |
| 写自定义 kit / 只使用 core 能力契约 | `platform_kit_core` | `package:platform_kit_core/platform_kit_core.dart`、`package:platform_kit_core/kit.dart` |

**全量引入：**

```yaml
# pubspec.yaml
dependencies:
  flutter:
    sdk: flutter
  platform_kit: ^0.1.0
```

```dart
// 一个 import 即可拿到 PlatformApp、PlatformHost、语义组件、MaterialKit、CupertinoKit。
import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';
```

**只装 Cupertino：**

```yaml
dependencies:
  platform_kit_cupertino: ^0.1.0
```

```dart
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';
```

这个 import 同时提供 `PlatformApp` / `PlatformHost` / 语义组件（core 重导出）与 `CupertinoKit`。`platform_kit_core` 已经作为 `platform_kit_cupertino` 的依赖被 `pub get` 自动装上，不需要、也不建议在应用 `pubspec.yaml` 里重复声明；这不影响“包是分开发布的”或“只需要 Cupertino 时不会拉入 Material”。如果团队希望依赖声明是自解释的，显式再写一行 `platform_kit_core` 也无害，但业务 import 仍然只需适配包入口。

两个 kit 都要、又不用聚合包时：

```dart
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';
import 'package:platform_kit_material/platform_kit_material.dart';
```

两个包重导出的是同一个 core 库中的声明，不会产生同名冲突；core 也只会有一份。第三方 kit 包不依赖内置 kit，只依赖 core 并重导出 core 应用入口；`harmony_ui` 的完整接入示例见 §6.2。

### 4.4 依赖方向与硬规则

```text
应用代码
  ├─ 全量：platform_kit
  │          ├──► platform_kit_core
  │          ├──► platform_kit_cupertino ──► platform_kit_core
  │          └──► platform_kit_material  ──► platform_kit_core
  ├─ 单 kit：platform_kit_cupertino 或 platform_kit_material ──► platform_kit_core
  └─ 第三方 kit 包（例如 platform_kit_harmony）──────────────► platform_kit_core
```

硬规则：

- `platform_kit_core` 的 `lib/` 不得 import `package:flutter/material.dart`、`package:flutter/cupertino.dart`，也不得依赖任何 kit 包或第三方 UI 包；测试辅助代码除外，且测试目录不进入发布包。
- `platform_kit_cupertino` 与 `platform_kit_material` 互不依赖；它们只从 `package:platform_kit_core/platform_kit_core.dart`、`package:platform_kit_core/kit.dart` 使用 core 的公开入口，不 import core 的 `src/`。
- 适配包只重导出 core 的应用侧入口，不重导出 `kit.dart`。第三方或业务要写自定义能力时，直接依赖 core。
- `platform_kit` 不包含业务逻辑、不定义新 API、不重导出 `kit.dart`。它只做依赖聚合和 app 侧重导出。
- 第三方 kit 不需要改 core 的 enum 或注册表；提供一个 `PlatformKit` 对象即可（见 §6）。

### 4.5 版本与发布

- 四个包使用同一个版本号（草案占位 `0.1.0`）；内部依赖使用与当前版本兼容的约束（草案里写 `^0.1.0`，正式发布时按 semver 与预发布规则确定）。
- 发布顺序固定：`platform_kit_core` → `platform_kit_cupertino` / `platform_kit_material`（可并行）→ `platform_kit`。
- 一次锁步发布包含四个包；即使聚合包本身没有代码改动，也跟同一版本，避免出现 `platform_kit` 0.1.1 却引用旧适配包的组合。
- 第三方 kit 声明自己兼容的 core 版本范围；core 在 0.x 阶段的破坏性变更加在 CHANGELOG 中。
- 依赖边界由 CI 扫描（§8.4）；发布前四个包分别做 `dart pub publish --dry-run`。

### 4.6 入口命名规则

入口文件名跟包名对齐，避免“包名叫 A，入口却叫 B”的错位：

- core：`package:platform_kit_core/platform_kit_core.dart`（应用侧）、`package:platform_kit_core/kit.dart`（适配侧）。
- cupertino：`package:platform_kit_cupertino/platform_kit_cupertino.dart`。
- material：`package:platform_kit_material/platform_kit_material.dart`。
- 聚合包：`package:platform_kit/platform_kit.dart`。
- `src/` 下的实现文件一律不是公开 API，不保证稳定；业务代码只从上述公开入口导入。

---

## 5. App 集成：`PlatformApp` 与 `PlatformHost` 双入口

### 5.1 两个入口怎么选

| 你的情况 | 推荐入口 | App 壳由谁创建 | 迁移/改造成本 |
|---|---|---|---|
| 新 App，从第一页开始用语义组件 | `PlatformApp` | 当前 kit 的 `PlatformAppShell`（MaterialKit → MaterialApp，CupertinoKit → CupertinoApp） | 低；直接按语义组件写页面 |
| 已有 App，想先接入能力 | `PlatformHost` | 应用自己原来的 `MaterialApp` / `CupertinoApp` | 低；先加一层 builder，不用改组件名 |
| 已有 App，但页面还大量依赖 Material（Scaffold、MaterialLocalizations 等） | `PlatformHost` 先用；迁完再评估 `PlatformApp` | 原有宿主 App | 中；逐页迁移 |
| 纯 Material 或纯 Cupertino 应用 | 两者都行 | 单 kit 时 `PlatformApp` 也会在所有平台用该 kit 的原生 App | 单 kit 时最低 |
| 作为子页面/插件嵌入别的 App | `PlatformHost` | 外部宿主 App | 只包需要的子树即可 |
| 需要应用级原生壳和原生转场（新 App） | `PlatformApp` | 当前 kit | 首版注意页面结构能力缺口（§5.6、§10.1） |

两者都是第一等入口，不是“旧方案 vs 替代方案”：`PlatformHost` 负责渐进接入，`PlatformApp` 负责完整 App 集成。它们共用同一套解析器、Scope 和语义能力，因此页面从 Host 迁到 App 不需要改 `PlatformXxx` 调用。

### 5.2 `PlatformApp`：让 kit 创建原生 App 壳

`PlatformApp` 是一个 Widget，放在 `runApp` 的最外层。它的构建流程：

```text
PlatformApp(kits, resolve, fallback, environment, 共享 App 参数)
        │
        ├─ 1. 用与 PlatformHost 相同的规则选出当前 kit
        ├─ 2. 在当前 kit 中查找 PlatformAppShell；没有则抛 PlatformCapabilityMissing
        ├─ 3. 把共享 App 参数整理为 PlatformAppSpec
        ├─ 4. 调用 shell.buildApp(context, spec)
        │       MaterialKit.AppShell  → MaterialApp / MaterialApp.router
        │       CupertinoKit.AppShell → CupertinoApp / CupertinoApp.router
        │       第三方 kit 的壳     → 它自己的 App 壳（如 OhosTheme + 某官方 App）
        └─ 5. 把 PlatformKitScope 放在壳上方，页面、后续路由和弹层共享当前 kit
```

core 不写 `if (platform == iOS) CupertinoApp`；平台到 kit 的预设只决定“选哪个 kit”，具体创建哪种 App 由该 kit 提供的能力完成。这保持了 v0.2 的能力契约模式，同时把 App 壳也变成了可替换的能力。

**共享的 App 级参数（首版建议）：**

| 分组 | 参数 | 说明 |
|---|---|---|
| 选择 | `kits`、`resolve`、`fallback`、`environment` | 与 `PlatformHost` 完全相同的解析配置 |
| 路由（普通模式） | `home`、`routes`、`initialRoute`、`onGenerateRoute`、`onGenerateInitialRoutes`、`onUnknownRoute` | 通过 `PlatformApp(...)` 传入 |
| 路由（Router 模式） | `routerConfig` | 通过 `PlatformApp.router(...)` 传入；与普通模式互斥 |
| Navigator | `navigatorKey`、`navigatorObservers` | 普通模式可传；Router 模式由 `RouterConfig` 决定 |
| 应用信息 | `title`、`debugShowCheckedModeBanner` | 两种模式共用 |
| 本地化 | `locale`、`localizationsDelegates`、`supportedLocales`、`localeListResolutionCallback`、`localeResolutionCallback` | 由壳传给原生 App；壳保留自己的默认本地化 delegate |
| 包装 | `builder` | 与官方 App 的 `builder` 同签名的 `TransitionBuilder`；不支持/需要自己控制 Navigator 时由应用自行负责 |
| 恢复 | `restorationScopeId` | 透传给原生 App |

**首版不放进 `PlatformApp` 的参数：**

- 主题相关：`theme`、`darkTheme`、`themeMode`、`highContrastTheme` 等。本版不定义统一主题类型；`PlatformApp` 模式下由 kit 的壳采用其原生默认主题，并通过 kit 自己的原生主题选项（后续确定形状）开放定制。**这是 §10.1 的待确认项**，但方向是“主题类型留在 kit，core 不建 `PlatformThemeData`”。
- Material/Cupertino 专属的调试、性能、快捷键、滚动、系统栏等选项（例如 `showPerformanceOverlay`、`checkerboard*`、`scrollBehavior`、`shortcuts`、`actions`、`color`、`onGenerateTitle`、`onNavigationNotification`）。首版只收两个官方 App 都成立且各 kit 能一致兑现的共享字段；专属项留给 kit 壳或原生逃生口。
- `onGenerateInitialRoutes` 等较冷门的导航回调是否首版纳入可再议；字段列表在实现前逐项过一遍两个官方 App 的构造器，避免误以为“共享”而其实只有一边支持。

**新 App 用法：**

```dart
import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PlatformApp(
      kits: const [MaterialKit(), CupertinoKit()],
      title: 'Demo',
      home: const HomePage(),
    );
  }
}
```

- Android / Windows / Linux / Fuchsia：解析到 MaterialKit，壳构建 `MaterialApp`。
- iOS / macOS：解析到 CupertinoKit，壳构建 `CupertinoApp`。
- web：按浏览器所在宿主 OS 走同一张预设表（§5.4）。
- 只装一个 kit、`kits` 只放它时，所有平台都用它对应的 App 壳（单 kit 规则优先于预设；见 §5.4）。

**Router 模式用法：**

```dart
import 'package:platform_kit/platform_kit.dart';
import 'package:go_router/go_router.dart'; // 路由库只是示意，由应用自己选择

final router = GoRouter(/* ... */);

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PlatformApp.router(
      kits: const [MaterialKit(), CupertinoKit()],
      title: 'Demo',
      routerConfig: router,
    );
  }
}
```

页面转场由当前壳的原生 App 决定（MaterialApp 的 Material 转场、CupertinoApp 的 Cupertino 转场）；不需要 core 提供 `PlatformPage` 或接管路由库。Router 的路径解析、页面构造继续由应用选用的路由库完成。

**第三方 Provider 在 `PlatformApp` 下怎么办：** `PlatformHostWrapper` 只用于 `PlatformHost` 模式。使用 `PlatformApp` 的 kit 如果需要 `OhosTheme` 之类的 Provider，由该 kit 的 `PlatformAppShell` 在自己的 App 内部接好（例如在 builder 中包裹），因为 Provider 往往需要读取 App 内部的 `MediaQuery` / brightness，不能由 core 盲目包在最外层。

### 5.3 `PlatformHost`：保留宿主 App，只注入 kit

`PlatformHost` 的形态与 v0.2 保持一致，用于无法或不想替换根 App 的场景：

```dart
import 'package:flutter/material.dart';
import 'package:platform_kit/platform_kit.dart';

class LegacyApp extends StatelessWidget {
  const LegacyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Legacy App',
      theme: ThemeData(/* 应用自己的 Material 主题 */),
      home: const LegacyHomePage(),
      builder: (context, child) {
        return PlatformHost(
          kits: const [MaterialKit(), CupertinoKit()],
          child: child!,
        );
      },
    );
  }
}
```

要点：

- `PlatformHost` 必须在宿主 App 的 `builder` 中，包住 `child`。官方文档说明这个 `child` 是包住 Navigator（或 Router）的 `FocusScope`；把 Host 放在这里，才能让后续 push 的页面和弹层也位于 Scope 之下。只包 `home` 会导致新路由页面拿不到 kit。
- 常规写法要求 App 提供 `home` / `routes` / `routerConfig`，因此 `builder` 的 `child` 非空。若应用用 `builder` 自行替换 Navigator，需要自行确保 `PlatformHost` 位于有效的路由子树之上。
- 宿主继续拥有 App 壳、主题、本地化、路由与所有原生 App 参数； `PlatformHost` 只做 kit 解析、Scope 注入和可选的 `PlatformHostWrapper` 包装。
- 混合模式下 iOS 仍是 `MaterialApp` 壳，App 级转场、系统栏等仍由宿主决定；Cupertino kit 负责控件、输入和弹层。要纯 `CupertinoApp` 壳，走 `PlatformApp` 或应用自己按需使用 `CupertinoApp` 作为宿主。
- `MaterialApp` 本身也创建了供 Cupertino 控件使用的依赖（官方 `CupertinoApp` 文档明确指出这一点）；所以在 `MaterialApp` 宿主下使用 `CupertinoKit` 不需要 core 另外套主题。

### 5.4 平台归属与 kit 解析（两个入口共用）

```dart
@immutable
final class PlatformEnvironment {
  const PlatformEnvironment({required this.platform, this.isWeb = false});

  /// 当前运行环境：defaultTargetPlatform + kIsWeb。
  factory PlatformEnvironment.current() => PlatformEnvironment(
        platform: defaultTargetPlatform,
        isWeb: kIsWeb,
      );

  final TargetPlatform platform;
  final bool isWeb;
}
```

**core 的默认归属表：**

| 环境 | core 预设的 kit id | 说明 |
|---|---|---|
| iOS、macOS | `platform_kit_cupertino` → id `cupertino` | 官方 Cupertino 设计语言 |
| Android、Windows、Linux、Fuchsia | `platform_kit_material` → id `material` | 官方 Material 设计语言 |
| web（`isWeb: true`） | 跟随 `environment.platform` 使用上面同一张表 | `defaultTargetPlatform` 在 web 上返回浏览器所在宿主 OS；没有单独的 Web 平台枚举值 |

> web 示例：Windows 上的 Chrome → `TargetPlatform.windows` → 预设 material；iOS/iPadOS 浏览器 → 预设 cupertino。`isWeb` 只是环境能力标记，不参与默认 kit 选择，但会传给 `resolve` 供自定义规则使用。core 预设的是 **kit id**，不是具体类；id 对应哪个 kit 实例由传入的 `kits` 决定。

**选择顺序（`PlatformApp` 与 `PlatformHost` 完全一致）：**

1. 校验 `kits` 非空，且每个 `PlatformKitId` 最多出现一次；重复 id 抛 `ArgumentError`（第一项按列表顺序），空列表也抛 `ArgumentError`。
2. 计算 `env = environment ?? PlatformEnvironment.current()`。
3. 若提供了 `resolve`，调用 `resolve(env)`；返回值非空就直接使用（即使它不在 `kits` 列表里——显式规则优先）。
4. 否则按 `env.platform` 查预设 id，再在 `kits` 中找相同 id 的 kit；命中则使用。
5. 预设没命中：若有 `fallback`（`PlatformKit`），使用它。
6. 否则若 `kits` 只有一个元素，使用这个唯一的 kit（单 kit 应用不需要映射，哪怕它在 iOS 上只有 MaterialKit）。
7. 否则抛出清晰的 `StateError`：包含环境、期望 id、可用 id，并提示传 `resolve`、`fallback` 或补齐 kit。

单 kit 规则意味着：只传入一个 kit 时，平台预设不会导致“iOS 上找不到 Cupertino kit 而报错”；一套 kit 可以覆盖所有平台，适合纯 Material 或纯 Cupertino 应用。第三方自定义 id（如 `ohos`）不在 core 预设表中，要么在 `resolve` 中返回它，要么复用 `cupertino` / `material` 的 id（并承担该预设位置的全部语义责任）。

**常见配置（两种入口都用相同的选择参数）：**

```dart
// 默认混合模式，但把 macOS 改成 Material：
PlatformHost(
  kits: const [MaterialKit(), CupertinoKit()],
  resolve: (env) {
    if (env.platform == TargetPlatform.macOS) return const MaterialKit();
    return null; // 其他平台交回 core 预设
  },
  child: child!,
);

// 强制某个 kit 接管所有平台：
PlatformHost(
  kits: const [MaterialKit(), CupertinoKit()],
  fallback: const CupertinoKit(),
  child: child!,
);

// 测试/预览时切换环境：
PlatformHost(
  environment: const PlatformEnvironment(
    platform: TargetPlatform.iOS,
    isWeb: false,
  ),
  kits: const [MaterialKit(), CupertinoKit()],
  child: child!,
);

// PlatformApp 同样可以传这些参数，并会因此切换真正的 App 壳（测试中可断言 CupertinoApp / MaterialApp）：
PlatformApp(
  kits: const [MaterialKit(), CupertinoKit()],
  environment: const PlatformEnvironment(
    platform: TargetPlatform.android,
    isWeb: false,
  ),
  home: const HomePage(),
);
```

### 5.5 主题、本地化、路由与 Provider 的归属

| 事项 | `PlatformApp` 模式 | `PlatformHost` 模式 |
|---|---|---|
| App 壳 | 当前 kit 的 `PlatformAppShell` 创建：MaterialKit → `MaterialApp`，CupertinoKit → `CupertinoApp`，第三方 kit → 它自己的壳 | 应用自己的 `MaterialApp` / `CupertinoApp` |
| 当前 kit 注入 | `PlatformApp` 用 `PlatformKitScope` 包住壳 | `PlatformHost` 包在宿主 `builder` 的 Navigator 外层 |
| 主题、亮暗 | 由 kit 的原生壳和原生主题选项处理；不引入统一的 `PlatformThemeData`；具体原生选项形状待确认（§10.1） | 应用自己的官方主题；MaterialKit 读取 `ThemeData`，CupertinoKit 读取 `CupertinoThemeData`（`CupertinoApp` 自动提供；`MaterialApp` 下由 `Theme.of` 派生，可通过 `ThemeData.cupertinoOverrideTheme` 覆盖） |
| 本地化 | `PlatformApp` 的共享 delegates / locales 交给壳，壳再合并自己的默认 delegate（Material / Cupertino 各自的 MaterialLocalizations / CupertinoLocalizations） | 宿主 App 负责 |
| 路由与页面转场 | 共享的 `home` / `routes` / `routerConfig` 交给壳，壳用原生 App 的 Navigator / Router 与转场；路由库仍由应用选择 | 宿主 App 负责 |
| 第三方 Provider（如 `OhosTheme`） | 第三方 kit 在自己的 `PlatformAppShell` 内部接入，由它决定如何与 App 的主题/MediaQuery 协同 | 第三方 kit 实现 `PlatformHostWrapper`，由 `PlatformHost` 按能力顺序包在 Navigator 外层 |
| 混合 App 的 iOS App 壳 | iOS 解析到 CupertinoKit 时是 `CupertinoApp` | 仍是宿主 `MaterialApp`；控件和弹层由 CupertinoKit 提供 |

**为什么不在 core 里做统一主题：** `ThemeData`、`CupertinoThemeData`、`OhosThemeData` 的字段和概念并不一一对应。把它们强行映射成 `PlatformThemeData`（v0.1 的尝试）等于再造一个需要永久跟进官方演进的子系统。本版把主题留在原生层：

- Host 模式：主题完全归应用已有的官方 App；这是 v0.2 已经验证过的边界。
- App 模式：每个 kit 的壳就是原生 App，MaterialKit 壳可以接受原生 Material 主题，CupertinoKit 壳可以接受原生 Cupertino 主题，第三方 kit 壳接受自己的主题；具体参数放在各 kit 的壳上，core 只传与主题无关的共享字段。首版的精确 API 待定（§10.1 第 2 项），但“不在 core 里建统一主题系统”是本版的设计结论。

**路由的边界：** 本版不提供 `PlatformPage`、`PlatformRoute` 或路由库封装。`PlatformApp` 只把共享的路由参数转交给当前 kit 的原生 App；页面转场自然随 App 壳变化。需要 `go_router` 等库时，使用 `PlatformApp.router(routerConfig: ...)`，页面内容继续用语义组件。

### 5.6 旧 App 迁移：没有纯配置做法，只有分阶段接入

**先给结论：** 不能只改一行配置或只把根组件 `MaterialApp` 替换成 `PlatformApp`，就让一个既有 App 直接获得可用的跨平台原生体验。自适应组件是另一套 Widget、另一套参数面，不是官方控件的子类；App 壳从 `MaterialApp` 换成 `CupertinoApp` 后，页面依赖的 Material 祖先、MaterialLocalizations、主题等也不会自动存在。

可行的路线有四种，首版态度如下：

| 方案 | 旧代码是否改名 | 首版是否提供 | 说明 |
|---|---|---|---|
| A. `PlatformHost` 渐进接入（推荐） | 否，先加一层 builder | 是 | 保持原 App、原页面、原控件不变；只为新页面或准备迁移的页面使用 `PlatformXxx`。适合所有存量 App。 |
| B. 同名兼容入口（facade） | 换 import，不改 Widget 名 | 否，后续可选迁移包 | 只能覆盖直接 import 该 entry 的代码，无法影响 SDK 内部或第三方包 import 的官方控件；参数面也不一致（见下）。 |
| C. 源码改写工具（codemod） | 自动改写源码 | 否，后续可选工具 | 能处理 import 与部分构造调用；不能替你解决页面结构和 App 壳迁移。 |
| D. 纯配置全局替换 | 否 | 不存在 | 没有可靠的运行时/编译期机制把官方控件的所有调用替换成 `PlatformXxx` 并补齐不同参数面。 |

**A 路线具体步骤：**

1. **加依赖。** 全量接入加 `platform_kit`；只想先用一个 kit 就加对应适配包。此时不需要动 `MaterialApp`。
2. **挂 Host。** 在原有 `MaterialApp.builder`（或 `CupertinoApp.builder`）里包 `PlatformHost(kits: ..., child: child!)`。页面、路由、弹层一行不改，App 仍然按原样运行；`PlatformXxx` 从这一刻起就可以在任意新页面使用。
3. **逐页迁移。** 新功能直接用 `PlatformButton`、`PlatformTextField` 等；旧页面想升级时，替换该页面中的控件和弹层。此时 App 壳仍是 `MaterialApp`，所以旧 Material 页面不会因为迁了一半而崩；iOS 上得到的是 Cupertino 控件 + MaterialApp 壳。
4. **评估是否切到 `PlatformApp`。** 只有当准备在 iOS/macOS 上运行 `CupertinoApp` 壳的页面已经不再依赖 Material 专属祖先/本地化时，才进行根入口切换：把 `MaterialApp` 换成 `PlatformApp`，共享参数搬过去，删掉外层的 `builder: PlatformHost`（Scope 已由 `PlatformApp` 提供）。使用 Router 的应用换成 `PlatformApp.router`。
5. **双环境回归。** 在两个 `PlatformEnvironment`（iOS / Android）下跑页面与弹层测试或走查；确认没有只在 MaterialApp 下才成立的隐式依赖。

**首版需要特别注意的结构组件缺口：** v0.2 把 `PlatformScaffold`、`PlatformAppBar` 等结构组件列为暂缓，v0.3 的首批候选仍是 6 控件 + 2 弹层。`PlatformApp` 在 iOS 上会创建真正的 `CupertinoApp`，此时页面若仍使用 Material 的 `Scaffold`、`AppBar`、`InkWell` 等（它们通常需要 `MaterialLocalizations` / `Material` 祖先），可能直接报错或表现异常。因此在“先有结构能力”与“先切 `PlatformApp`”之间需要做选择：

- 如果首批暂不加入结构组件，那么 `PlatformApp` 首版适合页面结构简单、只使用基础 Widget + 语义组件的场景；普通存量 App 应长期停留在 Host 模式，等结构性能力成熟再切根。
- 若希望首版 `PlatformApp` 就能承载普通页面，需要在 §10.1 拍板把最小结构能力（至少 `PlatformScaffold`，可能含 `PlatformAppBar`）提前纳入首批；这会增加两个内置 kit 的实现与测试成本。

**为什么“同名兼容入口”不是核心方案：** 可以想象一个单独的迁移包，在入口里 `export 'package:flutter/material.dart' hide TextField, ElevatedButton, ...;` 再导出同名的自适应封装，让旧文件只换 import。但（1）它只对直接 import 该入口的文件生效，SDK 或第三方包内部的 import 管不到；（2）`PlatformTextField` 等与原生控件并非子类关系，参数、返回类型、键、控制器语义都需要逐个对齐；（3）一个文件里同时出现官方库和 facade 会重名冲突；（4）它仍然解决不了 `CupertinoApp` 下未迁移页面的 Material 依赖问题。因此它只适合作为后续可选的迁移辅助包，不作为首版组件策略，也不影响 core 的 API。codemod 同理，是后续工具而非架构前提。

---

## 6. 自定义与扩展

这一节回答三个实际诉求：只用 Cupertino 时不要被迫引入 Material；允许第三方用 `harmony_ui` 接入；允许业务替换某个组件或整个 kit。所有入口都在公开 API 上，不需要修改 core 源码。

### 6.1 扩展入口总览

| 想做的事 | 需要动什么 | 所在位置 |
|---|---|---|
| 只想使用一个 kit | 只依赖、只导入对应的适配包；`kits` 只放它 | 应用（§4.3） |
| 同时支持 Cupertino / Material | 依赖 `platform_kit`，导入一次；`kits` 同时列出 | 应用（§4.3、§5） |
| 改变平台归属（例如 macOS 用 Material） | `resolve` 回调或 `fallback` | 应用（§5.4） |
| 把第三方 UI 库接入为 kit（如 Harmony） | 实现 `PlatformKit` + 能力契约；想用 `PlatformApp` 还要实现 `PlatformAppShell`，想用 `PlatformHost` 可提供 `PlatformHostWrapper`；发布独立包 | 第三方 kit 包（§6.2） |
| 替换某个 kit 的某一个组件 | 基于原 kit 的 `capabilities` 替换对应能力对象，得到新的 `PlatformKit` | 应用或插件（§6.3） |
| 新增一个自己的组件语义 | 在 core 增加语义 Widget、Spec、能力契约；各 kit 实现；或者只在业务内用原生控件 | core + kit（§6.4） |
| 某个页面需要平台专属的原生控件 | 在该页面直接 import 并使用原生控件 | 应用，逃生口（§6.5） |
| 自定义 App 壳 | kit 提供自己的 `PlatformAppShell`；应用用 `PlatformApp` 挂上 | kit 包 |

### 6.2 第三方接入示例：`platform_kit_harmony`（非本仓库交付）

下面的包名和代码只用于说明接入方式：**本版不提供、不维护、也不测试第一方的 Harmony 实现**。这里引用 `harmony_ui` 0.6.5 的公开 API（`OhosTheme({Key? key, required OhosThemeData data, required Widget child})`、`OhosThemeData.light()`、`OhosThemeData.dark()`），用于证明第三方 kit 可以用公开契约把原生 Provider 和原生 App 壳接进来。

第三方仓库（示意）：

```text
platform_kit_harmony/
├─ pubspec.yaml        # dependencies: platform_kit_core、harmony_ui、flutter
└─ lib/
   ├─ platform_kit_harmony.dart   # export 'package:platform_kit_core/platform_kit_core.dart'; + HarmonyKit + resolveHarmony
   └─ src/
      ├─ harmony_kit.dart
      ├─ harmony_app_shell.dart
      ├─ harmony_host_theme.dart
      ├─ harmony_platform.dart
      └─ capabilities/          # 8 个能力实现
         ├─ harmony_button_builder.dart
         ├─ harmony_icon_button_builder.dart
         ├─ harmony_text_field_builder.dart
         ├─ harmony_switch_builder.dart
         ├─ harmony_slider_builder.dart
         ├─ harmony_activity_indicator_builder.dart
         ├─ harmony_dialog_presenter.dart
         └─ harmony_action_sheet_presenter.dart
```

它只依赖 `platform_kit_core` 和 `harmony_ui`，不依赖 `platform_kit` 或内置 kit 包。先定义 kit 的 id：core 只内置 `material` / `cupertino` 两个 id，`ohos` 由第三方包自己声明，因此必须通过 `resolve` 显式选中（或者复用 `cupertino` / `material` 的预设位置，见 §5.4）：

```dart
// 第三方包：lib/src/harmony_kit.dart（示意，未编译）
import 'package:platform_kit_core/kit.dart';
import 'package:flutter/widgets.dart';
import 'package:harmony_ui/harmony_ui.dart';

const harmonyKitId = PlatformKitId('ohos');

final class HarmonyKit extends PlatformKit {
  const HarmonyKit()
      : super(
          id: harmonyKitId,
          capabilities: const [
            HarmonyAppShell(),        // 支持 PlatformApp：需要第三方壳能力
            HarmonyHostTheme(),       // 支持 PlatformHost：需要主题 Provider 包装
            HarmonyButtonBuilder(),
            HarmonyIconButtonBuilder(),
            HarmonyTextFieldBuilder(),
            HarmonySwitchBuilder(),
            HarmonySliderBuilder(),
            HarmonyActivityIndicatorBuilder(),
            HarmonyDialogPresenter(),
            HarmonyActionSheetPresenter(),
          ],
        );
}
```

如果这个 kit 只打算在 `PlatformHost` 模式下使用，可以不提供 `HarmonyAppShell`；应用误用 `PlatformApp` 时会得到 `PlatformCapabilityMissing(HarmonyAppShell)`，提示需要实现壳或改用 Host。

**Host 模式的 Provider 包装。** `harmony_ui` 的控件依赖 `OhosTheme` 提供的设计 token，而它**不需要**包在最外层 App 上：`OhosTheme` 是一个可以放在任意子树中的 InheritedWidget。因此把它实现成 `PlatformHostWrapper` 能力，由 `PlatformHost` 包在 Navigator 外面，页面和后续 push 的弹层都能拿到：

```dart
// 第三方包：lib/src/harmony_host_theme.dart（示意）
final class HarmonyHostTheme implements PlatformHostWrapper {
  const HarmonyHostTheme();

  @override
  Widget wrapHost(BuildContext context, Widget child) {
    // 第一版跟随系统亮暗；实际适配包可按应用的 ThemeMode 选择主题。
    final brightness = MediaQuery.platformBrightnessOf(context);
    return OhosTheme(
      data: brightness == Brightness.dark
          ? OhosThemeData.dark()
          : OhosThemeData.light(),
      child: child,
    );
  }
}
```

**App 模式的壳能力。** 当应用用 `PlatformApp` 时，壳由当前 kit 构建。第三方 kit 实现 `PlatformAppShell`：根据 `PlatformAppSpec.routerConfig` 是否为空选择普通或 Router 模式的 App 壳，把共享字段映射进去，并在壳内部挂上 `OhosTheme` 等 Provider。具体用哪个 App 壳由第三方包根据 `harmony_ui` 的能力决定；本仓库不规定，也不假装它是 Material 或 Cupertino 应用：

```dart
// 第三方包：lib/src/harmony_app_shell.dart（签名示意，未实现）
final class HarmonyAppShell implements PlatformAppShell {
  const HarmonyAppShell();

  @override
  Widget buildApp(BuildContext context, PlatformAppSpec spec) {
    // 由第三方包实现：
    // 1. 根据 spec.routerConfig 是否为空，构建普通或 Router 模式的 App 壳；
    // 2. 把 spec 的共享字段（home、routes、title、本地化等）映射到该壳；
    // 3. 在壳内部挂 OhosTheme（按亮暗或自身选项选择 OhosThemeData）。
    throw UnimplementedError('示意；真实实现由第三方适配包提供');
  }
}
```

其他能力实现与内置 kit 完全同构。例如按钮：

```dart
// 第三方包：lib/src/capabilities/harmony_button_builder.dart（示意）
final class HarmonyButtonBuilder implements PlatformButtonBuilder {
  const HarmonyButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    // 把 spec 映射为 harmony_ui 的按钮；具体用哪个控件、如何映射变体，
    // 由第三方适配包按 harmony_ui 当前版本决定。
    return OhosButton(
      onPressed: spec.onPressed,
      // ...
      child: Text(spec.label),
    );
  }
}
```

第三方包再导出一个平台解析函数（名称仅示意）。它如何识别 HarmonyOS 由第三方包决定——可以基于 Flutter 的 Harmony 分支、设备信息或宿主显式标记；core 只约定 `resolve` 的签名，`PlatformEnvironment` 只含 `platform` 与 `isWeb`：

```dart
// 第三方包：lib/platform_kit_harmony.dart（示意）
export 'package:platform_kit_core/platform_kit_core.dart';
export 'src/harmony_kit.dart';
export 'src/harmony_platform.dart'; // resolveHarmony

// lib/src/harmony_platform.dart：
// PlatformKit? resolveHarmony(PlatformEnvironment env) {
//   if (isHarmonyEnvironment(env)) return const HarmonyKit();
//   return null;
// }
```

应用侧接入只需要在 `kits` 中加上它，并把 `resolve` 指向第三方提供的函数：

```dart
import 'package:platform_kit/platform_kit.dart';
import 'package:platform_kit_harmony/platform_kit_harmony.dart';

// 使用 PlatformApp（新 App / 已完全迁移）：
PlatformApp(
  kits: const [CupertinoKit(), MaterialKit(), HarmonyKit()],
  resolve: resolveHarmony, // Harmony → HarmonyKit；其他环境返回 null，继续走 core 预设
  home: const HomePage(),
);

// 或者在已有宿主里使用 PlatformHost，少提供壳能力也可以：
PlatformHost(
  kits: const [CupertinoKit(), MaterialKit(), HarmonyKit()],
  resolve: resolveHarmony,
  child: child!,
);
```

这条路径验证了以下扩展能力不依赖 core 修改：

- 第三方 kit 用自己定义的 `PlatformKitId('ohos')`；
- 第三方包在自身包内依赖 `harmony_ui`，core 与内置 kit 不引入它；
- 第三方包把 `OhosTheme` 作为 `PlatformHostWrapper` 接入 Host 模式，或作为自己 `PlatformAppShell` 的一部分接入 App 模式；
- 第三方包对外重导出 core 的应用侧入口，用户仍然只需 import kit 包；
- 第三方想“占据” iOS/macOS 的默认位置，可以在 `resolve` 中显式返回自己的 kit，或者让自己的 kit 使用 `id: PlatformKitId.cupertino` 并替代列表中的 CupertinoKit。

### 6.3 替换内置 kit 的单个组件

假设公司已有统一的 Cupertino 风格按钮，只想替换按钮，开关、输入框等继续使用内置实现。做法是组装一个新的 `PlatformKit`，沿用 `cupertino` id，让 core 的预设归属保持不变：

```dart
import 'package:platform_kit_core/kit.dart';
import 'package:platform_kit/platform_kit.dart';

PlatformKit buildCompanyCupertinoKit() {
  final base = const CupertinoKit();
  return PlatformKit(
    id: base.id, // PlatformKitId.cupertino：继续被 iOS / macOS 的预设命中
    capabilities: [
      // 去掉内置按钮能力，换成公司的实现；其余能力原样保留。
      ...base.capabilities.where((c) => c is! PlatformButtonBuilder),
      const CompanyCupertinoButtonBuilder(),
    ],
  );
}

// 在入口中使用（PlatformApp 或 PlatformHost 都一样）：
PlatformApp(
  kits: [buildCompanyCupertinoKit(), const MaterialKit()],
  home: const HomePage(),
);
```

这里有三点约定：

- **不要同时保留原 kit 和同 id 的新 kit。** `kits` 中每个 `PlatformKitId` 只出现一次，否则“优先用哪个”会依赖列表顺序。入口在构建时检查 id 不重复，重复会抛 `ArgumentError`（见 §5.4）。上面的写法是替换列表，不是把新 kit 追加到包含 `CupertinoKit()` 的列表里。
- **`CompanyCupertinoButtonBuilder` 仍然实现 `PlatformButtonBuilder`。** 它的签名来自 core，内部可以使用任意业务组件或原生控件；替换只发生在装配层，语义组件和页面不需要关心。
- **保留其他能力，包括 `CupertinoAppShell`。** 因为只是过滤掉 `PlatformButtonBuilder`，`PlatformApp` 仍能在这套 kit 上创建 `CupertinoApp`；若整个 kit 是自定义拼装的，就需要自己补上壳能力才能用 `PlatformApp`。

如果只是给个别页面换按钮，不需要替换 kit，直接在那个页面使用 `FilledButton` / `CupertinoButton` / 公司 Widget 即可（见 §6.5 的逃生口）。

### 6.4 新增自己的语义组件：走完整契约

如果业务里反复出现某个模式，并且确定要跨 kit 表达，才值得新增 core 语义。步骤固定，以“头像”为例：

1. 在 core 定义 `PlatformAvatar` 和 `PlatformAvatarSpec`（例如 `image`、`initials`、`size`），以及能力契约 `PlatformAvatarBuilder`。
2. `PlatformAvatar` 的 `build` 里只做：取当前 kit → `capability<PlatformAvatarBuilder>()` → 缺失就抛 `PlatformCapabilityMissing` → `builder.buildAvatar(context, spec)`。
3. 在 `platform_kit_material`、`platform_kit_cupertino` 中各自实现这个能力，并加入各自 kit 的 capabilities 列表。
4. 在共享契约测试中加用例；现有的第三方 kit 如果没有实现它，调用时会得到明确错误，其余组件不受影响。
5. 发版前评估：这是不是应该留在业务里？如果只有一个 kit 能实现、或者两个 kit 的行为差异无法用同一组语义说清楚，就不要放进 core。

第三方 kit 可以按需实现这批新契约；没实现之前，调用该语义组件会在第三方 kit 下得到 `PlatformCapabilityMissing`，不会静默换成 Material 或 Cupertino 的控件。

### 6.5 逃生口：单个页面直接使用原生控件

语义层不是笼统的框架边界。下面两种代码可以出现在同一个应用里：

```dart
// 页面大部分区域：
PlatformButton(label: '保存', onPressed: save);

// 某个需求必须使用 Material 的三段式按钮或 Cupertino 的原生搜索栏时：
SegmentedButton<String>(/* ... */);
CupertinoSearchTextField(/* ... */);
```

如果某个页面确实需要按平台选择原生控件，在**该页面**写平台判断是允许的，也必须显式：

```dart
if (Theme.of(context).platform == TargetPlatform.iOS) {
  return CupertinoSearchTextField(/* ... */);
}
return SearchBar(/* ... */);
```

注意：在 `PlatformApp` 的 `CupertinoApp` 分支下，`Theme.of(context)` 来自 Material，不能当作 Cupertino 页面里的通用做法；页面壳选择应使用 `PlatformApp`/`PlatformEnvironment` 或该 kit 自己的方法。把这类平台专属代码收敛在少数页面里，不去污染公共业务层，是本版承认的现实：**语义层覆盖高频共性控件，不追求把 Flutter 的全部原生能力统一成一套 API。**

---

## 7. 首版语义 API 与能力契约

本节给出 v0.3 建议的首批清单：**6 个语义 Widget + 2 个弹层函数 + `PlatformApp` / `PlatformHost` 两个入口 + `PlatformHostWrapper`、`PlatformAppShell` 两个能力**。所有签名都是设计草案，不是已编译代码。字段若与 §3 的例子重复，以概念一致为准；实现前需要完整编译与契约测试。

### 7.1 共用类型

```dart
enum PlatformButtonVariant { primary, secondary, plain, destructive }

/// 相对尺寸意图；各 kit 映射到自己的原生尺寸，不是跨端像素承诺。
enum PlatformControlSize { small, medium, large }

enum PlatformActionRole {
  normal,       // 普通操作
  primary,      // 推荐/主要操作，kit 可以适当强调
  destructive,  // 危险、不可逆操作
  cancel,       // 取消或关闭，不承载业务结果
}

@immutable
final class PlatformAction<T> {
  const PlatformAction({
    required this.label,
    this.value,
    this.role = PlatformActionRole.normal,
    this.enabled = true,
  });

  final String label;
  final T? value; // 选中该操作时的返回值；取消类操作通常为 null
  final PlatformActionRole role;
  final bool enabled;
}
```

### 7.2 六个控件

#### PlatformButton

签名和完整流程见 §3.3。字段回顾：`label`、`onPressed`、`variant = primary`、`size = medium`、`loading = false`、`leading`、`trailing`、`expand = false`。能力契约是 `PlatformButtonBuilder`，Spec 是 `PlatformButtonSpec`。

#### PlatformIconButton

```dart
class PlatformIconButton extends StatelessWidget {
  const PlatformIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.variant = PlatformButtonVariant.plain,
    this.size = PlatformControlSize.medium,
    this.loading = false,
  });

  final Widget icon;
  final String label; // 必填：无障碍标签，同时用作工具提示/长按提示文案
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
}
```

能力契约：`PlatformIconButtonBuilder.buildIconButton(BuildContext, PlatformIconButtonSpec)`。

- Material：`IconButton`（或其变体）的图标、工具提示和无障碍语义。
- Cupertino：带图标的 `CupertinoButton` 样式，尺寸与触控区按 Cupertino 规范。
- `icon` 是 `Widget` 而不是 `IconData`：调用方自己决定用 `Icons.add`、`CupertinoIcons.add` 还是自定义 SVG/图片，core 不需要认识图标库。

#### PlatformTextField

```dart
class PlatformTextField extends StatefulWidget {
  const PlatformTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? errorText;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
}
```

能力契约：`PlatformTextFieldBuilder.buildTextField(BuildContext, PlatformTextFieldSpec)`。

- Widget 为 `StatefulWidget`：`controller` 为空时由状态内部创建一个并在销毁时释放；传入时由调用方持有。
- Material 映射到 `TextField` 的 `InputDecoration`；Cupertino 映射到 `CupertinoTextField`，`label`/`errorText` 需要由 kit 自己排版并补齐语义。
- 这里没有 `prefix`、`suffix`、`maxLength`、`clearButtonMode` 等参数；需要它们时直接使用原生输入框。

#### PlatformSwitch

```dart
class PlatformSwitch extends StatelessWidget {
  const PlatformSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged; // null 表示禁用
  final String? semanticLabel;
}
```

能力契约：`PlatformSwitchBuilder.buildSwitch(BuildContext, PlatformSwitchSpec)`。Material 用 `Switch`，Cupertino 用 `CupertinoSwitch`。

#### PlatformSlider

```dart
class PlatformSlider extends StatelessWidget {
  const PlatformSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
  });

  final double value;
  final ValueChanged<double>? onChanged; // null 表示禁用
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final String? semanticLabel;
}
```

能力契约：`PlatformSliderBuilder.buildSlider(BuildContext, PlatformSliderSpec)`。Material 用 `Slider`，Cupertino 用 `CupertinoSlider`。`min < max`、`value` 在区间内、`divisions > 0` 等约束与 Flutter 原生控件一致。

#### PlatformActivityIndicator

```dart
class PlatformActivityIndicator extends StatelessWidget {
  const PlatformActivityIndicator({
    super.key,
    this.size = PlatformControlSize.medium,
    this.semanticLabel,
  });

  final PlatformControlSize size;
  final String? semanticLabel;
}
```

能力契约：`PlatformActivityIndicatorBuilder.buildActivityIndicator(BuildContext, PlatformActivityIndicatorSpec)`。Material 用 `CircularProgressIndicator`，Cupertino 用 `CupertinoActivityIndicator`。

### 7.3 两个弹层函数

```dart
Future<T?> showPlatformDialog<T>({
  required BuildContext context,
  required String title,
  String? message,
  required List<PlatformAction<T>> actions,
  bool barrierDismissible = true,
});

Future<T?> showPlatformActionSheet<T>({
  required BuildContext context,
  String? title,
  String? message,
  required List<PlatformAction<T>> actions,
  bool barrierDismissible = true,
});
```

能力契约：

```dart
abstract interface class PlatformDialogPresenter {
  Future<T?> presentDialog<T>(BuildContext context, PlatformDialogSpec<T> spec);
}

abstract interface class PlatformActionSheetPresenter {
  Future<T?> presentActionSheet<T>(
    BuildContext context,
    PlatformActionSheetSpec<T> spec,
  );
}
```

`PlatformDialogSpec<T>` 字段：`title`、`message`、`actions`、`barrierDismissible`；`PlatformActionSheetSpec<T>` 字段：`title`、`message`、`actions`、`barrierDismissible`。

行为约定（两个 kit 必须一致）：

- `actions` 至少有一项；建议在调试模式下断言。
- 点击可用的操作后关闭弹层，并以该操作的 `value` 完成 Future；禁用的操作不关闭也不返回值。
- `barrierDismissible: true` 时，点击遮罩或系统返回返回 `null`；为 `false` 时遮罩点击和系统返回都不关闭。
- `role` 的视觉语义：`primary` 是推荐/主要操作，`destructive` 使用危险色或危险样式，`cancel` 是取消/关闭项，`normal` 为普通操作。**具体按钮顺序、是否堆叠、是否加分隔线、Cupertino 的取消按钮是否单独固定，由 kit 按原生规范处理。**
- 原生实现：Material 对话框使用 `showDialog` + `AlertDialog`；Cupertino 使用 `showCupertinoDialog` + `CupertinoAlertDialog`；操作表分别用 `showModalBottomSheet` 组合列表和 `showCupertinoModalPopup` + `CupertinoActionSheet`。
- 不提供任意自定义的 `content` 槽位；需要自定义弹层内容时直接使用原生 dialog API。

### 7.4 两个入口与两个壳能力

**`PlatformHost` 草案签名：**

```dart
class PlatformHost extends StatelessWidget {
  const PlatformHost({
    super.key,
    required this.kits,
    required this.child,
    this.resolve,
    this.fallback,
    this.environment,
  });

  final List<PlatformKit> kits;
  final Widget child;
  final PlatformKit? Function(PlatformEnvironment env)? resolve;
  final PlatformKit? fallback;
  final PlatformEnvironment? environment;
}
```

**`PlatformApp` 构造签名草案**（字段含义见 §5.2；省略字段声明、断言与 `build` 实现）：

```dart
class PlatformApp extends StatelessWidget {
  const PlatformApp({
    super.key,
    required this.kits,
    this.resolve,
    this.fallback,
    this.environment,
    this.title,
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.navigatorKey,
    this.navigatorObservers = const <NavigatorObserver>[],
    this.builder,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.debugShowCheckedModeBanner = true,
    this.restorationScopeId,
  }) : routerConfig = null;

  const PlatformApp.router({
    super.key,
    required this.kits,
    this.resolve,
    this.fallback,
    this.environment,
    this.title,
    required this.routerConfig,
    this.builder,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.debugShowCheckedModeBanner = true,
    this.restorationScopeId,
  })  : home = null,
        routes = const <String, WidgetBuilder>{},
        initialRoute = null,
        onGenerateRoute = null,
        onGenerateInitialRoutes = null,
        onUnknownRoute = null,
        navigatorKey = null,
        navigatorObservers = const <NavigatorObserver>[];

  final List<PlatformKit> kits;
  final PlatformKit? Function(PlatformEnvironment env)? resolve;
  final PlatformKit? fallback;
  final PlatformEnvironment? environment;
  final String? title;
  final Widget? home;
  final Map<String, WidgetBuilder> routes;
  final String? initialRoute;
  final RouteFactory? onGenerateRoute;
  final InitialRouteListFactory? onGenerateInitialRoutes;
  final RouteFactory? onUnknownRoute;
  final GlobalKey<NavigatorState>? navigatorKey;
  final List<NavigatorObserver> navigatorObservers;
  final TransitionBuilder? builder;
  final Locale? locale;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final Iterable<Locale> supportedLocales;
  final LocaleListResolutionCallback? localeListResolutionCallback;
  final LocaleResolutionCallback? localeResolutionCallback;
  final bool debugShowCheckedModeBanner;
  final String? restorationScopeId;
  final RouterConfig<Object>? routerConfig;
}
```

**`PlatformAppSpec`（交给 `PlatformAppShell` 的数据）：** 包含上一段中去掉选择参数（`kits` / `resolve` / `fallback` / `environment`）后的全部共享 App 字段，即 `title`、`home`、`routes`、`initialRoute`、`onGenerateRoute`、`onGenerateInitialRoutes`、`onUnknownRoute`、`navigatorKey`、`navigatorObservers`、`builder`、`locale`、`localizationsDelegates`、`supportedLocales`、`localeListResolutionCallback`、`localeResolutionCallback`、`debugShowCheckedModeBanner`、`restorationScopeId`、`routerConfig`。`routerConfig != null` 表示路由器模式，此时普通路由字段为空。Spec 里不含任何原生主题类型；是否给内置壳扩展原生主题选项由适配包定义。

```dart
abstract interface class PlatformAppShell {
  Widget buildApp(BuildContext context, PlatformAppSpec spec);
}
```

- `MaterialKit` 提供 `MaterialAppShell implements PlatformAppShell`：根据 `spec.routerConfig` 是否为空，返回配置好的 `MaterialApp` 或 `MaterialApp.router`。它拥有 Material 的原生主题默认值与后续的原生主题选项。
- `CupertinoKit` 提供 `CupertinoAppShell implements PlatformAppShell`：返回配置好的 `CupertinoApp` 或 `CupertinoApp.router`，拥有 Cupertino 的原生主题默认值。
- 第三方 kit 的壳由第三方实现；它构建的是自己的原生 App 壳，而不是必须返回 MaterialApp/CupertinoApp。
- `PlatformApp` 不要求 `PlatformHostWrapper`；App 模式下的 Provider 由壳处理。Host 模式只寻找 `PlatformHostWrapper`，不要求 `PlatformAppShell`。

**`PlatformHostWrapper`：**

```dart
abstract interface class PlatformHostWrapper {
  Widget wrapHost(BuildContext context, Widget child);
}
```

kit 把它放进自己的 `capabilities`；`PlatformHost` 在选择 kit 后，按列表顺序逐个包住子树。它只用于**宿主级别的底层 Provider**（例如 `OhosTheme`），不用于承载业务 UI，也不是统一主题系统。内置 MaterialKit / CupertinoKit 不提供任何 wrapper，直接读取宿主 App 已安装的主题。

### 7.5 能力缺失错误

```dart
final class PlatformCapabilityMissing extends Error {
  PlatformCapabilityMissing(this.kitId, this.capabilityType);

  final PlatformKitId kitId;
  final Type capabilityType;

  @override
  String toString() =>
      'PlatformCapabilityMissing: kit "${kitId.value}" 没有提供能力 $capabilityType。'
      '请换用完整的 kit，或在自定义 kit 中实现该能力。';
}
```

当 `PlatformApp` 选中的 kit 没有 `PlatformAppShell` 时，也使用这个错误，提示“实现 `PlatformAppShell` 或改用 `PlatformHost`”。错误信息应由入口或错误类按 `capabilityType` 补充可操作的提示。

### 7.6 首批能力契约一览

| 语义入口 | Spec | 能力契约 |
|---|---|---|
| `PlatformButton` | `PlatformButtonSpec` | `PlatformButtonBuilder.buildButton` |
| `PlatformIconButton` | `PlatformIconButtonSpec` | `PlatformIconButtonBuilder.buildIconButton` |
| `PlatformTextField` | `PlatformTextFieldSpec` | `PlatformTextFieldBuilder.buildTextField` |
| `PlatformSwitch` | `PlatformSwitchSpec` | `PlatformSwitchBuilder.buildSwitch` |
| `PlatformSlider` | `PlatformSliderSpec` | `PlatformSliderBuilder.buildSlider` |
| `PlatformActivityIndicator` | `PlatformActivityIndicatorSpec` | `PlatformActivityIndicatorBuilder.buildActivityIndicator` |
| `showPlatformDialog<T>` | `PlatformDialogSpec<T>` | `PlatformDialogPresenter.presentDialog<T>` |
| `showPlatformActionSheet<T>` | `PlatformActionSheetSpec<T>` | `PlatformActionSheetPresenter.presentActionSheet<T>` |
| `PlatformApp` | `PlatformAppSpec` | `PlatformAppShell.buildApp` |
| —（Host 包装） | — | `PlatformHostWrapper.wrapHost` |

每个控件 Spec 的字段与对应 Widget 的公开构造参数一致（弹层见 §7.3）。Spec 不重新定义颜色、圆角、阴影、动画曲线等原生视觉属性；App Spec 也不包含原生主题类型。

### 7.7 明确暂缓的组件与能力

以下能力有明确价值，但不进入 v0.3 首批的默认清单，避免在语义层机制和双入口还没被验证前铺开（结构组件是否提前纳入首版，见 §10.1 第 1 项）：

- **结构类**：`PlatformScaffold`、`PlatformAppBar`、`PlatformNavigationBar`、`PlatformTabBar`、`PlatformListSection`、`PlatformListTile`。它们和 Navigator、SafeArea、滚动、分组、拆分视图等强耦合，各平台差异大；它们失败的风险最高，也最容易把 core 变成原生参数的镜像。
- **表单状态类**：`PlatformForm`、`PlatformFormField`、验证与提交。
- **其他输入**：多行文本域、日期/时间选择器、下拉选择、搜索框、复选框、单选框。
- **反馈与菜单**：Snackbar/Toast、非操作表式 BottomSheet、PopupMenu、Tooltip、进度条（确定进度）。
- **系统能力**：网络、存储、权限、文件选择等；这些不是 UI 语义，应由各自领域的库负责。

这不是永久排除；稳定之后再按“进入核心语义 API 的门槛”逐个评估。

---

## 8. 仓库结构、工程化与验证

### 8.1 仓库与文档目录

当前状态：**代码与工程化文件已落地**。下面保留设计阶段确定的结构与目录职责，实际文件以仓库为准：

```text
platform_kit/
├─ README.md                                  # 仓库总览、四包关系与文档入口
├─ docs/                                      # Docsify 文档站（当前已落地）
│  ├─ index.html                              # Docsify 入口与主题配置
│  ├─ .nojekyll                               # 避免 GitHub Pages 忽略下划线文件
│  ├─ _sidebar.md                             # 侧栏导航
│  ├─ _navbar.md                              # 顶部导航
│  ├─ README.md                               # 文档站首页
│  ├─ design.md                               # v0.3 设计基线（本文）
│  └─ guide/
│     ├─ quickstart.md                        # 快速开始
│     ├─ packages.md                          # 安装与包组合
│     ├─ app-and-host.md                      # PlatformApp 与 PlatformHost
│     ├─ theme-i18n-routing.md                # 主题、本地化与路由
│     ├─ components.md                        # 首批组件与 API 速查
│     ├─ migration.md                         # 旧 App 迁移
│     ├─ extending.md                         # 自定义与扩展
│     ├─ faq.md                               # 常见问题
│     └─ roadmap.md                           # 当前状态与路线图
├─ pubspec.yaml                               # Dart pub workspace 根
├─ analysis_options.yaml                      # 分析规则
├─ packages/                                  # 四个发布包
│  ├─ platform_kit_core/                      # 发布包 1
│  │  ├─ pubspec.yaml                         # name: platform_kit_core
│  │  └─ lib/
│  │     ├─ platform_kit_core.dart            # 应用入口：语义组件 + 类型 + resolver/app 契约
│  │     ├─ kit.dart                          # kit 作者入口：PlatformKit/能力/Builder/App shell
│  │     └─ src/
│  │        ├─ app/                           # PlatformApp、PlatformAppSpec、PlatformHost、壳与 wrapper 契约
│  │        ├─ kit/                           # PlatformKit、PlatformKitId、能力基类、Preset
│  │        ├─ platform/                      # PlatformEnvironment、TargetPlatform 归属
│  │        ├─ resolution/                    # resolver、入口共用构建逻辑
│  │        ├─ components/                    # 6 个语义控件及各自 Spec / Builder / show 辅助
│  │        ├─ overlays/                      # 对话框、操作表及 Presenter 契约
│  │        └─ foundation/                    # PlatformCapabilityMissing 等共用类型
│  ├─ platform_kit_material/                  # 发布包 2
│  │  ├─ pubspec.yaml                         # 依赖 core
│  │  └─ lib/
│  │     ├─ platform_kit_material.dart        # 重导出 core 应用入口 + MaterialKit
│  │     └─ src/
│  │        ├─ material_kit.dart
│  │        ├─ material_app_shell.dart        # MaterialApp / MaterialApp.router
│  │        └─ capabilities/                  # 6 个控件 Builder + 2 个弹层 Presenter
│  ├─ platform_kit_cupertino/                 # 发布包 3
│  │  ├─ pubspec.yaml                         # 依赖 core
│  │  └─ lib/
│  │     ├─ platform_kit_cupertino.dart       # 重导出 core 应用入口 + CupertinoKit
│  │     └─ src/
│  │        ├─ cupertino_kit.dart
│  │        ├─ cupertino_app_shell.dart       # CupertinoApp / CupertinoApp.router
│  │        └─ capabilities/                  # 6 个控件 Builder + 2 个弹层 Presenter
│  └─ platform_kit/                           # 发布包 4（聚合）
│     ├─ pubspec.yaml                         # 依赖 core + material + cupertino
│     └─ lib/platform_kit.dart                # 应用最省心的单一入口；不写实现
├─ examples/
│  └─ gallery/                                # 组件 Gallery（可运行示例）
│     ├─ pubspec.yaml                         # 依赖 platform_kit
│     └─ lib/main.dart                        # 同时展示 PlatformApp 与 PlatformHost 两种接入
└─ tool/
   └─ contract_suite/                         # 开发专用、不发布
      ├─ pubspec.yaml                         # 依赖 core + material + cupertino + 聚合包
      └─ test/                                # 共享契约测试：两个 kit 必须跑同一套断言
```

说明：

- 发布包只有 `packages/` 下的四个；`examples/gallery`、`tool/contract_suite` 均 `publish_to: none`。workspace 内的 path 解析由根 pubspec 的 `workspace` 管理；包自身的 pubspec 写版本约束，发布前按 §8.3 检查。
- 根 `README.md` 和 `docs/` 是当前已交付的文档层；`docs/index.html` 以 Docsify 加载本目录的 Markdown，无需后端构建。预览方式见根 README。
- 工作区根名用 `platform_kit_workspace`，避免与发布包 `platform_kit` 重名；根不发布，名字只用于本地识别。
- core 的 `kit.dart` 是给 kit 作者的第二入口：应用只从 `platform_kit` 或 kit 包的入口导入；kit 作者才需要深入 core 的 `kit.dart`。普通用户不需要直接依赖 core。

### 8.2 入口文件约定

| 包 | 公开入口 | 面向谁 | 导出内容 |
|---|---|---|---|
| `platform_kit_core` | `platform_kit_core.dart` | 高级用法、语义组件直用 | 全部语义组件、Spec、`PlatformApp`、`PlatformHost`、环境/解析类型、错误 |
| `platform_kit_core` | `kit.dart` | kit 作者 | `PlatformKit`、能力契约、Builder/Presenter/AppShell/Wrapper 接口、`PlatformKitId`、kit 需要的类型 |
| `platform_kit_material` | `platform_kit_material.dart` | 只需要 Material 的应用 / kit 扩展者 | `export 'package:platform_kit_core/platform_kit_core.dart'`、`MaterialKit`、`MaterialAppShell`，以及 6 个具体 Builder 与 2 个具体 Presenter |
| `platform_kit_cupertino` | `platform_kit_cupertino.dart` | 只需要 Cupertino 的应用 / kit 扩展者 | 同构：core 应用入口、`CupertinoKit`、`CupertinoAppShell`，以及 6 个具体 Builder 与 2 个具体 Presenter |
| `platform_kit` | `platform_kit.dart` | 默认应用入口 | `export 'package:platform_kit_core/platform_kit_core.dart'`；从每个 kit 入口用 `show` 精确重导出 `Kit`、`AppShell`、6 个具体 Builder 与 2 个具体 Presenter；不包含任何新实现 |

具体导出范围以“应用只需 `/platform_kit/platform_kit.dart`”为准，并用 API 导出测试固定下来。每个 kit 包公开的 8 个具体能力实现是稳定 API（均为 `final`，可直接实例化或包装）；`src/` 下的其余辅助类型不是公开 API。`kit.dart` 不导出 `PlatformApp`/`PlatformHost`（kit 实现不需要创建它们），避免 kit 作者误把应用入口当 kit API。

导出边界由 `tool/check_export_surface.dart` 用临时正/负向样例和 `dart analyze` 检查：Cupertino 单入口不能看到 `MaterialKit`，Material 单入口不能看到 `CupertinoKit`，只导入 `kit.dart` 的第三方 kit 能实现契约且看不到 `PlatformApp`/`PlatformHost`。

### 8.3 包发布形态的 pubspec 草案

**落地状态：** 本节原为设计阶段草案。实际实现按已验证的约束落地：工作区根 `sdk: ^3.9.0`；四个发布包统一为版本 `0.1.0`、`sdk: ^3.9.0`、`flutter: ">=3.35.0"`，并补齐 `repository`、`issue_tracker` 元数据与 `resolution: workspace`；示例与 `tool/contract_suite` 使用 `publish_to: none` 和 `resolution: workspace`。各包最终字段以本仓库的 `pubspec.yaml` 为准，下面的草案保留用于说明版本与依赖约束。

**工作区根：**

```yaml
name: platform_kit_workspace
publish_to: none

environment:
  sdk: ">=3.9.0 <4.0.0"   # 占位，按各包实际要求统一

workspace:
  - packages/platform_kit_core
  - packages/platform_kit_material
  - packages/platform_kit_cupertino
  - packages/platform_kit
  - examples/gallery
  - tool/contract_suite
```

**core：**

```yaml
name: platform_kit_core
version: 0.1.0
description: Platform-aware UI contracts and entry points for the platform_kit suite.
environment:
  sdk: ">=3.9.0 <4.0.0"     # 占位
  flutter: ">=3.35.0"       # 占位
dependencies:
  flutter:
    sdk: flutter
```

**material / cupertino 两个适配包（以 cupertino 为例，material 同构）：**

```yaml
name: platform_kit_cupertino
version: 0.1.0
description: Cupertino implementation kit for platform_kit.
environment:
  sdk: ">=3.9.0 <4.0.0"
  flutter: ">=3.35.0"
dependencies:
  flutter:
    sdk: flutter
  platform_kit_core: ^0.1.0
```

```yaml
name: platform_kit_material
version: 0.1.0
description: Material implementation kit for platform_kit.
environment:
  sdk: ">=3.9.0 <4.0.0"
  flutter: ">=3.35.0"
dependencies:
  flutter:
    sdk: flutter
  platform_kit_core: ^0.1.0
```

**聚合包：**

```yaml
name: platform_kit
version: 0.1.0
description: One-dependency entry for using both Material and Cupertino platform_kit kits.
environment:
  sdk: ">=3.9.0 <4.0.0"
  flutter: ">=3.35.0"
dependencies:
  flutter:
    sdk: flutter
  platform_kit_core: ^0.1.0
  platform_kit_material: ^0.1.0
  platform_kit_cupertino: ^0.1.0
```

**约束说明：**

- 上述草案中的版本占位已替换为仓库当前验证约束：Dart `^3.9.0`、Flutter `>=3.35.0`；实现与本地校验使用 Flutter 3.50.4 / Dart 3.14.4，CI 使用 stable 通道。不要因为 `harmony_ui` 的约束而抬高整个套件，因为它不是本仓库的依赖。
- 四个包都锁步使用同一个版本号（例如 `0.1.0` 一起发），适配包与聚合包对 core / 适配包的依赖使用 caret 约束。`0.x.y` 阶段到 `1.0` 前，跨包的 breaking change 通过同一个版本号体现。
- 已发布包的 `pubspec.yaml` 不写 workspace 内的 path 依赖，只写 `^0.1.0` 版本约束；本地 path 解析由 workspace 完成，CI 已通过 `dart pub publish --dry-run` 检查发布载荷。
- 首批依赖保持最小：`platform_kit_core` 只依赖 Flutter SDK；Material/Cupertino 包只额外依赖 core；只有第三方适配包才依赖它对应的 UI 库；聚合包只聚合三个包。不让 `examples`、`tool` 进入发布包。

### 8.4 验证与 CI 门禁

测试与检查分成下面的层次，全部在 CI 中执行：

**落地状态：** 实际门禁配置在 `.github/workflows/ci.yml`，使用 Linux runner 与 stable Flutter，依次执行依赖解析、`tool/verify.dart`（格式检查、六个成员目录的静态分析、文档链接与导出边界检查、core 单元测试、contract_suite 契约/集成测试、Gallery 交互测试与 Web release 构建）和四个发布包的 `dart pub publish --dry-run`。下表中依赖真实 Android / iOS 设备的构建与完整设备矩阵属于后续发布前仍需补齐的验证项，不在当前已通过的本地与 CI 范围内。

| 类别 | 检查什么 | 运行位置 |
|---|---|---|
| 格式/静态 | `dart format` 不改文件、`flutter analyze` 通过 | 全部包、示例与 `tool/contract_suite` |
| 平台解析 | 各平台映射、`resolve` 优先级、`fallback`、单 kit、未知环境、重复 id 抛 `ArgumentError` | `platform_kit_core/test` |
| 能力契约 | 同一套契约测试函数对 MaterialKit、CupertinoKit 的 6 个 Builder 与 2 个 Presenter 都通过；记录收到的 Spec、返回结果与异常 | `tool/contract_suite/test` |
| App 壳 | 预设选 Material → `MaterialApp`，iOS/macOS → `CupertinoApp`；`home`、`routes`、`onGenerateRoute`、`navigatorKey`、`navigatorObservers`、`builder`、`title`、`locale`/本地化、`debugShowCheckedModeBanner`、`restorationScopeId` 在普通模式下映射；`.router` 模式映射 `routerConfig`、`title` 等 | `tool/contract_suite/test` |
| Host 包装 | App 模式不调用 `PlatformHostWrapper`；Host 模式下 kit 提供 wrapper 时按能力顺序包装；未提供时原样返回；`PlatformHost` 下的页面上下文能解析当前 kit | `tool/contract_suite/test` |
| 能力缺失 | 自定义 kit 缺能力时抛 `PlatformCapabilityMissing`；kit 缺 `PlatformAppShell` 时 `PlatformApp` 的错误提示包含改用 Host 的指引；缺 wrapper 不影响 Host | `platform_kit_core/test` / `tool/contract_suite/test` |
| 弹层 | 返回选中的 value、禁用项无响应、`barrierDismissible` 两种行为、role 透传、title/message 可选 | `tool/contract_suite/test` |
| 浏览器宿主映射 | `kIsWeb` 下按 `defaultTargetPlatform` 映射（iOS→Cupertino、macOS→Cupertino、Android/Windows/Linux/Fuchsia→Material）；显式 `environment` 覆盖生效；`kIsWeb` 不作风格 | `platform_kit_core/test`（用覆盖而非真的跑浏览器） |
| 依赖边界 | core、cupertino、material 的 pubspec 互不依赖对应 UI 包；core/material/cupertino 源码不 import 聚合包；只有聚合包依赖全部三个；不得直接依赖 `harmony_ui` | CI 脚本 |
| 导出面 | 仅依赖 `platform_kit` 的示例能导入 `PlatformApp`、`PlatformHost` 及全部首批组件；仅依赖 `platform_kit_cupertino` 的示例不会引入 `MaterialKit`（除非用户同时导入 material）；kit 扩展者只依赖 `platform_kit_core/kit.dart` 也能实现自定义 kit | API 导出测试 / 小型示例包 |
| 可发布性 | 每个发布包单独执行 `dart pub publish --dry-run`；聚合包能通过 pub 版本约束解析 | CI，发布前 |

补充约定：

- **测试中的平台切换。** Widget 测试不要依赖测试宿主的默认平台碰运气；核心构造函数接受 `PlatformEnvironment`（`platform` + `isWeb`）或直接使用 `resolve`，测试显式传入 iOS/Android/macOS/Windows/Linux 等组合，并在测试组件树顶层提供必要的主题、本地化与 MediaQuery 环境。
- **契约测试是硬门槛。** 任何新增语义组件必须先有契约测试；只在一个 kit 实现通过、另一个 kit 缺失或跳过测试的 PR 不合入。每个契约测试至少覆盖：正常态、禁用态（`onPressed: null` / `onChanged: null`）、加载或错误态（若该组件有）、语义标签、能力缺失。
- **不把行覆盖率当目标。** 核心解析、入口与契约行为需要分支覆盖；视觉像素不做硬性覆盖率或 golden 要求，因为原生控件在不同 Flutter 版本下本来就会变。
- **真实示例。** CI 还构建 `examples/gallery`（至少 `flutter build web` 或对应平台的测试构建），确保用户按 README 从零创建的工程能够解析四包依赖并运行；示例不依赖 workspace 内的隐式 path 例外，发布后要能用版本约束解析。
- **发布顺序。** core → material / cupertino → 聚合包依次发布，最后验证聚合包在干净环境中安装；四个包同版本、同日发布。若其中一步失败，后一步不能继续发新版本。

### 8.5 测试环境的最低矩阵

当前已落地的自动校验覆盖 Linux 风格的本地/CI 命令链（stable Flutter 上的格式、分析、全部测试、Gallery Web 构建与四包 dry-run）；共享契约测试通过显式环境参数覆盖 Material 与 Cupertino 分支。下面保留为发布前建议的最低设备矩阵，其中 Android / iOS 等真实宿主构建仍需后续补齐：

- Linux + 最新 stable Flutter 的 analyze 与全部单元/Widget 契约测试；
- 同一版本上的 `flutter test` 分别在默认平台与显式 iOS 环境下运行共享契约测试；
- `examples/gallery` 在 Android、iOS（可用真机或 CI 支持的环境）、Web 三个宿主至少各构建一次；Windows/Linux/macOS 桌面构建按可用 runner 逐步补齐；
- 每个发布包 `dart pub publish --dry-run`；
- 如果以后存在第三方 Harmony 适配包，它的构建矩阵由该包自己负责，不属于本仓库的必需门禁。

---

## 9. 架构决策记录（ADR）摘要

| ID | 决策 | 理由 | 代价 / 约束 |
|---|---|---|---|
| ADR-001 | 拆成 `platform_kit_core`、`platform_kit_cupertino`、`platform_kit_material`、`platform_kit` 四个发布包；聚合包依赖并重导出三个包 | 只用 iOS/macOS 风格的用户只装 core+cupertino；只用 Material 风格的用户只装 core+material；多数应用一次引入 `platform_kit`；由 pub 依赖机制完成引入，不需要用户记三个包名 | 四个包需要协调发布与版本；聚合包让“全部都要”的用户多一层依赖；包名需要发布前复查可用性 |
| ADR-002 | core 预设平台归属：iOS/macOS → Cupertino，Android/Windows/Linux/Fuchsia → Material；Web 按浏览器宿主 OS 选择；可通过 `resolve` / `fallback` 覆盖 | 用户明确要求 core 预设归属；“开箱即用”的默认行为不交给每个应用重复写；同时保留自定义入口 | core 每增加一个内建预设就多一条需要维护的规则；Web/特殊设备可能不符合预期，需要提供覆盖手段并写清文档 |
| ADR-003 | 语义组件显式声明少量类型化参数；不镜像原生参数，不用动态 `Map` / 透传规避同步；原生专属能力走逃生口 | 参数可读、可补全、可测试；用户接受“同步修改”，但不接受语义层照抄原生全部签名；避免把未类型化的 API 不稳定性带给业务 | 原生 UI 新增参数时，如果确实要在语义层暴露，需要人工决策与实现；无法覆盖原生控件全部能力，§6.5 的逃生口是设计的一部分 |
| ADR-004 | `PlatformApp` 与 `PlatformHost` 两个入口并存；共享 resolver、环境和语义组件；`PlatformApp` 依赖 `PlatformAppShell`，`PlatformHost` 依赖可选的 `PlatformHostWrapper` | 用户明确要求 App 级组件也要自适应，同时我们仍需要让已有 `MaterialApp` 宿主渐进接入；只保留一种入口会牺牲另一类场景 | 公共 API 面变大，文档与测试要同时覆盖两种接入；用户需要判断何时用 Host、何时用 App（§5.5 给出路线） |
| ADR-005 | `PlatformApp` 的 App 壳由 kit 的 `PlatformAppShell` 能力构建；MaterialKit 返回 MaterialApp/MaterialApp.router，CupertinoKit 返回 CupertinoApp/CupertinoApp.router；第三方 kit 提供自己的壳 | 切换 App 壳是“每个平台的原生感”的一部分；把 App 壳实现放回 kit 能让各平台分别决定默认行为；第三方 Harmony 也不需要伪造 Material/Cupertino 壳 | `PlatformApp` 必须实现并测试共享 App 参数的映射；不同 App 壳的默认行为与参数支持先由各壳自行定义，core 需要明确哪些字段是双方都必须支持的 |
| ADR-006 | v0.3 不提供统一的主题 token 系统；`PlatformAppSpec` 不包含原生主题类型；App 壳的主题选项由各适配包按自己的原生类型处理；Host 模式下 Material/Cupertino 读取宿主 App 的主题，第三方用 `PlatformHostWrapper` 安装自己的 Provider | 做一套覆盖 Material/Cupertino/第三方原生控件的主题系统远大于首版范围；半成品 token 更容易造成“看起来统一、细节全是例外”的维护债；保留原生主题最符合 Native First | v0.3 没有“一个 `PlatformApp(theme: ...)` 搞定品牌色”的体验；主题配置需要按所选原生 App 壳进行；未来若要统一 token，应基于真实需求重新立项（§10.1 第 2 项） |
| ADR-007 | Provider 注入分两条路：App 模式由 App 壳内部负责，Host 模式由 kit 的 `PlatformHostWrapper` 负责；Host 不承担 App 级主题 | MaterialApp 本身为 Cupertino 控件提供必要依赖，额外包一层反而可能造成主题叠加；`harmony_ui` 的 `OhosTheme` 这种子树 Provider 用 wrapper 就能覆盖 Navigator 下的页面与弹层 | 每个 kit 需要知道自己的 Provider 放在哪；第三方要分别实现壳和 wrapper（如果两种模式都要支持） |
| ADR-008 | 不对已有 `MaterialApp` 的应用做“纯配置、不改代码”的迁移承诺；推荐先用 `PlatformHost` 渐进替换组件，待迁移完成后再评估把根换成 `PlatformApp` | 现有应用的 `MaterialApp` 实例在根部构建，事后无法仅靠包配置换成 `CupertinoApp`；Host 方案无需重构根，风险小；避免用隐式全局配置制造难以追踪的行为 | 旧应用需要修改代码（替换组件、加 Host），不是零成本；`PlatformHost` 下仍是同一个 App 壳，iOS 原生 App 级行为不如 `PlatformApp` 彻底；若强行在根处条件分支切 App，会带来另一套 App 初始化工作与状态问题，不作为推荐路径 |
| ADR-009 | 首版由本仓库提供 Material / Cupertino 两个 kit；Harmony 不进入第一方，只保留第三方扩展契约，并用第三方场景验证契约可行性 | `harmony_ui` 是第三方 UI 库，且其原生 App 壳不明确；把未完成的 Harmony 承诺放进本仓库会带来无法维护的兼容性负担；扩展契约必须经过真实外部场景检验 | 需要公开并守住 kit 的接口稳定性；第三方 kit 需自行跟踪 harmony_ui 版本；第一方不保证 Harmony 适配质量 |
| ADR-010 | v0.3 首批清单先定为 6 个语义控件 + 2 个弹层 + 2 个入口 + 2 个能力；结构类 `Scaffold` / `AppBar` 等暂缓，是否纳入首版待确认 | 先验证参数绑定、解析、`PlatformApp`/`PlatformHost`、四包依赖与发布机制；结构组件会牵涉 Navigator、SafeArea、滚动与系统手势，风险高于输入类控件 | 首版不足以覆盖“现有应用整页无痛迁移”的所有场景；如果需求要求快速整页迁移，就必须提前做结构能力（§10.1 第 1 项），否则应把首版定位为可先用、可渐进扩展的基础套件 |
| ADR-011 | 四个包锁步版本号，按 core → 适配包 → 聚合包顺序发布；包内使用同一版本约束 | 共享契约跨包，错版会造成运行期错误或解析失败；锁步使文档与兼容性表述简单 | 任一包的改动会带动四包发布；发布流程被串行化，需要 CI 自动检查 |

---

## 10. 待确认问题、风险与下一步

### 10.1 需要你拍板的事项

1. **首批是否纳入最小结构能力（`Scaffold` / `AppBar` 等）？** 当前 §7 的范围能展示双入口、四包和能力契约，但已有 App 若大量使用 `Scaffold`、`AppBar`、底部导航等原生结构，只换 6 个控件无法完成整页迁移。可选：
   - A（当前方案）：v0.3 只做 6 控件 + 2 弹层，结构组件不进首批；现有应用可以先只替换已支持的控件，整页/整 App 迁移等结构组件加入后再做。
   - B：首批加入一组最小的 `PlatformScaffold` + `PlatformAppBar`（仍不碰列表、标签页、导航栏），让普通页面可迁移，但需要接受它们较高的设计与测试成本。
   - C：明确本阶段只验证“新 App 用 `PlatformApp`、旧 App 在已有页面上用 `PlatformHost` 渐进替换个别控件”，把整页迁移和结构组件另立 milestone。
   我的建议：若首要目标是尽快验证四包与双入口，选 C；若“旧应用整体切原生 App”必须在首版演示，选 B。需要你决定后再更新 §7.7 与 ADR-010。
2. **`PlatformApp` 的原生主题入口是否要在 v0.3 确定？** 本稿只确定“由各 App 壳拥有原生主题选项”，没有定义例如 `MaterialAppShell(themeBuilder: ...)` 的具体签名；在真正实现壳时要确定是构造时选项、回调还是 kit 构造配置。若你希望 v0.3 文档里就给出主题 API，需要单独设计，不应把它塞进 core 的统一 token。
3. **包名与目录名确认。** 推荐 `platform_kit_core`、`platform_kit_material`、`platform_kit_cupertino`、`platform_kit`，仓库根暂用 `platform_kit/`。查询时这四个名字在镜像站上无公开包，但不是名称预留；发布前要复查。
4. **迁移承诺的说法。** 你是否接受“已有 `MaterialApp` 应用不能只靠配置秒迁；推荐 Host 渐进替换、迁完再评估换 App 根”这一结论？还是希望我们把“在 App 根部做平台分支、iOS 直接运行 CupertinoApp”也作为一种官方迁移方式写进文档（并承担其路由/主题/状态迁移说明）？
5. **首批组件的参数与示例语言。** §3 和 §7 的字段（如 `PlatformButton` 的 `variant` / `size` / `expand`）是否作为正式首版 API 的基线？本稿故意没有显示品牌色、统一字体等视觉 token；确认是否认同这样的职责边界。

### 10.2 主要风险与应对

| 风险 | 说明 | 应对 |
|---|---|---|
| 结构能力缺口 | 只做基础控件时，“一个 App 用 PlatformApp 就能原生”的承诺不完整；旧应用整页迁移仍要写原生 Scaffold/AppBar | 在文档和 README 中明确首版范围；§10.1 第 1 项拍板；不要用宣传语把可控范围说成整套 Flutter 原生 UI 替代品 |
| 上游 UI 库 API 变化 | `CupertinoButton` 等原生控件参数或默认行为随 Flutter 版本变化；我们的契约测试需要同步更新 | 锁步兼容矩阵；示例与契约测试在 stable 上持续跑；对破坏性变化在迁移指南中说明；用户接受参数会同步，但语义层尽量只保留稳定的小子集 |
| “原生”与 Flutter 原生默认行为有差距 | Flutter 的 Cupertino 控件并不总是与当前 iOS 系统控件逐像素一致；`MaterialApp` 下的 Cupertino 控件依赖由 Flutter 提供 | 把承诺限定为“使用各平台原生的 Flutter kit 控件与 App 壳”，不做逐像素或系统版本级一致性保证；必要时用户走逃生口 |
| Web 按宿主 OS 判断引起意外 | Web 上 `defaultTargetPlatform` 取决于浏览器所在操作系统，且受浏览器环境、测试环境等影响；这和“Web 平台”不是一回事 | 明确写入文档；`PlatformEnvironment` / `resolve` 可覆盖；在测试中覆盖而不是依赖测试宿主默认平台；不为 Web 单独造 Material/Cupertino 风格规则 |
| `Theme.of(context)` 在 CupertinoApp 下不可用 | 平台相关页面代码拿不到 Material 主题，误用会运行时失败 | 文档示例不使用 `Theme.of` 判断 Cupertino 壳；需要平台判断时用入口/环境 API；代码审查与 `flutter analyze` 的 `use_build_context_synchronously` 等 lint 辅助 |
| 四包发布与版本漂移 | 用户可能只升级聚合包中的部分包，或适配包与 core 版本不匹配 | 四包锁步版本、CI dry-run 与发布顺序检查；聚合包的约束写清楚；pub 的求解结果在干净环境验证 |
| 第三方 Harmony 适配的持续性 | `harmony_ui` 0.6.5 的 API 与约束会变化；其 App 壳实现未必及时产出 | 第一方不做质量承诺；只约定契约与扩展测试样例；第三方包自行声明兼容的 Flutter / harmony_ui 版本 |
| 弹层与手势差异 | Material 与 Cupertino 对遮罩关闭、返回键、操作顺序、滚动与键盘焦点的处理不同 | 契约测试覆盖行为与返回值；文档写行为约定；视觉顺序由 kit 负责；无法统一的极端场景引导用原生弹层 API |

### 10.3 建议的实施顺序（v0.3 之后的工程落地）

1. **确认范围与命名**：拍板 §10.1 第 1、3、4 项；在 README 与 ADR 中固定首批清单和迁移承诺。
2. **搭四包骨架**：`platform_kit_core` → `platform_kit_material` / `platform_kit_cupertino` → `platform_kit`，设置 workspace、分析选项、公共 CI；确认包在干净环境可解析。
3. **先做 core 的“骨架”**：环境与 id、`PlatformKit` 能力容器、resolver、入口、错误类型；固定 `PlatformKit` 扩展 API，避免之后频繁破坏性变更。
4. **首个语义组件纵向切片**：`PlatformButton` 从 core 契约到 MaterialKit、CupertinoKit、契约测试、示例、导出全部跑通；验证“参数声明 + 能力对象”的 DX。
5. **补齐 6 控件 + 2 弹层**：每加一个组件都按第 4 步闭环；同时建立共享契约测试集。
6. **双入口**：实现 `PlatformApp`（MaterialAppShell / CupertinoAppShell / `.router`）与 `PlatformHost`（wrapper 链），补齐能力缺失路径和测试；示例同时展示两种接入。
7. **迁移与外部扩展验证**：在 `examples/` 加一个“已有 MaterialApp 应用的 Host 渐进迁移”示例；用不依赖 harmony_ui 的假第三方 kit 跑通“第三方包只依赖 core”的路径。若实际要做 `platform_kit_harmony`，由独立仓库按其自身的支持矩阵实现。
8. **再决定结构组件与主题**：根据真实示例反馈决定是否立项 `PlatformScaffold` / `PlatformAppBar`、导航类组件和原生主题选项；不要在第一轮同时铺开。

### 10.4 一个最重要的结论

**v0.3 的核心不是“更多组件”，而是把边界固定下来：core 管语义、预设与入口；kit 管原生实现与 App 壳；聚合包负责一次引入；第三方只依赖 core 契约；应用负责业务页面。** 组件可以慢慢加；一旦边界错了（例如 core 开始依赖某个 UI 包、语义层开始透传原生参数、或 `PlatformApp` 绕开 kit 自己判断平台），后面每加一个组件都会把这些错误放大。这一版把 `PlatformApp` 加回来、把四包拆开、把参数显式声明，就是为了在这个边界内让“每个平台的原生感”和“可扩展”同时成立。

---

## 11. 外部参考与调研记录

以下链接与版本信息是 2026-12-30 查阅时的公开资料；版本和平台行为会变化，实施前须以对应版本的实际 API 为准。

**Flutter 官方 API：**

- [MaterialApp](https://api.flutter.dev/flutter/material/MaterialApp-class.html)：普通与 `.router` 构造；`home` / `routes` / `routerConfig`、本地化、builder 等应用级参数。
- [CupertinoApp](https://api.flutter.dev/flutter/cupertino/CupertinoApp-class.html)：普通与 `.router` 构造；使用 Material widgets 时也需要 MaterialApp 提供的依赖；CupertinoApp 不自动创建 Material 相关依赖。
- [defaultTargetPlatform](https://api.flutter.dev/flutter/foundation/defaultTargetPlatform.html)：在 Web 上返回浏览器所在的操作系统；`kIsWeb` 不能替代平台风格判断，只能说明是否运行在 Web 上。
- [ThemeData.cupertinoOverrideTheme](https://api.flutter.dev/flutter/material/ThemeData/cupertinoOverrideTheme.html)：MaterialApp 下的 Material 主题会为 Cupertino 子树的 `CupertinoTheme` 提供派生值，并可用 `cupertinoOverrideTheme` 覆盖。

**第三方 / 外部资料：**

- [harmony_ui（镜像站页面）](https://pub-web.flutter-io.cn/packages/harmony_ui)：本次查阅版本为 0.6.5（2026-12-26 发布）；`OhosTheme` / `OhosThemeData` 等公开 API。本仓库首版不依赖、不承诺兼容；仅作为第三方适配场景示例引用。
- [harmony_ui 仓库](https://atomgit.com/oh-flutter/harmony_ui)：第三方包的源码与版本记录。
- [Flutter 官方文档（adaptive / platform adaptations）](https://docs.flutter.dev/ui/adaptive-responsive/platform-adaptations)：Flutter 各平台默认适配行为的背景资料。

**包名可用性查询（2026-12-30，通过镜像站）：**

- 查询方式：镜像站 `https://pub-web.flutter-io.cn/` 的公开包 API；404 只表示查询当时没有公开包，**不是名称预留**，正式发布前必须复查。
- 查询为公开未占用的推荐名：`platform_kit_core`、`platform_kit_material`、`platform_kit_cupertino`、`platform_kit`。
- 查询中已存在的相近名称不采用；最终名称在正式发布前仍需复查，本文档不保留未经最终核验的历史候选清单。
- 所有依赖拉取、包页链接与发布前检查均使用 `https://pub-web.flutter-io.cn/`；文档与脚本不访问其他包源。

**本仓库历史文档：**

- v0.1、v0.2 草案（`PlatformApp` 参数镜像、三包、移除 `PlatformApp` 的宿主内嵌方案等）已完成历史使命并清理；当前只保留本设计基线与 Docsify 使用文档，避免旧命名与新结构并存造成误导。
