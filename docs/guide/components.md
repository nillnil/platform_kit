# 首批语义组件

> **状态：** 首批 6 个控件与 2 个弹层已在 v0.1.0 实现，并由 core 单元测试、两个第一方 kit 的共享契约/集成测试及 Gallery 测试覆盖。四个包尚未发布到包源；公开签名以各包源码为准，下面记录当前版本的实际语义与行为边界。

## 一览

| 语义 API | 用途 | MaterialKit 映射 | CupertinoKit 映射 |
|---|---|---|---|
| `PlatformButton` | 带文案、强调层级、尺寸、加载态的按钮 | Material 按钮体系 | `CupertinoButton` 样式 |
| `PlatformIconButton` | 以图标为主、带无障碍标签的按钮 | `IconButton` 体系 | 带图标的 `CupertinoButton` 样式 |
| `PlatformTextField` | 单行文本输入 | `TextField` + `InputDecoration` | `CupertinoTextField`，标签与错误文案由适配层排版 |
| `PlatformSwitch` | 开关 | `Switch` | `CupertinoSwitch` |
| `PlatformSlider` | 连续或分段滑杆 | `Slider` | `CupertinoSlider` |
| `PlatformActivityIndicator` | 不确定进度指示器 | `CircularProgressIndicator` | `CupertinoActivityIndicator` |
| `showPlatformDialog<T>` | 确认、提示类对话框 | `showDialog` + `AlertDialog` | `showCupertinoDialog` + `CupertinoAlertDialog` |
| `showPlatformActionSheet<T>` | 操作列表弹层 | `showModalBottomSheet` + 列表 | `showCupertinoModalPopup` + `CupertinoActionSheet` |

映射是**实现方向**，不是像素级一致性承诺：各 kit 按原生规范决定尺寸、间距、触控区与动效。测试验证的是共享语义与可访问性契约，不要求跨 kit 截图逐像素相同。

## 共用语义

### 按钮变体

```dart
enum PlatformButtonVariant { primary, secondary, plain, destructive }

enum PlatformControlSize { small, medium, large }
```

- `primary`：页面的主要操作，kit 使用其原生强调样式。
- `secondary`：次要操作，仍具有按钮存在感。
- `plain`：弱化存在感，常用于图标按钮或轻量操作。
- `destructive`：危险或不可逆的操作，kit 应体现危险语义。
- `size` 是相对尺寸意图：`small`、`medium`、`large` 映射到各 kit 自己的尺寸体系，不承诺跨端相同像素值。

### 动作角色

`PlatformAction<T>` 描述弹层里的一个操作：

| 字段 | 类型 | 说明 |
|---|---|---|
| `label` | `String` | 操作文案，必填 |
| `value` | `T?` | 选中后用来完成弹层 `Future` 的值；取消类操作通常为 `null` |
| `role` | `PlatformActionRole` | `normal` / `primary` / `destructive` / `cancel` |
| `enabled` | `bool` | 为 `false` 时不可点击，也不关闭弹层 |

`role` 表达的是视觉与语义优先级：`primary` 是推荐操作，`destructive` 使用危险样式，`cancel` 表示取消或关闭，`normal` 是普通操作。**具体按钮顺序、是否垂直堆叠、是否加分隔线、Cupertino 取消项是否单独固定，由 kit 按原生规范决定。**

## 六个控件

### PlatformButton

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
  // build ...
}
```

- `onPressed` 为 `null` 时表示禁用；`loading: true` 时 kit 展示活动指示器并忽略点击触发，具体布局由各自生态决定。
- `leading` / `trailing` 接受 `Widget`，不绑定某套图标库。
- `expand` 控制按钮是否占满可用宽度。
- 语义层不暴露 `padding`、`foregroundColor`、`side`、`minimumSize` 等整套原生样式参数；需要它们时使用原生按钮。

### PlatformIconButton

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
  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  // build ...
}
```

- `icon` 是 `Widget`：调用方可以用 `Icon(Icons.add)`、Cupertino 图标或自定义 SVG / 图片，core 不需要认识图标库。
- `label` 必填：它是无障碍标签，同时可作为工具提示或长按提示文案。纯图标按钮不能省略语义标签。

当前实现中，两个 kit 都用 `label` 提供按钮语义标签；Material 分支还把它用作 Tooltip 文案。`loading: true` 时两个 kit 都会忽略点击。

### PlatformTextField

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
  // State<PlatformTextField> createState() ...
}
```

- `PlatformTextField` 是 `StatefulWidget`：**不传 `controller` 时由组件内部创建并在销毁时释放；传入了则由调用方负责释放。** 不要在 `build` 中临时创建 `TextEditingController`。
- Material 用 `TextField` / `InputDecoration` 处理标签、提示与错误文本；Cupertino 用 `CupertinoTextField`，并在输入框上方排版标签、下方排版错误文案，再补上相应的语义节点。两套实现都通过了自动创建/释放与外部传入 controller 两种路径的共享契约测试。
- 首批没有 `prefix`、`suffix`、`maxLength`、`clearButtonMode`、`obscureToggle` 等参数；需要这些能力时用原生输入框。

### PlatformSwitch

```dart
class PlatformSwitch extends StatelessWidget {
  const PlatformSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  // build ...
}
```

`onChanged` 是必传但可空的参数：显式传 `null` 表示禁用；`semanticLabel` 用于补充无障碍名称。

### PlatformSlider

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
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final String? semanticLabel;
  // build ...
}
```

- `onChanged` 显式传 `null` 表示禁用。
- `min < max`、`value` 位于 `[min, max]`、`divisions` 为 `null` 或大于 `0`；这些约束在 core 与两个 kit 的 Builder 中以断言检查，debug 模式下非法输入会直接失败，并有契约测试覆盖。
- 各 kit 的 `CupertinoSlider` / Material `Slider` 可能对 `divisions`、标签等有不同支持程度；差异属于适配层要填平的契约范围。

### PlatformActivityIndicator

```dart
class PlatformActivityIndicator extends StatelessWidget {
  const PlatformActivityIndicator({
    super.key,
    this.size = PlatformControlSize.medium,
    this.semanticLabel,
  });

  final PlatformControlSize size;
  final String? semanticLabel;
  // build ...
}
```

表示“正在进行但进度未知”的活动状态；Material 映射到 `CircularProgressIndicator`，Cupertino 映射到 `CupertinoActivityIndicator`。确定性进度条不在首批范围内。

## 两个弹层函数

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

两个函数都从 `context` 读取当前 kit，并调用该 kit 的 `PlatformDialogPresenter` / `PlatformActionSheetPresenter` 能力。行为约定：

- `actions` 至少一项；为空时，两个第一方 Presenter 会在打开任何弹层之前同步抛 `ArgumentError`，并由共享契约测试覆盖。
- 点击可用的操作后关闭弹层，并以该操作的 `value` 完成 `Future`；禁用操作不关闭也不返回。
- `barrierDismissible: true` 时，点击屏障或系统返回使 `Future` 以 `null` 完成；为 `false` 时两个第一方 kit 都不允许通过点击屏障或系统返回关闭弹层。这两类行为都由共享契约测试覆盖。
- 没有任意自定义的 `content` 槽位；需要自定义弹层内容时直接调用原生 dialog API。
- `role` 由 `PlatformActionRole` 枚举在类型层面限定；空 `actions` 由实现校验。不要在业务层假定某种按钮排列顺序，顺序和分组由 kit 按原生规范处理。

示例见[快速开始](quickstart.md)。

## 不在首批之内的能力

| 未纳入 | 说明 / 替代方式 |
|---|---|
| `PlatformScaffold`、`PlatformAppBar` | 结构型组件与页面壳强相关，仍在[设计基线 §10](../design.md) 的待确认项；首批没有结构组件 |
| 标签页、底部导航、弹窗之外的菜单 | 由后续语义组件覆盖，或当前直接用原生方案 |
| 带校验与提交的表单系统 | 不是控件的替代品；页面自行组织状态与校验 |
| 日期/时间选择、提示条、下拉刷新 | 尚未定义跨 kit 契约，直接用原生组件 |
| 统一主题、字体、间距 token | 不在 core 范围，见[主题、本地化、路由](theme-i18n-routing.md) |
| 自定义弹层内容槽位 | 使用各平台原生弹层 API |
| 各原生控件的完整参数表 | 使用具体 kit 的原生组件，或按[扩展指南](extending.md) 替换单个能力 |

## 直接使用原生控件

语义组件只覆盖高频、跨 kit 能说清楚的共性。你可以在同一个页面里混用：

```dart
Column(
  children: [
    PlatformButton(label: '保存', onPressed: save),
    // 必须使用 Material 三段式按钮或 Cupertino 原生搜索栏时，直接用原生控件。
    SegmentedButton<String>(/* ... */),
    CupertinoSearchTextField(/* ... */),
  ],
);
```

如果整个页面只有某一个平台形态，也可以在该页面内显式按平台分支；把这类分支收敛在少数页面，不让它扩散到公共业务层。注意在 `PlatformApp` 的 Cupertino 分支下不存在 Material 主题，也没有自动提供的 Material 祖先；不要用 `Theme.of(context)` 当作跨壳的平台判断。

## 契约测试覆盖

共享契约与集成测试位于[`tool/contract_suite`](../../tool/contract_suite)，两个第一方 kit 使用同一套用例：

- 6 个语义组件的 Material 与 Cupertino 分支都能在对应环境中构建，并暴露关键无障碍标签；两个 kit 的布局不要求逐像素相同；
- `PlatformTextField` 的 controller 自动创建/释放与外部传入两种路径；
- 禁用、`loading` 时不重复触发、空 `actions`、非法滑块参数等边界；
- 弹层返回值：操作值、取消值、点击屏障或系统返回关闭得到 `null`、`barrierDismissible: false` 时无法通过屏障或系统返回关闭、禁用操作不响应；
- `PlatformApp` / `PlatformHost` 的 kit 解析、原生壳映射、路由、缺失能力与 `PlatformKitScope` 错误。

Gallery 的 Widget 测试另外覆盖了双入口嵌入、弹层在真实页面中的返回值以及原生详情路由与输入状态保留。
