import 'package:flutter/widgets.dart';
import 'package:platform_kit_core/kit.dart';

/// Material options for [PlatformButton].
final class MaterialButtonOptions extends PlatformButtonOptions {
  const MaterialButtonOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformButtonSpec spec,
    Widget defaultButton,
  )?
  build;
}

/// Material options for [PlatformIconButton].
final class MaterialIconButtonOptions extends PlatformIconButtonOptions {
  const MaterialIconButtonOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformIconButtonSpec spec,
    Widget defaultButton,
  )?
  build;
}

/// Material options for [PlatformTextField].
final class MaterialTextFieldOptions extends PlatformTextFieldOptions {
  const MaterialTextFieldOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformTextFieldSpec spec,
    Widget defaultField,
  )?
  build;
}

/// Material options for [PlatformSwitch].
final class MaterialSwitchOptions extends PlatformSwitchOptions {
  const MaterialSwitchOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformSwitchSpec spec,
    Widget defaultSwitch,
  )?
  build;
}

/// Material options for [PlatformSlider].
final class MaterialSliderOptions extends PlatformSliderOptions {
  const MaterialSliderOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformSliderSpec spec,
    Widget defaultSlider,
  )?
  build;
}

/// Material options for [PlatformActivityIndicator].
final class MaterialActivityIndicatorOptions
    extends PlatformActivityIndicatorOptions {
  const MaterialActivityIndicatorOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
    Widget defaultIndicator,
  )?
  build;
}

/// Material options for [PlatformAppBar].
final class MaterialAppBarOptions extends PlatformAppBarOptions {
  const MaterialAppBarOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformAppBarSpec spec,
    Widget defaultAppBar,
  )?
  build;
}

/// Material options for [PlatformCheckbox].
final class MaterialCheckboxOptions extends PlatformCheckboxOptions {
  const MaterialCheckboxOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformCheckboxSpec spec,
    Widget defaultCheckbox,
  )?
  build;
}

/// Material options for [showPlatformDialog].
final class MaterialDialogOptions<T> extends PlatformDialogOptions<T> {
  const MaterialDialogOptions({super.transform, this.present});

  final Future<T?> Function(BuildContext context, PlatformDialogSpec<T> spec)?
  present;
}

/// Material options for [showPlatformActionSheet].
final class MaterialActionSheetOptions<T>
    extends PlatformActionSheetOptions<T> {
  const MaterialActionSheetOptions({super.transform, this.present});

  final Future<T?> Function(
    BuildContext context,
    PlatformActionSheetSpec<T> spec,
  )?
  present;
}
