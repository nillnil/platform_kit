import 'package:flutter/widgets.dart';

import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// A semantic checkbox. Set [tristate] to allow [value] to be null.
class PlatformCheckbox extends StatelessWidget {
  const PlatformCheckbox({
    super.key,
    this.value = false,
    this.tristate = false,
    this.onChanged,
    this.activeColor,
    this.semanticLabel,
    this.overrides = const <Object>[],
  }) : assert(
         tristate || value != null,
         '非 tristate 的 PlatformCheckbox 需要非空 value',
       );

  final bool? value;
  final bool tristate;
  final ValueChanged<bool?>? onChanged;
  final Color? activeColor;
  final String? semanticLabel;
  final List<Object> overrides;

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = PlatformKitScope.of(context);
    final PlatformCheckboxBuilder? builder = kit
        .capability<PlatformCheckboxBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformCheckboxBuilder);
    }
    return builder.buildCheckbox(
      context,
      PlatformCheckboxSpec(
        value: value,
        tristate: tristate,
        onChanged: onChanged,
        activeColor: activeColor,
        semanticLabel: semanticLabel,
        overrides: overrides,
      ),
    );
  }
}
