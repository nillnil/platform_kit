# 语义组件与定制

PlatformKit 提供 8 个控件、2 个命令式弹层和 1 个应用栏。它们共享同一套入口、调用方式与 `overrides` 机制；原生外观由当前 kit 决定。公开签名以各包源码为准。

## 一览

| 语义 API | 用途 | MaterialKit 映射 | CupertinoKit 映射 |
|---|---|---|---|
| `PlatformButton` | 带文案、强调层级、尺寸、加载态的按钮 | Material 按钮体系 | `CupertinoButton` 样式 |
| `PlatformIconButton` | 以图标为主、带无障碍标签的按钮 | `IconButton` 体系 | 带图标的 `CupertinoButton` 样式 |
| `PlatformTextField` | 单行文本输入 | `TextField` + `InputDecoration` | `CupertinoTextField`，标签与错误文案由适配层排版 |
| `PlatformSwitch` | 开关 | `Switch` | `CupertinoSwitch` |
| `PlatformSlider` | 连续或分段滑杆 | `Slider` | `CupertinoSlider` |
| `PlatformCheckbox` | 布尔或三态勾选 | `Checkbox` | `CupertinoCheckbox` |
| `PlatformActivityIndicator` | 不确定进度指示器 | `CircularProgressIndicator` | `CupertinoActivityIndicator` |
| `PlatformAppBar` | 页面应用栏 | `AppBar` | `CupertinoNavigationBar` |
| `showPlatformDialog<T>` | 确认、提示类对话框 | `showDialog` + `AlertDialog` | `showCupertinoDialog` + `CupertinoAlertDialog` |
| `showPlatformActionSheet<T>` | 操作列表弹层 | `showModalBottomSheet` + 列表 | `showCupertinoModalPopup` + `CupertinoActionSheet` |

映射说明实现方向，各 kit 按原生规范决定尺寸、间距、触控区、动效与按钮排列。测试验证共享语义与可访问性契约，不要求跨 kit 像素一致。

## 共用语义

### 按钮变体与尺寸

```dart
enum PlatformButtonVariant { primary, secondary, plain, destructive }

enum PlatformControlSize { small, medium, large }
```

- `primary`：页面的主要操作，kit 使用其原生强调样式。
- `secondary`：次要操作，仍有按钮存在感。
- `plain`：弱化存在感，常用于图标按钮或轻量操作。
- `destructive`：危险或不可逆操作，kit 应体现危险语义。
- `size` 是相对尺寸意图，映射到各 kit 自己的尺寸体系，不承诺跨端相同像素值。

### 动作角色

`PlatformAction<T>` 描述弹层里的一个操作：

| 字段 | 类型 | 说明 |
|---|---|---|
| `label` | `String` | 操作文案，必填 |
| `value` | `T?` | 选中后用来完成弹层 `Future` 的值；取消类操作通常为 `null` |
| `role` | `PlatformActionRole` | `normal` / `primary` / `destructive` / `cancel` |
| `enabled` | `bool` | 为 `false` 时不可点击，也不关闭弹层 |

`role` 表达视觉与语义优先级：`primary` 是推荐操作，`destructive` 使用危险样式，`cancel` 表示取消或关闭，`normal` 是普通操作。具体按钮顺序与分组由 kit 按原生规范决定。Cupertino 操作表在只有一个 `cancel` 时把它放到系统取消位置，Material 则按普通文本按钮渲染。

## overrides 定制单个组件

所有语义控件与弹层都有一个 `overrides: List<Object>` 参数（默认空列表），用于在不替换整个 kit 的前提下定制当前 kit 的实现。

- **传入当前 kit 的 Options**：例如 `MaterialButtonOptions`、`CupertinoTextFieldOptions`、`MaterialDialogOptions<T>`。只有当前 kit 能识别的 Options 会生效，其他 kit 的 Options 被忽略，因此同一份页面代码可以同时列出两个 kit 的 Options。
- **同类只取第一个**：如果同一个控件的 `overrides` 里有多个当前 kit 的同类 Options，只使用第一个。
- **`transform`**：在渲染前接收并返回新的 Spec，可修改文案、值、颜色等语义参数。每个控件、每种弹层都有自己的基类：`PlatformButtonOptions`、`PlatformIconButtonOptions`、`PlatformTextFieldOptions`、`PlatformSwitchOptions`、`PlatformSliderOptions`、`PlatformCheckboxOptions`、`PlatformActivityIndicatorOptions`、`PlatformAppBarOptions`、`PlatformDialogOptions<T>`、`PlatformActionSheetOptions<T>`。
- **`build` / `present`**：`build` 接收当前 `BuildContext`、变换后的 Spec 与默认实现生成的 Widget，可以包裹默认实现（加 `Tooltip`、`Key`、间距、点击埋点等）或直接替换它；弹层的 `present` 接收上下文与 Spec，可直接换成自定义弹层。`present` 返回未来，仍按语义返回 `T?`。

例如，只缩短按钮文案并给默认按钮包一层提示：

```dart
PlatformButton(
  label: '保存更改',
  onPressed: save,
  overrides: <Object>[
    MaterialButtonOptions(
      transform: (spec) => spec.copyWith(label: '保存'),
      build: (context, spec, defaultButton) =>
          Tooltip(message: '保存当前修改', child: defaultButton),
    ),
    CupertinoButtonOptions(
      transform: (spec) => spec.copyWith(label: '保存'),
    ),
  ],
);
```

完整 Options 类在每个适配包导出：`MaterialButtonOptions`、`MaterialIconButtonOptions`、`MaterialTextFieldOptions`、`MaterialSwitchOptions`、`MaterialSliderOptions`、`MaterialCheckboxOptions`、`MaterialActivityIndicatorOptions`、`MaterialAppBarOptions`、`MaterialDialogOptions<T>`、`MaterialActionSheetOptions<T>`，以及对应的 `Cupertino*Options`。每个 Options 类都继承对应的 core 基类，`transform` 的类型就是该组件的 Spec 类型。

需要**全局**统一替换某个能力时，继承 `MaterialKit` 或 `CupertinoKit` 并覆写对应的能力 getter，见[自定义与第三方 Kit](extending.md)。

## 控件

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
    this.overrides = const <Object>[],
  });

  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final Widget? leading;
  final Widget? trailing;
  final bool expand;
  final List<Object> overrides;
}
```

- `onPressed` 为 `null` 表示禁用；`loading: true` 时 kit 展示活动指示器并忽略点击触发，具体布局由各自生态决定。
- `leading` / `trailing` 接受 `Widget`，不绑定图标库。
- `expand` 控制按钮是否占满可用宽度。
- 需要特殊的原生样式时，用 `overrides` 做局部定制，或直接使用原生按钮。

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
    this.overrides = const <Object>[],
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final List<Object> overrides;
}
```

- `icon` 是 `Widget`，可以是 `Icon`、Cupertino 图标或自定义 SVG / 图片。
- `label` 必填，作为无障碍标签；两个第一方 kit 都用它提供按钮语义，Material 还把它用作 `Tooltip` 文案。
- `loading: true` 时两个 kit 都忽略点击。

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
    this.overrides = const <Object>[],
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
  final List<Object> overrides;
}
```

- 不传 `controller` 时由组件自动创建并在销毁时释放；传入后由调用方负责释放。`focusNode` 遵循同样的规则。不要在 `build` 中临时创建 `TextEditingController`。
- Material 用 `TextField` / `InputDecoration` 处理标签、提示与错误文本；Cupertino 用 `CupertinoTextField`，由适配层在输入框上方排版标签、下方排版错误文案，并补充语义节点。
- 需要 `prefix`、`suffix`、`maxLength`、清除按钮等原生能力时，使用 `CupertinoTextField` 等原生控件，或通过 `overrides` 替换为自定义实现。

### PlatformSwitch

```dart
class PlatformSwitch extends StatelessWidget {
  const PlatformSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.overrides = const <Object>[],
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final List<Object> overrides;
}
```

`onChanged` 必传但可为 `null`：显式传 `null` 表示禁用；`semanticLabel` 补充无障碍名称。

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
    this.overrides = const <Object>[],
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final String? semanticLabel;
  final List<Object> overrides;
}
```

- `onChanged` 显式传 `null` 表示禁用。
- `min < max`、`value` 位于 `[min, max]`、`divisions` 为 `null` 或大于 `0`，由 core 的断言检查，assert 启用时非法输入会直接失败。
- 各 kit 对应原生滑杆，外观与刻度样式遵循各自生态。

### PlatformCheckbox

```dart
class PlatformCheckbox extends StatelessWidget {
  const PlatformCheckbox({
    super.key,
    this.value = false,
    this.tristate = false,
    this.onChanged,
    this.activeColor,
    this.semanticLabel,
    this.overrides = const <Object>[],
  });

  final bool? value;
  final bool tristate;
  final ValueChanged<bool?>? onChanged;
  final Color? activeColor;
  final String? semanticLabel;
  final List<Object> overrides;
}
```

- `onChanged` 为 `null` 表示禁用。
- `tristate: true` 时允许 `value` 为 `null` 表示未确定；非三态模式要求 `value` 非空（默认 `false`）。
- `activeColor` 传给原生勾选框；`semanticLabel` 由两个 kit 统一包装为语义标签。
- `onChanged` 收到的是 `bool?`，业务侧勾选状态通常自己维护，见 [Gallery](https://github.com/nillnil/platform_kit/tree/main/examples/gallery)。

### PlatformActivityIndicator

```dart
class PlatformActivityIndicator extends StatelessWidget {
  const PlatformActivityIndicator({
    super.key,
    this.size = PlatformControlSize.medium,
    this.semanticLabel,
    this.overrides = const <Object>[],
  });

  final PlatformControlSize size;
  final String? semanticLabel;
  final List<Object> overrides;
}
```

表示“正在进行但进度未知”的活动状态；Material 映射到 `CircularProgressIndicator`，Cupertino 映射到 `CupertinoActivityIndicator`。

### PlatformAppBar

```dart
class PlatformAppBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  const PlatformAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const <Widget>[],
    this.centerTitle = true,
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
    this.foregroundColor,
    this.preferredHeight = 56.0,
    this.overrides = const <Object>[],
  });

  final String? title;
  final Widget? leading;
  final List<Widget> actions;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double preferredHeight;
  final List<Object> overrides;
}
```

- Material 映射为 `AppBar`，Cupertino 映射为 `CupertinoNavigationBar`（`actions` 放入 `trailing` 的 `Row`）。
- `PlatformAppBar` 实现了 `ObstructingPreferredSizeWidget`，可通过 `preferredSize` 与页面骨架协作；`shouldFullyObstruct` 恒为 `true`。
- `preferredHeight` 默认 `56`（Material 工具栏高度）；放进 `CupertinoPageScaffold.navigationBar` 时应传 `44`，并由页面骨架负责布局。
- `centerTitle` 只在 Material 一侧生效；Cupertino 导航栏标题按原生规范居中。
- `foregroundColor` 在两个 kit 都生效：Material 传给 `AppBar`，Cupertino 通过 `IconTheme` 与 `DefaultTextStyle` 应用；`backgroundColor` 同理。
- **`PlatformAppBar` 不创建页面骨架。** 当前没有 `PlatformScaffold`，因此需要按当前页面骨架使用：

```dart
final bool isCupertino =
    PlatformKitScope.of(context).id == PlatformKitIds.cupertino;

final Widget page = isCupertino
    ? CupertinoPageScaffold(
        navigationBar: const PlatformAppBar(
          title: '设置',
          preferredHeight: 44,
        ),
        child: body,
      )
    : Scaffold(
        appBar: const PlatformAppBar(title: '设置'),
        body: body,
      );
```

这类骨架分支建议收敛在少数页面壳组件中；业务页面其余部分继续使用统一的语义组件。使用原生 `Scaffold` 或 `CupertinoPageScaffold` 时，分别导入 `package:material_ui/material_ui.dart` 或 `package:cupertino_ui/cupertino_ui.dart`；在独立应用中直接 import 这些原生库时，需要把 `material_ui` / `cupertino_ui` 加入应用依赖，见[环境与原生 UI 包](packages.md#环境与原生-ui-包)。

## 两个弹层函数

```dart
Future<T?> showPlatformDialog<T>({
  required BuildContext context,
  required String title,
  String? message,
  required List<PlatformAction<T>> actions,
  bool barrierDismissible = true,
  List<Object> overrides = const <Object>[],
});

Future<T?> showPlatformActionSheet<T>({
  required BuildContext context,
  String? title,
  String? message,
  required List<PlatformAction<T>> actions,
  bool barrierDismissible = true,
  List<Object> overrides = const <Object>[],
});
```

两个函数从 `context` 读取当前 kit，并调用该 kit 的 `PlatformDialogPresenter` / `PlatformActionSheetPresenter` 能力。行为约定：

- `actions` 至少一项；为空时，`showPlatformDialog` / `showPlatformActionSheet` 在打开任何弹层之前同步抛 `ArgumentError`。
- 点击可用的操作后关闭弹层，并以该操作的 `value` 完成 `Future`；禁用操作不关闭也不返回。
- `barrierDismissible: true` 时，点击屏障或系统返回使 `Future` 以 `null` 完成；为 `false` 时两个第一方 kit 都不允许通过点击屏障或系统返回关闭弹层。
- `overrides` 传给 Presenter；例如用 `MaterialDialogOptions<T>(transform: ...)` 改标题/消息，或用 `present` 替换为自定义的 `showDialog`。如果 `transform` 把 `actions` 变为空列表，第一方 Presenter 会在显示弹层前抛 `ArgumentError`。
- 没有通用的 `content` 槽位；需要完全自定义内容时，用对应 kit 的 Options `present`，或直接调用原生 dialog API。

示例：

```dart
final String? result = await showPlatformDialog<String>(
  context: context,
  title: '删除草稿？',
  message: '删除后无法恢复。',
  actions: const <PlatformAction<String>>[
    PlatformAction<String>(label: '取消', value: null, role: PlatformActionRole.cancel),
    PlatformAction<String>(
      label: '删除',
      value: 'deleted',
      role: PlatformActionRole.destructive,
    ),
  ],
  overrides: const <Object>[
    MaterialDialogOptions<String>(),
  ],
);
```

## 与原生控件协作

语义组件覆盖高频、跨 kit 能说清楚的共性；同一页面可以混用原生控件：

```dart
Column(
  children: <Widget>[
    PlatformButton(label: '保存', onPressed: save),
    // 需要 Material 三段式按钮或 Cupertino 搜索栏时直接使用原生控件。
    SegmentedButton<String>(segments: segments, onSelectionChanged: onSegment),
    CupertinoSearchTextField(onChanged: onSearch),
  ],
);
```

`PlatformApp` 的 Cupertino 分支创建 `CupertinoApp`，不会额外提供 Material 的 `Scaffold`、`Theme` 等祖先；依赖 Material 专属祖先的页面应在 Host 模式下保留官方 `MaterialApp`，或把相应页面骨架切到 Cupertino。`PlatformHost` 则把选中的 kit 能力安装到宿主 App 内，不影响宿主的主题与导航。

## 契约与测试覆盖

共享契约与集成测试位于 [`tool/contract_suite`](https://github.com/nillnil/platform_kit/tree/main/tool/contract_suite)，两个第一方 kit 运行同一套用例，覆盖：

- 8 个语义控件的 Material 与 Cupertino 分支构建、关键无障碍标签、禁用态、`loading` 去重与非法滑块参数；
- `PlatformTextField` 的 controller / focusNode 自动创建、替换与释放，以及外部传入路径；
- 两个弹层的操作值、取消值、屏障与系统返回、`barrierDismissible: false`、禁用操作、空 `actions`；
- `overrides` 的 kit 定向匹配、同类取第一个、`transform` 与 `build` / `present` 钩子，以及弹层 Spec 的传递顺序；
- `PlatformApp` / `PlatformHost` 的 kit 解析、原生壳映射、路由、缺失能力与 `PlatformKitScope` 错误。

Gallery 的 Widget 测试覆盖双入口、应用栏、勾选框、`overrides`、弹层交互与原生详情路由。
