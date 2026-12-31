# 自定义与第三方 Kit

PlatformKit 的扩展分三层，按影响范围选择：

| 需要改变什么 | 使用方式 |
|---|---|
| 个别调用点的文案、参数或外观 | 传入 `overrides`，见[overrides 定制单个组件](components.md#overrides-定制单个组件) |
| 整个应用统一替换某个控件、弹层或 App 壳 | 组装自己的 `PlatformKit`，替换对应能力，见下文“替换单个能力” |
| 接入全新的平台（例如 HarmonyOS） | 编写只依赖 core 的第三方 kit 包 |

## 改变平台归属

core 的预设是：iOS / macOS → Cupertino；Android / Windows / Linux / Fuchsia → Material；Web 跟随浏览器宿主系统。`resolve` 与 `fallback` 用来处理例外：

```dart
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:platform_kit/platform_kit.dart';

const material = MaterialKit();
const cupertino = CupertinoKit();

PlatformApp(
  kits: const [material, cupertino],
  resolve: (env) {
    if (env.isWeb) {
      return cupertino; // 例如希望 Web 统一使用 Cupertino 风格。
    }
    if (env.platform == TargetPlatform.macOS) {
      return material; // 例如 macOS 上希望保持 Material。
    }
    return null; // 其他环境交回 core 预设。
  },
  home: const HomePage(),
);
```

- `resolve` 返回非空 kit 时直接使用；返回 `null` 才继续走预设。
- 预设未命中时使用 `fallback`，再否则使用唯一的 kit；都处理不了时抛 `StateError`，并在消息中说明候选 kit 与解析到的环境。
- iOS / macOS 默认用 Cupertino、Android 等默认用 Material，通常不需要配置 `resolve`。
- Web 没有独立的 `TargetPlatform` 枚举值；`env.isWeb` 可作为自定义规则的标记。

完整选择顺序见[App 与 Host 入口](app-and-host.md)。

## 替换内置 kit 的单个能力

假设公司已有统一的 Cupertino 风格按钮，只想替换按钮，其他能力继续使用内置实现。可以组装一个沿用 `cupertino` id 的 `PlatformKit`，让平台预设继续命中它：

```dart
import 'package:platform_kit_core/kit.dart';
import 'package:platform_kit/platform_kit.dart';

PlatformKit buildCompanyCupertinoKit() {
  final base = const CupertinoKit();
  return PlatformKit(
    id: base.id, // PlatformKitId.cupertino。
    capabilities: [
      ...base.capabilities.where((c) => c is! PlatformButtonBuilder),
      const CompanyCupertinoButtonBuilder(),
    ],
  );
}

PlatformApp(
  kits: [buildCompanyCupertinoKit(), const MaterialKit()],
  home: const HomePage(),
);
```

`CompanyCupertinoButtonBuilder` 需要实现 `PlatformButtonBuilder` 的 `buildButton(BuildContext context, PlatformButtonSpec spec)`，内部可以使用任意公司组件或原生控件。页面与语义组件不感知这次替换。

约定：

1. **同一个 `PlatformKitId` 在 `kits` 中最多出现一次。** 重复 id 会抛 `ArgumentError`。上面的写法是替换能力列表，不是把新 kit 追加到 `CupertinoKit()` 后面。
2. **保留其余能力。** 上面的列表保留了 `CupertinoAppShell`、其他控件 Builder 与弹层 Presenter，因此 `PlatformApp` 与 `PlatformHost` 都能继续使用这个 kit。完全自定义拼装的 kit 如果要用 `PlatformApp`，需要提供 `PlatformAppShell`；Host 模式则可以不带 App 壳。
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

core 只内置 `material`、`cupertino` 两个预设 id。第三方包可以声明自己的 id（例如 `ohos`），再通过 `resolve` 显式选中；也可以复用内置 id，并承担该 id 在所有平台上的预设行为。

```dart
// 第三方包内示意。
import 'package:flutter/widgets.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:platform_kit_core/kit.dart';

const harmonyKitId = PlatformKitId('ohos');

final class HarmonyKit extends PlatformKit {
  const HarmonyKit()
      : super(
          id: harmonyKitId,
          capabilities: const [
            HarmonyAppShell(),           // 使用 PlatformApp 时需要。
            HarmonyHostTheme(),          // 使用 PlatformHost 时安装原生 Provider。
            HarmonyButtonBuilder(),
            HarmonyIconButtonBuilder(),
            HarmonyTextFieldBuilder(),
            HarmonySwitchBuilder(),
            HarmonySliderBuilder(),
            HarmonyCheckboxBuilder(),
            HarmonyActivityIndicatorBuilder(),
            HarmonyAppBarBuilder(),
            HarmonyDialogPresenter(),
            HarmonyActionSheetPresenter(),
          ],
        );
}
```

要完整承接现有语义页面，一个 kit 通常需要提供 8 个控件 Builder 与 2 个弹层 Presenter；`AppShell` 用于 `PlatformApp`，`HostWrapper` 用于 Host 模式下安装第三方主题或状态 Provider。能力接口和 Spec 都从 `package:platform_kit_core/kit.dart` 导入。

第三方包可以提供解析函数。如何识别 HarmonyOS 由它自己决定：

```dart
PlatformKit? resolveHarmony(PlatformEnvironment env) {
  if (isHarmonyEnvironment(env)) {
    return const HarmonyKit();
  }
  return null;
}
```

使用方把 `const HarmonyKit()` 加入 `kits`，并传入 `resolve: resolveHarmony`；如果应用只面向 Harmony，也可以只传这一个 kit，由单 kit 规则选中。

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

`PlatformHost` 按 kit 的 `capabilities` 顺序依次应用 `PlatformHostWrapper.wrapHost`。宿主 App 仍然拥有自己的 `MaterialApp`、路由与主题。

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

只面向 Host 模式的第三方 kit 可以省略 `PlatformAppShell`。如果应用对这类 kit 使用 `PlatformApp`，会得到 `PlatformCapabilityMissing`，错误消息包含 kit id 与缺失能力类型，不会退回 Material 或 Cupertino。

## 新增自己的语义组件

只有当某个模式反复出现，并且能用一组语义在两套以上 kit 中一致表达时，才值得向 core 增加组件：

1. 在 core 定义 `PlatformAvatar`、`PlatformAvatarSpec` 与 `PlatformAvatarBuilder`，以及可选的 `PlatformAvatarOptions extends PlatformComponentOptions<PlatformAvatarSpec>`。
2. `PlatformAvatar.build` 从 `PlatformKitScope.of(context)` 取 kit 与能力；缺失时它自动抛 `PlatformCapabilityMissing`。
3. 在两个第一方 kit 中实现 Builder，查找并应用 `PlatformAvatarOptions`，再把 Builder 加入各自 kit 的 `capabilities`。
4. 在共享契约测试中加入两种环境下的语义、可访问性与 `overrides` 断言。
5. 判断这个组件是否真的适合跨 kit：只有单个 kit 能实现，或两端行为差异无法用同一组语义说明时，留在业务层或原生控件更合适。

第三方 kit 未实现某个新能力时，调用该语义组件会明确抛 `PlatformCapabilityMissing`，不会静默换成其他 kit。

## 语义组件与原生控件的边界

- **core 不依赖任何 UI 适配包**，只依赖 Flutter SDK。
- **适配包不依赖聚合包**，两个第一方适配包互不依赖。
- **第三方 kit 只依赖 core 与自己的原生 UI 包**。
- 局部样式与行为优先用 `overrides`；需要统一替换能力时才组装自定义 kit。
- 语义层覆盖高频共性，不镜像 Flutter 的全部原生参数。特殊页面可以在收敛的分支中使用原生组件。
