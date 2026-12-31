import 'platform_capabilities.dart';

/// Well-known identifiers for the first-party kits.
///
/// Identifiers are optional strings used for diagnostics or persisted
/// configuration. Kit selection is based on [PlatformKit.supports] and an
/// explicit resolver, never on these values.
abstract final class PlatformKitIds {
  static const String material = 'material';
  static const String cupertino = 'cupertino';
}

/// A base class for platform kits.
///
/// Subclasses inherit a complete set of optional capability getters and only
/// override the implementations they want to customize. Every subclass must
/// implement [supports] to opt in to automatic kit selection.
abstract class PlatformKit {
  const PlatformKit({this.id});

  /// An optional identifier used for diagnostics or persisted configuration.
  ///
  /// Resolution never matches on this value. Use [supports] for automatic
  /// selection and a resolver for explicit or environment-specific choices.
  final String? id;

  /// Whether this kit should be selected for the current runtime.
  ///
  /// Each kit decides for itself, using the current platform, vendor or ROM
  /// configuration, feature switches, or any other application rule. Resolvers
  /// run before these checks; the first kit returning `true` wins.
  bool supports();

  /// The application shell used by [PlatformApp].
  PlatformAppShell? get appShell => null;

  /// The button builder used by [PlatformButton].
  PlatformButtonBuilder? get buttonBuilder => null;

  /// The icon button builder used by [PlatformIconButton].
  PlatformIconButtonBuilder? get iconButtonBuilder => null;

  /// The text field builder used by [PlatformTextField].
  PlatformTextFieldBuilder? get textFieldBuilder => null;

  /// The switch builder used by [PlatformSwitch].
  PlatformSwitchBuilder? get switchBuilder => null;

  /// The slider builder used by [PlatformSlider].
  PlatformSliderBuilder? get sliderBuilder => null;

  /// The checkbox builder used by [PlatformCheckbox].
  PlatformCheckboxBuilder? get checkboxBuilder => null;

  /// The app bar builder used by [PlatformAppBar].
  PlatformAppBarBuilder? get appBarBuilder => null;

  /// The activity indicator builder used by [PlatformActivityIndicator].
  PlatformActivityIndicatorBuilder? get activityIndicatorBuilder => null;

  /// The dialog presenter used by [showPlatformDialog].
  PlatformDialogPresenter? get dialogPresenter => null;

  /// The action sheet presenter used by [showPlatformActionSheet].
  PlatformActionSheetPresenter? get actionSheetPresenter => null;

  /// Host integrations applied by [PlatformHost].
  ///
  /// Multiple wrappers are applied in list order.
  List<PlatformHostWrapper> get hostWrappers => const <PlatformHostWrapper>[];

  /// All non-null capabilities exposed by this kit, in getter order.
  List<Object> get capabilities {
    final PlatformAppShell? shell = appShell;
    final PlatformButtonBuilder? button = buttonBuilder;
    final PlatformIconButtonBuilder? iconButton = iconButtonBuilder;
    final PlatformTextFieldBuilder? textField = textFieldBuilder;
    final PlatformSwitchBuilder? switchControl = switchBuilder;
    final PlatformSliderBuilder? slider = sliderBuilder;
    final PlatformCheckboxBuilder? checkbox = checkboxBuilder;
    final PlatformAppBarBuilder? appBar = appBarBuilder;
    final PlatformActivityIndicatorBuilder? indicator =
        activityIndicatorBuilder;
    final PlatformDialogPresenter? dialog = dialogPresenter;
    final PlatformActionSheetPresenter? actionSheet = actionSheetPresenter;
    return <Object>[
      if (shell != null) shell,
      if (button != null) button,
      if (iconButton != null) iconButton,
      if (textField != null) textField,
      if (switchControl != null) switchControl,
      if (slider != null) slider,
      if (checkbox != null) checkbox,
      if (appBar != null) appBar,
      if (indicator != null) indicator,
      if (dialog != null) dialog,
      if (actionSheet != null) actionSheet,
      ...hostWrappers,
    ];
  }

  /// A readable kit name for diagnostics and error messages.
  String get diagnosticName {
    final String? kitId = id;
    if (kitId == null || kitId.isEmpty) {
      return runtimeType.toString();
    }
    return kitId;
  }

  /// Returns the first capability assignable to [T], or null when absent.
  T? capability<T extends Object>() {
    for (final Object candidate in capabilities) {
      if (candidate is T) {
        return candidate;
      }
    }
    return null;
  }
}

/// Thrown when the selected kit does not implement a required capability.
final class PlatformCapabilityMissing extends Error {
  PlatformCapabilityMissing(this.kit, this.capabilityType);

  final PlatformKit kit;
  final Type capabilityType;

  @override
  String toString() {
    if (capabilityType == PlatformAppShell) {
      return 'PlatformCapabilityMissing: kit "${kit.diagnosticName}" 没有提供能力 '
          '$capabilityType。请在自定义 kit 中实现 PlatformAppShell，'
          '或改用 PlatformHost。';
    }
    return 'PlatformCapabilityMissing: kit "${kit.diagnosticName}" 没有提供能力 '
        '$capabilityType。请换用完整的 kit，或在自定义 kit 中实现该能力。';
  }
}
