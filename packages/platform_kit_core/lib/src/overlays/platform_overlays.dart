import 'package:flutter/widgets.dart';

import '../foundation/platform_types.dart';
import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// Shows a native dialog using the active kit's [PlatformDialogPresenter].
///
/// [actions] must not be empty. Selecting an enabled action completes the
/// future with its value; barriers and the system back gesture complete with
/// null only when [barrierDismissible] is true.
Future<T?> showPlatformDialog<T>({
  required BuildContext context,
  required String title,
  String? message,
  required List<PlatformAction<T>> actions,
  bool barrierDismissible = true,
  List<Object> overrides = const <Object>[],
}) {
  if (actions.isEmpty) {
    throw ArgumentError.value(
      actions,
      'actions',
      'showPlatformDialog 至少需要一个 PlatformAction',
    );
  }
  final PlatformKit kit = PlatformKitScope.of(context);
  final PlatformDialogPresenter? presenter = kit
      .capability<PlatformDialogPresenter>();
  if (presenter == null) {
    throw PlatformCapabilityMissing(kit.id, PlatformDialogPresenter);
  }
  return presenter.presentDialog<T>(
    context,
    PlatformDialogSpec<T>(
      title: title,
      message: message,
      actions: actions,
      barrierDismissible: barrierDismissible,
      overrides: overrides,
    ),
  );
}

/// Shows a native action sheet using the active kit's presenter.
///
/// [actions] must not be empty. Selecting an enabled action completes the
/// future with its value; barriers and the system back gesture complete with
/// null only when [barrierDismissible] is true.
Future<T?> showPlatformActionSheet<T>({
  required BuildContext context,
  String? title,
  String? message,
  required List<PlatformAction<T>> actions,
  bool barrierDismissible = true,
  List<Object> overrides = const <Object>[],
}) {
  if (actions.isEmpty) {
    throw ArgumentError.value(
      actions,
      'actions',
      'showPlatformActionSheet 至少需要一个 PlatformAction',
    );
  }
  final PlatformKit kit = PlatformKitScope.of(context);
  final PlatformActionSheetPresenter? presenter = kit
      .capability<PlatformActionSheetPresenter>();
  if (presenter == null) {
    throw PlatformCapabilityMissing(kit.id, PlatformActionSheetPresenter);
  }
  return presenter.presentActionSheet<T>(
    context,
    PlatformActionSheetSpec<T>(
      title: title,
      message: message,
      actions: actions,
      barrierDismissible: barrierDismissible,
      overrides: overrides,
    ),
  );
}
