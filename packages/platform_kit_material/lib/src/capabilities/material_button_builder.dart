import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformButtonBuilder].
final class MaterialButtonBuilder implements PlatformButtonBuilder {
  const MaterialButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    final MaterialButtonOptions? options =
        findPlatformOptions<MaterialButtonOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool enabled = spec.onPressed != null && !spec.loading;
    final double height = switch (spec.size) {
      PlatformControlSize.small => 36,
      PlatformControlSize.medium => 44,
      PlatformControlSize.large => 52,
    };
    final double horizontalPadding = switch (spec.size) {
      PlatformControlSize.small => 12,
      PlatformControlSize.medium => 16,
      PlatformControlSize.large => 20,
    };
    final EdgeInsetsGeometry padding = EdgeInsets.symmetric(
      horizontal: horizontalPadding,
    );
    final Widget child = _MaterialButtonContent(spec: spec);
    final VoidCallback? onPressed = enabled ? spec.onPressed : null;

    final Widget button = switch (spec.variant) {
      PlatformButtonVariant.primary => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(0, height),
          padding: padding,
        ),
        child: child,
      ),
      PlatformButtonVariant.secondary => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, height),
          padding: padding,
        ),
        child: child,
      ),
      PlatformButtonVariant.plain => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: Size(0, height),
          padding: padding,
        ),
        child: child,
      ),
      PlatformButtonVariant.destructive => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(0, height),
          padding: padding,
          backgroundColor: colors.error,
          foregroundColor: colors.onError,
        ),
        child: child,
      ),
    };

    final Widget result = spec.expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
    return options?.build?.call(context, spec, result) ?? result;
  }
}

class _MaterialButtonContent extends StatelessWidget {
  const _MaterialButtonContent({required this.spec});

  final PlatformButtonSpec spec;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double iconSize = switch (spec.size) {
      PlatformControlSize.small => 18,
      PlatformControlSize.medium => 20,
      PlatformControlSize.large => 24,
    };
    final Color indicatorColor =
        IconTheme.of(context).color ?? colors.onSurfaceVariant;

    if (spec.loading) {
      return Row(
        mainAxisSize: spec.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: indicatorColor,
            ),
          ),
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
        if (leading != null) const SizedBox(width: 8),
        Text(spec.label),
        if (trailing != null) const SizedBox(width: 8),
        if (trailing != null) trailing,
      ],
    );
  }
}
