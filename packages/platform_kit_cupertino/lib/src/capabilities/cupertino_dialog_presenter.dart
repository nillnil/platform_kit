import 'package:flutter/cupertino.dart';
import 'package:platform_kit_core/kit.dart';

/// Cupertino implementation of [PlatformDialogPresenter].
final class CupertinoDialogPresenter implements PlatformDialogPresenter {
  const CupertinoDialogPresenter();

  @override
  Future<T?> presentDialog<T>(
    BuildContext context,
    PlatformDialogSpec<T> spec,
  ) {
    if (spec.actions.isEmpty) {
      throw ArgumentError.value(
        spec.actions,
        'actions',
        'showPlatformDialog 至少需要一个 PlatformAction',
      );
    }
    return showCupertinoDialog<T>(
      context: context,
      barrierDismissible: spec.barrierDismissible,
      builder: (BuildContext dialogContext) {
        return PopScope(
          canPop: spec.barrierDismissible,
          child: CupertinoAlertDialog(
            title: Text(spec.title),
            content: spec.message == null ? null : Text(spec.message!),
            actions: <Widget>[
              for (final PlatformAction<T> action in spec.actions)
                CupertinoDialogAction(
                  isDefaultAction: action.role == PlatformActionRole.primary,
                  isDestructiveAction:
                      action.role == PlatformActionRole.destructive,
                  onPressed: action.enabled
                      ? () => Navigator.of(dialogContext).pop(action.value)
                      : null,
                  child: Text(action.label),
                ),
            ],
          ),
        );
      },
    );
  }
}
