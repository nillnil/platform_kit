import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformDialogPresenter].
final class CupertinoDialogPresenter implements PlatformDialogPresenter {
  const CupertinoDialogPresenter();

  @override
  Future<T?> presentDialog<T>(
    BuildContext context,
    PlatformDialogSpec<T> spec,
  ) {
    final CupertinoDialogOptions<T>? options =
        findPlatformOptions<CupertinoDialogOptions<T>>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    if (spec.actions.isEmpty) {
      throw ArgumentError.value(
        spec.actions,
        'actions',
        'showPlatformDialog 至少需要一个 PlatformAction',
      );
    }
    if (options?.present != null) {
      return options!.present!(context, spec);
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
