import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformSliderBuilder].
final class CupertinoSliderBuilder implements PlatformSliderBuilder {
  const CupertinoSliderBuilder();

  @override
  Widget buildSlider(BuildContext context, PlatformSliderSpec spec) {
    final CupertinoSliderOptions? options =
        findPlatformOptions<CupertinoSliderOptions>(spec.overrides);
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
      child: CupertinoSlider(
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
