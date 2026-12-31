import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:material_ui/material_ui.dart' show ThemeData;
import 'package:platform_kit_core/kit.dart';

import 'capabilities/material_activity_indicator_builder.dart';
import 'capabilities/material_action_sheet_presenter.dart';
import 'capabilities/material_app_bar_builder.dart';
import 'capabilities/material_button_builder.dart';
import 'capabilities/material_checkbox_builder.dart';
import 'capabilities/material_dialog_presenter.dart';
import 'capabilities/material_icon_button_builder.dart';
import 'capabilities/material_slider_builder.dart';
import 'capabilities/material_switch_builder.dart';
import 'capabilities/material_text_field_builder.dart';
import 'material_app_shell.dart';

/// The first-party Material Design kit.
///
/// Subclass this kit and override the capability getters that need custom
/// implementations. Pass [theme] and [darkTheme] to theme the built-in
/// [MaterialAppShell].
class MaterialKit extends PlatformKit {
  const MaterialKit({
    super.id = PlatformKitIds.material,
    this.theme,
    this.darkTheme,
  });

  /// The light theme used by [appShell].
  final ThemeData? theme;

  /// The dark theme used by [appShell].
  final ThemeData? darkTheme;

  @override
  bool supports() {
    return switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.windows ||
      TargetPlatform.linux ||
      TargetPlatform.fuchsia => true,
      TargetPlatform.iOS || TargetPlatform.macOS => false,
    };
  }

  @override
  PlatformAppShell get appShell =>
      MaterialAppShell(theme: theme, darkTheme: darkTheme);

  @override
  PlatformButtonBuilder get buttonBuilder => const MaterialButtonBuilder();

  @override
  PlatformIconButtonBuilder get iconButtonBuilder =>
      const MaterialIconButtonBuilder();

  @override
  PlatformTextFieldBuilder get textFieldBuilder =>
      const MaterialTextFieldBuilder();

  @override
  PlatformSwitchBuilder get switchBuilder => const MaterialSwitchBuilder();

  @override
  PlatformSliderBuilder get sliderBuilder => const MaterialSliderBuilder();

  @override
  PlatformCheckboxBuilder get checkboxBuilder =>
      const MaterialCheckboxBuilder();

  @override
  PlatformAppBarBuilder get appBarBuilder => const MaterialAppBarBuilder();

  @override
  PlatformActivityIndicatorBuilder get activityIndicatorBuilder =>
      const MaterialActivityIndicatorBuilder();

  @override
  PlatformDialogPresenter get dialogPresenter =>
      const MaterialDialogPresenter();

  @override
  PlatformActionSheetPresenter get actionSheetPresenter =>
      const MaterialActionSheetPresenter();
}
