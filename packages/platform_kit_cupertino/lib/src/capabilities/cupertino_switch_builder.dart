import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformSwitchBuilder].
final class CupertinoSwitchBuilder implements PlatformSwitchBuilder {
  const CupertinoSwitchBuilder();

  @override
  Widget buildSwitch(BuildContext context, PlatformSwitchSpec spec) {
    final CupertinoSwitchOptions? options =
        findPlatformOptions<CupertinoSwitchOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final Widget result = Semantics(
      label: spec.semanticLabel,
      child: CupertinoSwitch(value: spec.value, onChanged: spec.onChanged),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
