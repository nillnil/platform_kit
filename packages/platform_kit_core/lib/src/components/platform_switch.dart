import 'package:flutter/widgets.dart';

import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// A semantic switch. A null [onChanged] means disabled.
class PlatformSwitch extends StatelessWidget {
  const PlatformSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.overrides = const <Object>[],
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final List<Object> overrides;

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = PlatformKitScope.of(context);
    final PlatformSwitchBuilder? builder = kit
        .capability<PlatformSwitchBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformSwitchBuilder);
    }
    return builder.buildSwitch(
      context,
      PlatformSwitchSpec(
        value: value,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        overrides: overrides,
      ),
    );
  }
}
