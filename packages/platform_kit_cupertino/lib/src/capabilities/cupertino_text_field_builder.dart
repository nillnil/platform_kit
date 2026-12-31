import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformTextFieldBuilder].
final class CupertinoTextFieldBuilder implements PlatformTextFieldBuilder {
  const CupertinoTextFieldBuilder();

  @override
  Widget buildTextField(BuildContext context, PlatformTextFieldSpec spec) {
    final CupertinoTextFieldOptions? options =
        findPlatformOptions<CupertinoTextFieldOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final CupertinoThemeData theme = CupertinoTheme.of(context);
    final Color fillColor = CupertinoDynamicColor.resolve(
      CupertinoColors.tertiarySystemFill,
      context,
    );
    final Color borderColor = CupertinoDynamicColor.resolve(
      CupertinoColors.separator,
      context,
    );
    final Color errorColor = CupertinoDynamicColor.resolve(
      CupertinoColors.systemRed,
      context,
    );
    final Color labelColor = CupertinoDynamicColor.resolve(
      CupertinoColors.secondaryLabel,
      context,
    );
    final bool hasError = spec.errorText != null && spec.errorText!.isNotEmpty;

    final Widget field = CupertinoTextField(
      controller: spec.controller,
      focusNode: spec.focusNode,
      enabled: spec.enabled,
      readOnly: spec.readOnly,
      autofocus: spec.autofocus,
      obscureText: spec.obscureText,
      keyboardType: spec.keyboardType ?? TextInputType.text,
      textInputAction: spec.textInputAction,
      onChanged: spec.onChanged,
      onSubmitted: spec.onSubmitted,
      placeholder: spec.hintText,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: hasError ? errorColor : borderColor),
      ),
    );

    Widget result = field;
    if (spec.label != null || hasError) {
      final Widget content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (spec.label != null) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ExcludeSemantics(
                child: Text(
                  spec.label!,
                  style: theme.textTheme.textStyle.copyWith(
                    fontSize: 14,
                    color: labelColor,
                  ),
                ),
              ),
            ),
          ],
          field,
          if (hasError) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: ExcludeSemantics(
                child: Text(
                  spec.errorText!,
                  style: TextStyle(fontSize: 12, color: errorColor),
                ),
              ),
            ),
          ],
        ],
      );
      // CupertinoTextField has no label/error slot. Attach those semantics here
      // (matching Flutter's Material InputDecorator, which exposes the error as
      // a hint) and exclude the visual text from the semantics tree.
      result = Semantics(
        label: spec.label,
        hint: hasError ? spec.errorText : null,
        child: content,
      );
    }
    return options?.build?.call(context, spec, result) ?? result;
  }
}
