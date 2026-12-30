import 'package:flutter/cupertino.dart';
import 'package:platform_kit_core/kit.dart';

/// Cupertino implementation of [PlatformSwitchBuilder].
final class CupertinoSwitchBuilder implements PlatformSwitchBuilder {
  const CupertinoSwitchBuilder();

  @override
  Widget buildSwitch(BuildContext context, PlatformSwitchSpec spec) {
    return Semantics(
      label: spec.semanticLabel,
      child: CupertinoSwitch(value: spec.value, onChanged: spec.onChanged),
    );
  }
}
