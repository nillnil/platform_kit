import '../kit/platform_capabilities.dart';

/// Per-component customization contract shared by every kit.
///
/// A kit reads its own concrete options from a widget's `overrides` list. The
/// core package never imports Material or Cupertino, so a new kit can add its
/// own options class without changing the semantic widget or this base class.
abstract class PlatformComponentOptions<S> {
  const PlatformComponentOptions({this.transform});

  /// Rewrites the semantic spec before the kit resolves and renders it.
  final S Function(S spec)? transform;
}

/// Finds the first override assignable to [T], matching the documented order.
T? findPlatformOptions<T>(Iterable<Object> overrides) {
  for (final Object option in overrides) {
    if (option is T) {
      return option as T;
    }
  }
  return null;
}

/// Core options contract for [PlatformButton].
abstract class PlatformButtonOptions
    extends PlatformComponentOptions<PlatformButtonSpec> {
  const PlatformButtonOptions({super.transform});
}

/// Core options contract for [PlatformIconButton].
abstract class PlatformIconButtonOptions
    extends PlatformComponentOptions<PlatformIconButtonSpec> {
  const PlatformIconButtonOptions({super.transform});
}

/// Core options contract for [PlatformTextField].
abstract class PlatformTextFieldOptions
    extends PlatformComponentOptions<PlatformTextFieldSpec> {
  const PlatformTextFieldOptions({super.transform});
}

/// Core options contract for [PlatformSwitch].
abstract class PlatformSwitchOptions
    extends PlatformComponentOptions<PlatformSwitchSpec> {
  const PlatformSwitchOptions({super.transform});
}

/// Core options contract for [PlatformSlider].
abstract class PlatformSliderOptions
    extends PlatformComponentOptions<PlatformSliderSpec> {
  const PlatformSliderOptions({super.transform});
}

/// Core options contract for [PlatformActivityIndicator].
abstract class PlatformActivityIndicatorOptions
    extends PlatformComponentOptions<PlatformActivityIndicatorSpec> {
  const PlatformActivityIndicatorOptions({super.transform});
}

/// Core options contract for [PlatformAppBar].
abstract class PlatformAppBarOptions
    extends PlatformComponentOptions<PlatformAppBarSpec> {
  const PlatformAppBarOptions({super.transform});
}

/// Core options contract for [PlatformCheckbox].
abstract class PlatformCheckboxOptions
    extends PlatformComponentOptions<PlatformCheckboxSpec> {
  const PlatformCheckboxOptions({super.transform});
}

/// Core options contract for [showPlatformDialog].
abstract class PlatformDialogOptions<T>
    extends PlatformComponentOptions<PlatformDialogSpec<T>> {
  const PlatformDialogOptions({super.transform});
}

/// Core options contract for [showPlatformActionSheet].
abstract class PlatformActionSheetOptions<T>
    extends PlatformComponentOptions<PlatformActionSheetSpec<T>> {
  const PlatformActionSheetOptions({super.transform});
}
