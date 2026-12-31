import 'package:flutter/widgets.dart';

import '../foundation/platform_types.dart';
import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// A semantic icon button with a required accessible [label].
class PlatformIconButton extends StatelessWidget {
  const PlatformIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.variant = PlatformButtonVariant.plain,
    this.size = PlatformControlSize.medium,
    this.loading = false,
    this.overrides = const <Object>[],
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final List<Object> overrides;

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = PlatformKitScope.of(context);
    final PlatformIconButtonBuilder? builder = kit
        .capability<PlatformIconButtonBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformIconButtonBuilder);
    }
    return builder.buildIconButton(
      context,
      PlatformIconButtonSpec(
        icon: icon,
        label: label,
        onPressed: onPressed,
        variant: variant,
        size: size,
        loading: loading,
        overrides: overrides,
      ),
    );
  }
}
