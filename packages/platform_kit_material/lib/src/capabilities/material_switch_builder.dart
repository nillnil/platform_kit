import 'package:flutter/material.dart';
import 'package:platform_kit_core/kit.dart';

/// Material implementation of [PlatformSwitchBuilder].
final class MaterialSwitchBuilder implements PlatformSwitchBuilder {
  const MaterialSwitchBuilder();

  @override
  Widget buildSwitch(BuildContext context, PlatformSwitchSpec spec) {
    return Semantics(
      label: spec.semanticLabel,
      child: Switch(value: spec.value, onChanged: spec.onChanged),
    );
  }
}
