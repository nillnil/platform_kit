import 'package:flutter/widgets.dart';

import '../foundation/platform_types.dart';
import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// A semantic button that delegates its native presentation to the active kit.
class PlatformButton extends StatelessWidget {
  const PlatformButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = PlatformButtonVariant.primary,
    this.size = PlatformControlSize.medium,
    this.loading = false,
    this.leading,
    this.trailing,
    this.expand = false,
    this.overrides = const <Object>[],
  });

  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final Widget? leading;
  final Widget? trailing;
  final bool expand;
  final List<Object> overrides;

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = PlatformKitScope.of(context);
    final PlatformButtonBuilder? builder = kit
        .capability<PlatformButtonBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformButtonBuilder);
    }
    return builder.buildButton(
      context,
      PlatformButtonSpec(
        label: label,
        onPressed: onPressed,
        variant: variant,
        size: size,
        loading: loading,
        leading: leading,
        trailing: trailing,
        expand: expand,
        overrides: overrides,
      ),
    );
  }
}
