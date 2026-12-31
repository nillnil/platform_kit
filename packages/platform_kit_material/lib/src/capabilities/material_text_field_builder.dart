import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformTextFieldBuilder].
final class MaterialTextFieldBuilder implements PlatformTextFieldBuilder {
  const MaterialTextFieldBuilder();

  @override
  Widget buildTextField(BuildContext context, PlatformTextFieldSpec spec) {
    final MaterialTextFieldOptions? options =
        findPlatformOptions<MaterialTextFieldOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final Widget field = TextField(
      controller: spec.controller,
      focusNode: spec.focusNode,
      enabled: spec.enabled,
      readOnly: spec.readOnly,
      autofocus: spec.autofocus,
      obscureText: spec.obscureText,
      keyboardType: spec.keyboardType,
      textInputAction: spec.textInputAction,
      onChanged: spec.onChanged,
      onSubmitted: spec.onSubmitted,
      decoration: InputDecoration(
        labelText: spec.label,
        hintText: spec.hintText,
        errorText: spec.errorText,
        border: const OutlineInputBorder(),
      ),
    );
    return options?.build?.call(context, spec, field) ?? field;
  }
}
