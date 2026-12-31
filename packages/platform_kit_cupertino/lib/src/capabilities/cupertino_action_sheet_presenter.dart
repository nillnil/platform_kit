import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformActionSheetPresenter].
final class CupertinoActionSheetPresenter
    implements PlatformActionSheetPresenter {
  const CupertinoActionSheetPresenter();

  @override
  Future<T?> presentActionSheet<T>(
    BuildContext context,
    PlatformActionSheetSpec<T> spec,
  ) {
    final CupertinoActionSheetOptions<T>? options =
        findPlatformOptions<CupertinoActionSheetOptions<T>>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    if (spec.actions.isEmpty) {
      throw ArgumentError.value(
        spec.actions,
        'actions',
        'showPlatformActionSheet 至少需要一个 PlatformAction',
      );
    }
    if (options?.present != null) {
      return options!.present!(context, spec);
    }
    final List<PlatformAction<T>> cancelActions = spec.actions
        .where(
          (PlatformAction<T> action) =>
              action.role == PlatformActionRole.cancel,
        )
        .toList(growable: false);
    final bool hasDedicatedCancel = cancelActions.length == 1;
    final List<PlatformAction<T>> listedActions = hasDedicatedCancel
        ? spec.actions
              .where(
                (PlatformAction<T> action) =>
                    action.role != PlatformActionRole.cancel,
              )
              .toList(growable: false)
        : spec.actions;

    return showCupertinoModalPopup<T>(
      context: context,
      barrierDismissible: spec.barrierDismissible,
      builder: (BuildContext sheetContext) {
        return PopScope(
          canPop: spec.barrierDismissible,
          child: CupertinoActionSheet(
            title: spec.title == null ? null : Text(spec.title!),
            message: spec.message == null ? null : Text(spec.message!),
            actions: <Widget>[
              for (final PlatformAction<T> action in listedActions)
                _buildAction<T>(sheetContext, action, asCancelButton: false),
            ],
            cancelButton: hasDedicatedCancel
                ? _buildAction<T>(
                    sheetContext,
                    cancelActions.single,
                    asCancelButton: true,
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildAction<T>(
    BuildContext sheetContext,
    PlatformAction<T> action, {
    required bool asCancelButton,
  }) {
    final Widget button = CupertinoActionSheetAction(
      isDefaultAction: action.role == PlatformActionRole.primary,
      isDestructiveAction: action.role == PlatformActionRole.destructive,
      onPressed: !action.enabled
          ? () {}
          : () => Navigator.of(sheetContext).pop(action.value),
      child: Text(action.label),
    );
    if (action.enabled) {
      return button;
    }
    return Semantics(
      label: action.label,
      button: true,
      enabled: false,
      child: ExcludeFocus(
        child: ExcludeSemantics(
          child: IgnorePointer(
            ignoring: true,
            child: Opacity(opacity: asCancelButton ? 0.4 : 0.35, child: button),
          ),
        ),
      ),
    );
  }
}
