import 'package:flutter/widgets.dart';
import 'package:platform_kit_core/kit.dart';

/// Cupertino options for [PlatformButton].
final class CupertinoButtonOptions extends PlatformButtonOptions {
  const CupertinoButtonOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformButtonSpec spec,
    Widget defaultButton,
  )?
  build;
}

/// Cupertino options for [PlatformIconButton].
final class CupertinoIconButtonOptions extends PlatformIconButtonOptions {
  const CupertinoIconButtonOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformIconButtonSpec spec,
    Widget defaultButton,
  )?
  build;
}

/// Cupertino options for [PlatformTextField].
final class CupertinoTextFieldOptions extends PlatformTextFieldOptions {
  const CupertinoTextFieldOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformTextFieldSpec spec,
    Widget defaultField,
  )?
  build;
}

/// Cupertino options for [PlatformSwitch].
final class CupertinoSwitchOptions extends PlatformSwitchOptions {
  const CupertinoSwitchOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformSwitchSpec spec,
    Widget defaultSwitch,
  )?
  build;
}

/// Cupertino options for [PlatformSlider].
final class CupertinoSliderOptions extends PlatformSliderOptions {
  const CupertinoSliderOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformSliderSpec spec,
    Widget defaultSlider,
  )?
  build;
}

/// Cupertino options for [PlatformActivityIndicator].
final class CupertinoActivityIndicatorOptions
    extends PlatformActivityIndicatorOptions {
  const CupertinoActivityIndicatorOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
    Widget defaultIndicator,
  )?
  build;
}

/// Cupertino options for [PlatformAppBar].
final class CupertinoAppBarOptions extends PlatformAppBarOptions {
  const CupertinoAppBarOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformAppBarSpec spec,
    Widget defaultAppBar,
  )?
  build;
}

/// Cupertino options for [PlatformCheckbox].
final class CupertinoCheckboxOptions extends PlatformCheckboxOptions {
  const CupertinoCheckboxOptions({super.transform, this.build});

  final Widget Function(
    BuildContext context,
    PlatformCheckboxSpec spec,
    Widget defaultCheckbox,
  )?
  build;
}

/// Cupertino options for [showPlatformDialog].
final class CupertinoDialogOptions<T> extends PlatformDialogOptions<T> {
  const CupertinoDialogOptions({super.transform, this.present});

  final Future<T?> Function(BuildContext context, PlatformDialogSpec<T> spec)?
  present;
}

/// Cupertino options for [showPlatformActionSheet].
final class CupertinoActionSheetOptions<T>
    extends PlatformActionSheetOptions<T> {
  const CupertinoActionSheetOptions({super.transform, this.present});

  final Future<T?> Function(
    BuildContext context,
    PlatformActionSheetSpec<T> spec,
  )?
  present;
}
