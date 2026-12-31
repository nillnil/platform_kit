# 自定义与第三方 Kit

PlatformKit 的扩展分三层，按影响范围选择：

| 需要改变什么 | 使用方式 |
|---|---|
| 个别调用点的文案、参数或外观 | 传入 `overrides`，见[overrides 定制单个组件](components.md#overrides-定制单个组件) |
| 整个应用统一替换某个控件、弹层或 App 壳 | 继承 `MaterialKit` / `CupertinoKit`，覆写对应能力 getter，见下文“替换内置 kit 的单个能力” |
| 接入全新的平台（例如 HarmonyOS） | 编写只依赖 core 的第三方 kit 包 |

## 编写 `supports()`

每个 Kit 都要实现无参的 `supports()`，返回它是否匹配当前环境。`CupertinoKit` 在 iOS / macOS 上返回 `true`，`MaterialKit` 在 Android / Windows / Linux / Fuchsia 上返回 `true`；Web 跟随浏览器宿主平台的 `TargetPlatform`。需要按厂商、ROM 或 Web 环境细分时，在 Kit 内部保存判断条件并在 `supports()` 中判断。

例如应用启动前检测 ROM，把结果作为构造参数传给品牌 Kit：

```dart
import 'package:platform_kit/platform_kit.dart';

final class ColorOsKit extends MaterialKit {
  const ColorOsKit({required this.active});

  final bool active;

  @override
  bool supports() => active && super.supports();

  @override
  PlatformButtonBuilder get buttonBuilder => const ColorOsButtonBuilder();
}

final bool isColorOs = detectOem() == 'coloros'; // 应用或 Kit 包提供的同步检测。
const material = MaterialKit();
const cupertino = CupertinoKit();

PlatformApp(
  kits: [ColorOsKit(active: isColorOs), material, cupertino],
  home: const HomePage(),
);
```

- `supports()` 必须返回 `bool`，可以读取 Kit 自己保存的配置或检测结果，也可以使用 `defaultTargetPlatform` 与 `kIsWeb`。
- OEM、ROM、Web 等环境判断由应用或 Kit 包负责。可以使用 Flutter 的 `kIsWeb`、启动前得到的配置，或在 Kit 内部完成判断；`supports()` 与 `resolve` 都不接收环境参数。
- `resolve` 返回值非空时优先使用；返回 `null` 时按 `kits` 顺序使用第一个 `supports()` 为真的 Kit，再回退到 `fallback` 或唯一 Kit。
- `id` 只是诊断与配置标识，不参与选择。完整选择顺序见[App 与 Host 入口](app-and-host.md#平台选择与显式选择)。

## 替换内置 kit 的单个能力

假设公司已有统一的 Cupertino 风格按钮，只想替换按钮，其他能力继续使用内置实现。直接继承 `CupertinoKit` 并覆写 `buttonBuilder`，其余能力与 `supports()` 自动继承：

```dart
import 'package:platform_kit/platform_kit.dart';

final class CompanyCupertinoKit extends CupertinoKit {
  const CompanyCupertinoKit();

  @override
  PlatformButtonBuilder get buttonBuilder =>
      const CompanyCupertinoButtonBuilder();
}

PlatformApp(
  kits: const [CompanyCupertinoKit(), MaterialKit()],
  home: const HomePage(),
);
```

`CompanyCupertinoButtonBuilder` 需要实现 `PlatformButtonBuilder` 的 `buildButton(BuildContext context, PlatformButtonSpec spec)`，内部可以使用任意公司组件或原生控件。页面与语义组件无需感知 kit 内部的替换。

约定：

1. **只覆写需要替换的 getter。** `appShell`、8 个控件 Builder getter、2 个弹层 Presenter getter 与 `hostWrappers` 都可按需覆盖；未覆写的能力保留基类实现。`capabilities` 会根据这些 getter 自动生成。
2. **继承或重写 `supports()`。** 子类默认继承父类的 `supports()`。例如 `ColorOsKit extends MaterialKit` 可以接收启用标志并覆写 `supports()`；也可以由应用通过 `resolve` 选择它。
3. **按需支持 `overrides`。** 自定义 Builder 可以从 `spec.overrides` 读取并应用自己的 Options，见下一节。第一方 kit 的每个 Builder / Presenter 都实现了这个约定。

每个第一方 kit 公开导出 10 个具体能力实现（8 个控件 Builder、2 个弹层 Presenter）、`*AppShell` 与 10 个具体 Options 类；聚合包也会重导出这些类型。`src/` 下的其他辅助类属于内部实现，不承诺稳定 API。

### 为自定义能力增加 Options

如果需要为第三方控件提供与第一方一致的局部定制，可以为它定义专用 Options，并在 Builder 中应用：

```dart
// 在第三方 kit 包中。
final class HarmonyButtonOptions extends PlatformButtonOptions {
  const HarmonyButtonOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformButtonSpec spec,
    Widget defaultButton,
  )? build;
}

final class HarmonyButtonBuilder implements PlatformButtonBuilder {
  const HarmonyButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    final HarmonyButtonOptions? options =
        findPlatformOptions<HarmonyButtonOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final Widget result = OhosButton(
      onPressed: spec.loading ? null : spec.onPressed,
      child: Text(spec.label),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
```

约定与第一方 kit 一致：

- 用 `findPlatformOptions<T>(spec.overrides)` 查找当前 kit 能识别的第一个 Options；无法识别的 Options 自然被忽略。
- 先应用 `transform`，再把变换后的 Spec 传给默认实现与 `build` / `present` 钩子。
- `build` 返回的 Widget 应保持控件原有的语义与交互；弹层 `present` 的返回类型必须是 `Future<T?>`。
- 如果自定义能力选择不支持 `overrides`，其他 kit 的 Options 不应导致错误；可以安全忽略 `spec.overrides`。

## 第三方示例：`platform_kit_harmony`

下面的 `harmony_ui` 片段用于说明第三方 kit 的接入方式；仓库不提供、维护或测试第一方 Harmony 实现，具体控件 API 以实际采用的第三方 UI 包版本为准。

### 包独立，只依赖 core 与自己的原生 UI

第三方包例如 `platform_kit_harmony` 依赖 `platform_kit_core` 与 `harmony_ui`，不依赖 `platform_kit` 或两个第一方适配包。这样使用方可以只带入需要的实现，core 也不需要认识 Harmony。

典型结构：

```text
platform_kit_harmony/
├─ pubspec.yaml
└─ lib/
   ├─ platform_kit_harmony.dart     # 导出 core 与本包的 kit / resolve 函数
   └─ src/
      ├─ harmony_kit.dart
      ├─ harmony_app_shell.dart
      ├─ harmony_host_theme.dart
      ├─ harmony_platform.dart
      ├─ harmony_options.dart
      └─ capabilities/              # 8 个 Builder + 2 个 Presenter
```

### 声明第三方 kit 与能力

第三方包可以继承 `PlatformKit`，设置可选的诊断 `id`（例如 `'ohos'`），并实现无参的 `supports()` 来识别 HarmonyOS。只需实现真正提供的能力 getter；缺少的能力在调用时会抛出 `PlatformCapabilityMissing`。

```dart
// 第三方包内示意。
import 'package:harmony_ui/harmony_ui.dart';
import 'package:platform_kit_core/kit.dart';

const harmonyKitId = 'ohos'; // 可选，仅用于诊断/配置。

final class HarmonyKit extends PlatformKit {
  const HarmonyKit() : super(id: harmonyKitId);

  @override
  bool supports() => isHarmonyDevice(); // 由第三方 Kit 包提供内部检测。

  @override
  PlatformAppShell get appShell => const HarmonyAppShell(); // 使用 PlatformApp 时需要。
  @override
  PlatformButtonBuilder get buttonBuilder => const HarmonyButtonBuilder();
  @override
  PlatformIconButtonBuilder get iconButtonBuilder =>
      const HarmonyIconButtonBuilder();
  @override
  PlatformTextFieldBuilder get textFieldBuilder =>
      const HarmonyTextFieldBuilder();
  @override
  PlatformSwitchBuilder get switchBuilder => const HarmonySwitchBuilder();
  @override
  PlatformSliderBuilder get sliderBuilder => const HarmonySliderBuilder();
  @override
  PlatformCheckboxBuilder get checkboxBuilder => const HarmonyCheckboxBuilder();
  @override
  PlatformAppBarBuilder get appBarBuilder => const HarmonyAppBarBuilder();
  @override
  PlatformActivityIndicatorBuilder get activityIndicatorBuilder =>
      const HarmonyActivityIndicatorBuilder();
  @override
  PlatformDialogPresenter get dialogPresenter => const HarmonyDialogPresenter();
  @override
  PlatformActionSheetPresenter get actionSheetPresenter =>
      const HarmonyActionSheetPresenter();
  @override
  List<PlatformHostWrapper> get hostWrappers =>
      const [HarmonyHostTheme()]; // 使用 PlatformHost 时安装原生 Provider。
}
```

要完整承接现有语义页面，一个 kit 通常需要覆写 8 个控件 Builder getter 与 2 个弹层 Presenter getter；`appShell` 用于 `PlatformApp`，`hostWrappers` 用于 Host 模式下安装第三方主题或状态 Provider。能力接口、Spec 与各类 Options 契约都从 `package:platform_kit_core/kit.dart` 导入。

识别 HarmonyOS 的方式由第三方包决定：可以像上面一样在 `supports()` 中完成检测，也可以提供一个无参解析函数，由应用通过 `resolve` 显式选择：

```dart
PlatformKit? resolveHarmony() {
  if (isHarmonyDevice()) {
    return const HarmonyKit();
  }
  return null;
}
```

如果使用解析函数，应用把 `const HarmonyKit()` 加入 `kits` 并传入 `resolve: resolveHarmony`；如果应用只面向 Harmony，也可以只传这一个 kit，由单 kit 规则选中。

### Host 模式的主题 Provider

如果 `harmony_ui` 的控件依赖普通 InheritedWidget 形式的 `OhosTheme`，可以把它做成 `PlatformHostWrapper`，由 `PlatformHost` 包在路由子树外：

```dart
final class HarmonyHostTheme implements PlatformHostWrapper {
  const HarmonyHostTheme();

  @override
  Widget wrapHost(BuildContext context, Widget child) {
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

`PlatformHost` 按 kit 的 `hostWrappers` 顺序依次应用 `PlatformHostWrapper.wrapHost`。宿主 App 仍然拥有自己的 `MaterialApp`、路由与主题。

### App 模式的壳能力

希望 `PlatformApp` 也能选择 Harmony 时，第三方 kit 需要实现 `PlatformAppShell`：

```dart
final class HarmonyAppShell implements PlatformAppShell {
  const HarmonyAppShell();

  @override
  Widget buildApp(BuildContext context, PlatformAppSpec spec) {
    // 按 spec.routerConfig 是否为空构建普通或 Router 模式的 App 壳；
    // 把 home、routes、title、本地化等共享字段传给该壳；
    // 在壳内安装 OhosTheme。
    throw UnimplementedError('由第三方适配包提供实现');
  }
}
```

只面向 Host 模式的第三方 kit 可以省略 `PlatformAppShell`。如果应用对这类 kit 使用 `PlatformApp`，会得到 `PlatformCapabilityMissing`，错误消息包含 kit 名称（可选 id 或类型名）与缺失能力类型，不会退回 Material 或 Cupertino。

## 新增自己的语义组件

只有当某个模式反复出现，并且能用一组语义在两套以上 kit 中一致表达时，才值得向 core 增加组件：

1. 在 core 定义 `PlatformAvatar`、`PlatformAvatarSpec` 与 `PlatformAvatarBuilder`，以及可选的 `PlatformAvatarOptions extends PlatformComponentOptions<PlatformAvatarSpec>`。
2. `PlatformAvatar.build` 从 `PlatformKitScope.of(context)` 取 kit 与能力；缺失时它自动抛 `PlatformCapabilityMissing`。
3. 在两个第一方 kit 中实现 Builder，查找并应用 `PlatformAvatarOptions`，并覆写各自 kit 的 `avatarBuilder` getter。
4. 在共享契约测试中加入两种 kit 下的语义、可访问性与 `overrides` 断言。
5. 判断这个组件是否真的适合跨 kit：只有单个 kit 能实现，或两端行为差异无法用同一组语义说明时，留在业务层或原生控件更合适。

第三方 kit 未实现某个新能力时，调用该语义组件会明确抛 `PlatformCapabilityMissing`，不会静默换成其他 kit。

## 语义组件与原生控件的边界

- **core 不依赖任何 PlatformKit UI 适配包**；除 Flutter SDK 外，它只依赖 `cupertino_ui`，用于 `PlatformAppBar` 实现 `ObstructingPreferredSizeWidget` 接口。
- **适配包不依赖聚合包**，两个第一方适配包互不依赖。
- **第三方 kit 只依赖 core 与自己的原生 UI 包**。
- 局部样式与行为优先用 `overrides`；需要统一替换能力时，继承第一方 kit 覆写对应能力 getter，或为全新平台实现 `PlatformKit`。
- 语义层覆盖高频共性，不镜像 Flutter 的全部原生参数。特殊页面可以在收敛的分支中使用原生组件。
