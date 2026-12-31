import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformIconButtonBuilder].
final class CupertinoIconButtonBuilder implements PlatformIconButtonBuilder {
  const CupertinoIconButtonBuilder();

  @override
  Widget buildIconButton(BuildContext context, PlatformIconButtonSpec spec) {
    final CupertinoIconButtonOptions? options =
        findPlatformOptions<CupertinoIconButtonOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final CupertinoThemeData theme = CupertinoTheme.of(context);
    final Color primary = theme.primaryColor;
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
      PlatformButtonVariant.primary => primary,
      PlatformButtonVariant.secondary => CupertinoDynamicColor.resolve(
        CupertinoColors.secondarySystemFill,
        context,
      ),
      PlatformButtonVariant.plain => null,
      PlatformButtonVariant.destructive => CupertinoDynamicColor.resolve(
        CupertinoColors.systemRed,
        context,
      ),
    };
    final Color foreground = switch (spec.variant) {
      PlatformButtonVariant.primary => theme.primaryContrastingColor,
      PlatformButtonVariant.secondary => primary,
      PlatformButtonVariant.plain => primary,
      PlatformButtonVariant.destructive => CupertinoColors.white,
    };
    final Color disabledForeground = CupertinoDynamicColor.resolve(
      CupertinoColors.tertiaryLabel,
      context,
    );
    final Color disabledBackground = CupertinoDynamicColor.resolve(
      CupertinoColors.tertiarySystemFill,
      context,
    );
    final Color effectiveForeground = enabled ? foreground : disabledForeground;

    final Widget icon = spec.loading
        ? CupertinoActivityIndicator(
            radius: iconSize / 2,
            color: effectiveForeground,
          )
        : IconTheme.merge(
            data: IconThemeData(size: iconSize),
            child: spec.icon,
          );

    final Widget result = Semantics(
      label: spec.label,
      button: true,
      enabled: enabled,
      child: CupertinoButton(
        onPressed: enabled ? spec.onPressed : null,
        minimumSize: Size.square(touchSize),
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(touchSize / 2),
        color: background,
        foregroundColor: effectiveForeground,
        disabledColor: disabledBackground,
        child: icon,
      ),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
