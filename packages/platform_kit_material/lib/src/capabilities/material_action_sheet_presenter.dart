import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformActionSheetPresenter].
final class MaterialActionSheetPresenter
    implements PlatformActionSheetPresenter {
  const MaterialActionSheetPresenter();

  @override
  Future<T?> presentActionSheet<T>(
    BuildContext context,
    PlatformActionSheetSpec<T> spec,
  ) {
    final MaterialActionSheetOptions<T>? options =
        findPlatformOptions<MaterialActionSheetOptions<T>>(spec.overrides);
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
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: spec.barrierDismissible,
      enableDrag: spec.barrierDismissible,
      builder: (BuildContext sheetContext) {
        final ThemeData theme = Theme.of(sheetContext);
        final ColorScheme colors = theme.colorScheme;
        return PopScope(
          canPop: spec.barrierDismissible,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (spec.title != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                      child: Text(
                        spec.title!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  if (spec.message != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                      child: Text(
                        spec.message!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (spec.title != null || spec.message != null)
                    const Divider(height: 1),
                  for (final PlatformAction<T> action in spec.actions)
                    _buildAction<T>(sheetContext, theme, action),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAction<T>(
    BuildContext sheetContext,
    ThemeData theme,
    PlatformAction<T> action,
  ) {
    final bool enabled = action.enabled;
    final Color? textColor = !enabled
        ? null
        : switch (action.role) {
            PlatformActionRole.primary => theme.colorScheme.primary,
            PlatformActionRole.destructive => theme.colorScheme.error,
            PlatformActionRole.normal || PlatformActionRole.cancel => null,
          };
    final TextStyle? titleStyle = action.role == PlatformActionRole.primary
        ? const TextStyle(fontWeight: FontWeight.w600)
        : null;

    return ListTile(
      enabled: enabled,
      onTap: enabled
          ? () => Navigator.of(sheetContext).pop(action.value)
          : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      textColor: textColor,
      title: Text(action.label, textAlign: TextAlign.center, style: titleStyle),
    );
  }
}
