import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformIconButtonBuilder].
final class MaterialIconButtonBuilder implements PlatformIconButtonBuilder {
  const MaterialIconButtonBuilder();

  @override
  Widget buildIconButton(BuildContext context, PlatformIconButtonSpec spec) {
    final MaterialIconButtonOptions? options =
        findPlatformOptions<MaterialIconButtonOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool enabled = spec.onPressed != null && !spec.loading;
    final double touchSize = switch (spec.size) {
      PlatformControlSize.small => 40,
      PlatformControlSize.medium => 48,
      PlatformControlSize.large => 56,
    };
    final double iconSize = switch (spec.size) {
      PlatformControlSize.small => 18,
      PlatformControlSize.medium => 22,
      PlatformControlSize.large => 26,
    };

    final Color? background = switch (spec.variant) {
      PlatformButtonVariant.primary => colors.primary,
      PlatformButtonVariant.secondary => colors.secondaryContainer,
      PlatformButtonVariant.plain => null,
      PlatformButtonVariant.destructive => colors.error,
    };
    final Color foreground = switch (spec.variant) {
      PlatformButtonVariant.primary => colors.onPrimary,
      PlatformButtonVariant.secondary => colors.onSecondaryContainer,
      PlatformButtonVariant.plain => colors.onSurfaceVariant,
      PlatformButtonVariant.destructive => colors.onError,
    };
    final Color disabledForeground = colors.onSurface.withValues(alpha: 0.38);
    final Color disabledBackground = colors.onSurface.withValues(alpha: 0.12);

    final ButtonStyle style = IconButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      disabledBackgroundColor: background == null ? null : disabledBackground,
      disabledForegroundColor: disabledForeground,
      minimumSize: Size.square(touchSize),
      maximumSize: Size.square(touchSize),
      padding: EdgeInsets.zero,
    );

    final Widget icon = spec.loading
        ? SizedBox.square(
            dimension: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: enabled ? foreground : disabledForeground,
            ),
          )
        : IconTheme.merge(
            data: IconThemeData(size: iconSize),
            child: spec.icon,
          );

    final Widget result = Semantics(
      label: spec.label,
      button: true,
      enabled: enabled,
      child: Tooltip(
        message: spec.label,
        excludeFromSemantics: true,
        child: IconButton(
          style: style,
          iconSize: iconSize,
          onPressed: enabled ? spec.onPressed : null,
          icon: icon,
        ),
      ),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
