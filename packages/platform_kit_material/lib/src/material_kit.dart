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
class MaterialKit extends PlatformKit {
  const MaterialKit()
    : super(
        id: PlatformKitId.material,
        capabilities: const <Object>[
          MaterialAppShell(),
          MaterialButtonBuilder(),
          MaterialIconButtonBuilder(),
          MaterialTextFieldBuilder(),
          MaterialSwitchBuilder(),
          MaterialSliderBuilder(),
          MaterialActivityIndicatorBuilder(),
          MaterialDialogPresenter(),
          MaterialActionSheetPresenter(),
          MaterialAppBarBuilder(),
          MaterialCheckboxBuilder(),
        ],
      );
}
