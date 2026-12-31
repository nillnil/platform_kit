import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformSwitchBuilder].
final class MaterialSwitchBuilder implements PlatformSwitchBuilder {
  const MaterialSwitchBuilder();

  @override
  Widget buildSwitch(BuildContext context, PlatformSwitchSpec spec) {
    final MaterialSwitchOptions? options =
        findPlatformOptions<MaterialSwitchOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final Widget result = Semantics(
      label: spec.semanticLabel,
      child: Switch(value: spec.value, onChanged: spec.onChanged),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
