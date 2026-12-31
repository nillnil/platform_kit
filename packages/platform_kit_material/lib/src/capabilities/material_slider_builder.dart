import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformSliderBuilder].
final class MaterialSliderBuilder implements PlatformSliderBuilder {
  const MaterialSliderBuilder();

  @override
  Widget buildSlider(BuildContext context, PlatformSliderSpec spec) {
    final MaterialSliderOptions? options =
        findPlatformOptions<MaterialSliderOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    assert(spec.min < spec.max, 'PlatformSlider 要求 min < max');
    assert(
      spec.value >= spec.min && spec.value <= spec.max,
      'PlatformSlider 要求 value 位于 [min, max]',
    );
    assert(
      spec.divisions == null || spec.divisions! > 0,
      'PlatformSlider 的 divisions 必须大于 0',
    );
    final Widget result = Semantics(
      label: spec.semanticLabel,
      child: Slider(
        value: spec.value,
        min: spec.min,
        max: spec.max,
        divisions: spec.divisions,
        onChanged: spec.onChanged,
        onChangeStart: spec.onChangeStart,
        onChangeEnd: spec.onChangeEnd,
      ),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
