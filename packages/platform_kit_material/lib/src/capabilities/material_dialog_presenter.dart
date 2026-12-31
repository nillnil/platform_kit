import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformDialogPresenter].
final class MaterialDialogPresenter implements PlatformDialogPresenter {
  const MaterialDialogPresenter();

  @override
  Future<T?> presentDialog<T>(
    BuildContext context,
    PlatformDialogSpec<T> spec,
  ) {
    final MaterialDialogOptions<T>? options =
        findPlatformOptions<MaterialDialogOptions<T>>(spec.overrides);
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
    return showDialog<T>(
      context: context,
      barrierDismissible: spec.barrierDismissible,
      builder: (BuildContext dialogContext) {
        final ColorScheme colors = Theme.of(dialogContext).colorScheme;
        return PopScope(
          canPop: spec.barrierDismissible,
          child: AlertDialog(
            scrollable: true,
            title: Text(spec.title),
            content: spec.message == null ? null : Text(spec.message!),
            actions: <Widget>[
              for (final PlatformAction<T> action in spec.actions)
                _buildAction<T>(dialogContext, colors, action),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAction<T>(
    BuildContext dialogContext,
    ColorScheme colors,
    PlatformAction<T> action,
  ) {
    final VoidCallback? onPressed = action.enabled
        ? () => Navigator.of(dialogContext).pop(action.value)
        : null;

    return switch (action.role) {
      PlatformActionRole.primary => FilledButton(
        onPressed: onPressed,
        child: Text(action.label),
      ),
      PlatformActionRole.destructive => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: colors.error),
        child: Text(action.label),
      ),
      PlatformActionRole.normal || PlatformActionRole.cancel => TextButton(
        onPressed: onPressed,
        child: Text(action.label),
      ),
    };
  }
}
