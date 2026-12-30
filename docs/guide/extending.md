# 自定义与第三方 Kit

> **状态：** core 的扩展契约（`PlatformKit`、能力接口、`resolve` / `fallback`、`PlatformHostWrapper`、`PlatformAppShell`）已在 v0.1.0 实现，替换内置 kit 的单个能力、解析覆盖、缺失能力等路径有共享测试覆盖。下文 `harmony_ui` 相关片段是第三方接入示意，**未编译、不在仓库交付或测试范围内**；仓库内没有 Harmony 适配包。

PlatformKit 的扩展性集中在三个边界：**平台归属可覆盖、单个组件能力可替换、第三方 kit 只依赖 core 契约**。改动都在装配层或 kit 层完成，语义组件、业务页面不跟着写条件分支。

## 改变平台归属

core 的预设是：iOS / macOS → Cupertino；Android / Windows / Linux / Fuchsia → Material；Web 跟随浏览器宿主 OS。`resolve` 与 `fallback` 会覆盖它：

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

要点：

- `resolve` 返回值非空时直接使用，不再查预设；返回 `null` 才继续走预设。
- `fallback` 是预设未命中时使用的 kit；随后才是“只有一个 kit 就用它”的规则。如果都处理不了，会抛带诊断信息的 `StateError`。
- iOS / macOS 默认用 Cupertino、Android 等默认用 Material，不需要写这些判断；`resolve` 只用于**例外**，不是每个应用都必须配置。
- Web 没有独立的 `TargetPlatform` 枚举值，`env.isWeb` 只作为可供自定义规则使用的标记。

## 替换内置 kit 的单个组件

假设公司已经有一套统一的 Cupertino 风格按钮，只想替换按钮，开关、输入框等继续用内置实现。做法是把新的 `PlatformKit` 组装出来，沿用 `cupertino` 这个 id——这样 iOS / macOS 的预设仍会命中它：

```dart
import 'package:platform_kit_core/kit.dart';
import 'package:platform_kit/platform_kit.dart';

PlatformKit buildCompanyCupertinoKit() {
  final base = const CupertinoKit();
  return PlatformKit(
    id: base.id, // PlatformKitId.cupertino：继续被预设命中。
    capabilities: [
      // 去掉内置按钮能力，换成公司的实现；其余能力原样保留。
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

上面的 `CompanyCupertinoButtonBuilder` 是假设的业务实现，这里只展示组合方式；实际替换时需实现 `PlatformButtonBuilder` 的 `buildButton(context, spec)`。

内置的 8 个具体能力实现（每个 kit 6 个 Builder 与 2 个 Presenter）从对应 kit 入口和 `package:platform_kit/platform_kit.dart` 公开导出，均为 `final`，可以直接实例化、包装到新 kit 或单独调用；`src/` 下的其他辅助类仍属于内部实现，不承诺稳定 API。

三点约定：

1. **不要同时保留原 kit 与同 id 的新 kit。** `kits` 里每个 `PlatformKitId` 最多出现一次，重复 id 会抛 `ArgumentError`。上面是“替换列表”，不是把新 kit 追加到包含 `CupertinoKit()` 的列表后面。
2. **自定义 Builder 仍要实现 core 的契约。** `CompanyCupertinoButtonBuilder` 实现 `PlatformButtonBuilder`（签名见设计基线 §7），内部可以使用任意公司组件或原生控件；页面和语义组件不感知这次替换。
3. **保留其他能力，包括 `CupertinoAppShell`。** 因为只过滤了按钮能力，`PlatformApp` 仍能用这个 kit 构建 `CupertinoApp`。如果是完全自定义拼装的 kit，想用 `PlatformApp` 就需要自己补上 `AppShell` 能力。

如果只想给个别页面换按钮，不需要组装新 kit；直接在那个页面用原生按钮或公司组件即可（见下文“逃生口”）。

## 第三方示例：`platform_kit_harmony`（非交付）

下面用 `harmony_ui` 举例说明第三方 kit 如何接入，**本仓库不提供、不维护、不测试第一方 Harmony 实现**。示例依据 `harmony_ui` 0.6.5 的公开 API（`OhosTheme`、`OhosThemeData`）编写，属于设计示意，不是可运行代码；实际适配包需要跟随该库版本验证。

### 包独立，只依赖 core 与自己的原生 UI

第三方包例如 `platform_kit_harmony`：依赖 `platform_kit_core` 与 `harmony_ui`，**不依赖** `platform_kit`、`platform_kit_material` 或 `platform_kit_cupertino`。这样它不需要带入不使用的第一方实现，core 也不需要反向认识 Harmony。

典型结构（示意）：

```text
platform_kit_harmony/
├─ pubspec.yaml
└─ lib/
   ├─ platform_kit_harmony.dart     # export core + HarmonyKit + resolveHarmony
   └─ src/
      ├─ harmony_kit.dart
      ├─ harmony_app_shell.dart
      ├─ harmony_host_theme.dart
      ├─ harmony_platform.dart
      └─ capabilities/              # 6 个 Builder + 2 个 Presenter 实现
```

### 声明自己的 kit id 与能力

core 只内置 `material`、`cupertino` 两个预设 id；`ohos` 由第三方包声明，所以默认需要通过 `resolve` 显式选中（或复用内置 id 并承担对应预设责任）：

```dart
// 第三方包：lib/src/harmony_kit.dart（示意，未编译）
import 'package:flutter/widgets.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:platform_kit_core/kit.dart';

const harmonyKitId = PlatformKitId('ohos');

final class HarmonyKit extends PlatformKit {
  const HarmonyKit()
      : super(
          id: harmonyKitId,
          capabilities: const [
            HarmonyAppShell(),        // 用 PlatformApp 时需要
            HarmonyHostTheme(),       // 用 PlatformHost 时需要原生 Provider 包装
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

能力实现与第一方 kit 同构。比如按钮 Builder 只是把 `PlatformButtonSpec` 映射到 `OhosButton`：

```dart
// 示意：具体用哪个控件、如何映射变体，由第三方适配包决定。
final class HarmonyButtonBuilder implements PlatformButtonBuilder {
  const HarmonyButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    return OhosButton(
      onPressed: spec.onPressed,
      child: Text(spec.label),
    );
  }
}
```

第三方包再提供一个解析函数；怎么识别 HarmonyOS 由它自己决定（Flutter 的 Harmony 分支、设备信息或宿主显式标记等）。core 只约定 `resolve(PlatformEnvironment)` 的签名，`PlatformEnvironment` 只含 `platform` 与 `isWeb`：

```dart
// 第三方包：lib/src/harmony_platform.dart（示意）
PlatformKit? resolveHarmony(PlatformEnvironment env) {
  if (isHarmonyEnvironment(env)) return const HarmonyKit();
  return null;
}
```

其中 `isHarmonyEnvironment` 是适配包自己的检测逻辑。使用方在入口里把 `const HarmonyKit()` 加入 `kits`，并传入 `resolve: resolveHarmony`；如果想在所有平台都用 Harmony，也可以只传一个 Harmony kit，此时单 kit 规则会选中它。

### Host 模式的 Provider 包装

`harmony_ui` 的控件依赖 `OhosTheme` 提供的设计 token，但 `OhosTheme` 是普通 InheritedWidget，可以放在任意子树中，不需要包在真正的 App 壳之外。因此把它做成 `PlatformHostWrapper` 能力，由 `PlatformHost` 包在 Navigator 外：

```dart
// 示意：第一版跟随系统亮暗；实际适配包可按应用的 ThemeMode 选择主题。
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

这样已有的 `MaterialApp` 不需要把主题或本地化交给 Harmony 适配包，`PlatformHost` 会自动应用 provider。当前实现按 kit 的 `capabilities` 声明顺序调用 `PlatformHostWrapper.wrapHost`，多个包装能力会依次包裹路由子树。

### App 模式的壳能力

如果希望 `PlatformApp` 也能选择 Harmony，第三方 kit 需要实现 `PlatformAppShell`：

```dart
// 签名示意，未实现。
final class HarmonyAppShell implements PlatformAppShell {
  const HarmonyAppShell();

  @override
  Widget buildApp(BuildContext context, PlatformAppSpec spec) {
    // 1. 按 spec.routerConfig 是否为空，构建普通或 Router 模式的 App 壳；
    // 2. 把 spec 的 home、routes、title、本地化等共享字段传给该壳；
    // 3. 在壳内部安装 OhosTheme（按亮暗或自己维护的选项选择 OhosThemeData）。
    throw UnimplementedError('由第三方适配包实现');
  }
}
```

如果第三方 kit 只面向 Host 模式，可以省略 `PlatformAppShell`；应用误用 `PlatformApp` 时会得到 `PlatformCapabilityMissing`，错误会指出 kit id 与缺失的能力类型，而不会静默退回 Material 或 Cupertino。

> 说明：以上 Harmony 片段中的 `OhosTheme`、`OhosThemeData`、`OhosButton` 来自第三方 `harmony_ui` 的公开 API，示例并未经过本设计文档的编译验证。`harmony_ui` 的版本变化由实际适配包跟进；core 不为它增加任何特殊类型。

## 新增自己的语义组件

如果业务里反复出现某个模式（例如头像），并且确定要跨 kit 表达，才值得往 core 添加语义。步骤固定：

1. 在 core 定义 `PlatformAvatar`、`PlatformAvatarSpec`（如 `image`、`initials`、`size`）与能力契约 `PlatformAvatarBuilder`。
2. `PlatformAvatar.build` 只做三件事：取当前 kit → 取 `PlatformAvatarBuilder` 能力 → 缺失时抛 `PlatformCapabilityMissing`，否则调用 `buildAvatar(context, spec)`。
3. 在 `platform_kit_material`、`platform_kit_cupertino` 分别实现能力并加入各自 kit 的 capabilities。
4. 在共享契约测试中加入该控件在两种环境下的语义断言。
5. 发版前评估：这是不是应该留在业务里？如果只有一个 kit 能实现，或两个 kit 的行为差异无法用同一组语义说清楚，就不要放进 core。

第三方 kit 可以按需实现新契约；在实现之前，调用该语义组件会明确报错，而不会悄悄换成 Material 或 Cupertino 控件。

## 逃生口与边界

同一个页面可以同时使用语义组件与原生控件：

```dart
Column(
  children: [
    PlatformButton(label: '保存', onPressed: save),
    // 需求必须使用 Material 三段式按钮或 Cupertino 原生搜索栏时，直接使用原生控件。
    SegmentedButton<String>(/* ... */),
    CupertinoSearchTextField(/* ... */),
  ],
);
```

如果某个页面确实需要按平台选择原生控件，在该页面内显式判断是允许的；把这类分支收敛在少数页面，不要让它们扩散到公共业务层。边界是：

- **core 不依赖任何 UI 套件**（包括 Material / Cupertino 的适配实现与第三方 UI 包）；
- **kit 不反向依赖聚合包**；
- **语义层不追求统一 Flutter 全部原生能力**，只覆盖高频、跨 kit 能达成一致的共性。
