import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformCheckboxBuilder].
final class CupertinoCheckboxBuilder implements PlatformCheckboxBuilder {
  const CupertinoCheckboxBuilder();

  @override
  Widget buildCheckbox(BuildContext context, PlatformCheckboxSpec spec) {
    final CupertinoCheckboxOptions? options =
        findPlatformOptions<CupertinoCheckboxOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final Widget result = Semantics(
      label: spec.semanticLabel,
      child: CupertinoCheckbox(
        value: spec.value,
        tristate: spec.tristate,
        onChanged: spec.onChanged,
        activeColor: spec.activeColor,
      ),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
