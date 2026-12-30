import 'package:flutter/material.dart';
import 'package:platform_kit_core/kit.dart';

/// Material implementation of [PlatformTextFieldBuilder].
final class MaterialTextFieldBuilder implements PlatformTextFieldBuilder {
  const MaterialTextFieldBuilder();

  @override
  Widget buildTextField(BuildContext context, PlatformTextFieldSpec spec) {
    return TextField(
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
  }
}
