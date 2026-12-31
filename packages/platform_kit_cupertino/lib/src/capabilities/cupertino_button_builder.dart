import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformButtonBuilder].
final class CupertinoButtonBuilder implements PlatformButtonBuilder {
  const CupertinoButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    final CupertinoButtonOptions? options =
        findPlatformOptions<CupertinoButtonOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final CupertinoThemeData theme = CupertinoTheme.of(context);
    final Color primary = theme.primaryColor;
    final Color onPrimary = theme.primaryContrastingColor;
    final bool enabled = spec.onPressed != null && !spec.loading;
    final Color background = switch (spec.variant) {
      PlatformButtonVariant.primary => primary,
      PlatformButtonVariant.secondary => CupertinoDynamicColor.resolve(
        CupertinoColors.secondarySystemFill,
        context,
      ),
      PlatformButtonVariant.plain => primary,
      PlatformButtonVariant.destructive => CupertinoDynamicColor.resolve(
        CupertinoColors.systemRed,
        context,
      ),
    };
    final Color foreground = switch (spec.variant) {
      PlatformButtonVariant.primary => onPrimary,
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
    final double minimumHeight = switch (spec.size) {
      PlatformControlSize.small => 36,
      PlatformControlSize.medium => 44,
      PlatformControlSize.large => 52,
    };
    final double horizontalPadding = switch (spec.size) {
      PlatformControlSize.small => 12,
      PlatformControlSize.medium => 16,
      PlatformControlSize.large => 20,
    };
    final double iconSize = switch (spec.size) {
      PlatformControlSize.small => 16,
      PlatformControlSize.medium => 20,
      PlatformControlSize.large => 24,
    };

    final Widget child = _CupertinoButtonContent(
      spec: spec,
      foreground: effectiveForeground,
      iconSize: iconSize,
    );
    final Widget button = CupertinoButton(
      onPressed: enabled ? spec.onPressed : null,
      minimumSize: Size(0, minimumHeight),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      color: spec.variant == PlatformButtonVariant.plain ? null : background,
      foregroundColor: effectiveForeground,
      disabledColor: disabledBackground,
      child: child,
    );

    final Widget result = spec.expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
    return options?.build?.call(context, spec, result) ?? result;
  }
}

class _CupertinoButtonContent extends StatelessWidget {
  const _CupertinoButtonContent({
    required this.spec,
    required this.foreground,
    required this.iconSize,
  });

  final PlatformButtonSpec spec;
  final Color foreground;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    if (spec.loading) {
      return Row(
        mainAxisSize: spec.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CupertinoActivityIndicator(radius: 8, color: foreground),
          const SizedBox(width: 8),
          Text(spec.label),
        ],
      );
    }

    Widget? leading;
    Widget? trailing;
    if (spec.leading != null) {
      leading = IconTheme.merge(
        data: IconThemeData(size: iconSize),
        child: spec.leading!,
      );
    }
    if (spec.trailing != null) {
      trailing = IconTheme.merge(
        data: IconThemeData(size: iconSize),
        child: spec.trailing!,
      );
    }

    return Row(
      mainAxisSize: spec.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (leading != null) leading,
        if (leading != null) const SizedBox(width: 6),
        Text(spec.label),
        if (trailing != null) const SizedBox(width: 6),
        if (trailing != null) trailing,
      ],
    );
  }
}
