import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformCheckboxBuilder].
final class MaterialCheckboxBuilder implements PlatformCheckboxBuilder {
  const MaterialCheckboxBuilder();

  @override
  Widget buildCheckbox(BuildContext context, PlatformCheckboxSpec spec) {
    final MaterialCheckboxOptions? options =
        findPlatformOptions<MaterialCheckboxOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final Widget result = Semantics(
      label: spec.semanticLabel,
      child: Checkbox(
        value: spec.value,
        tristate: spec.tristate,
        onChanged: spec.onChanged,
        activeColor: spec.activeColor,
      ),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
