import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:platform_kit_core/kit.dart';

import 'capabilities/cupertino_action_sheet_presenter.dart';
import 'capabilities/cupertino_activity_indicator_builder.dart';
import 'capabilities/cupertino_app_bar_builder.dart';
import 'capabilities/cupertino_button_builder.dart';
import 'capabilities/cupertino_checkbox_builder.dart';
import 'capabilities/cupertino_dialog_presenter.dart';
import 'capabilities/cupertino_icon_button_builder.dart';
import 'capabilities/cupertino_slider_builder.dart';
import 'capabilities/cupertino_switch_builder.dart';
import 'capabilities/cupertino_text_field_builder.dart';
import 'cupertino_app_shell.dart';

/// The first-party Cupertino kit.
///
/// Subclass this kit and override the capability getters that need custom
/// implementations. Pass [theme] to theme the built-in [CupertinoAppShell].
class CupertinoKit extends PlatformKit {
  const CupertinoKit({super.id = PlatformKitIds.cupertino, this.theme});

  /// The theme used by [appShell].
  final CupertinoThemeData? theme;

  @override
  bool supports() {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      TargetPlatform.android ||
      TargetPlatform.windows ||
      TargetPlatform.linux ||
      TargetPlatform.fuchsia => false,
    };
  }

  @override
  PlatformAppShell get appShell => CupertinoAppShell(theme: theme);

  @override
  PlatformButtonBuilder get buttonBuilder => const CupertinoButtonBuilder();

  @override
  PlatformIconButtonBuilder get iconButtonBuilder =>
      const CupertinoIconButtonBuilder();

  @override
  PlatformTextFieldBuilder get textFieldBuilder =>
      const CupertinoTextFieldBuilder();

  @override
  PlatformSwitchBuilder get switchBuilder => const CupertinoSwitchBuilder();

  @override
  PlatformSliderBuilder get sliderBuilder => const CupertinoSliderBuilder();

  @override
  PlatformCheckboxBuilder get checkboxBuilder =>
      const CupertinoCheckboxBuilder();

  @override
  PlatformAppBarBuilder get appBarBuilder => const CupertinoAppBarBuilder();

  @override
  PlatformActivityIndicatorBuilder get activityIndicatorBuilder =>
      const CupertinoActivityIndicatorBuilder();

  @override
  PlatformDialogPresenter get dialogPresenter =>
      const CupertinoDialogPresenter();

  @override
  PlatformActionSheetPresenter get actionSheetPresenter =>
      const CupertinoActionSheetPresenter();
}
