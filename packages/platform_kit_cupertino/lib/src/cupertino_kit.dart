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
class CupertinoKit extends PlatformKit {
  const CupertinoKit()
    : super(
        id: PlatformKitId.cupertino,
        capabilities: const <Object>[
          CupertinoAppShell(),
          CupertinoButtonBuilder(),
          CupertinoIconButtonBuilder(),
          CupertinoTextFieldBuilder(),
          CupertinoSwitchBuilder(),
          CupertinoSliderBuilder(),
          CupertinoActivityIndicatorBuilder(),
          CupertinoDialogPresenter(),
          CupertinoActionSheetPresenter(),
          CupertinoAppBarBuilder(),
          CupertinoCheckboxBuilder(),
        ],
      );
}
