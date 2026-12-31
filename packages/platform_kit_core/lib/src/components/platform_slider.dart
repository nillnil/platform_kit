import 'package:flutter/widgets.dart';

import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// A semantic continuous or discrete slider. A null [onChanged] means disabled.
class PlatformSlider extends StatelessWidget {
  const PlatformSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.overrides = const <Object>[],
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final String? semanticLabel;
  final List<Object> overrides;

  @override
  Widget build(BuildContext context) {
    assert(min < max, 'PlatformSlider 要求 min < max，当前为 min=$min, max=$max');
    assert(
      value >= min && value <= max,
      'PlatformSlider 要求 value 位于 [min, max]，当前 value=$value，'
      '区间为 [$min, $max]',
    );
    assert(
      divisions == null || divisions! > 0,
      'PlatformSlider 的 divisions 必须大于 0，当前为 $divisions',
    );
    final PlatformKit kit = PlatformKitScope.of(context);
    final PlatformSliderBuilder? builder = kit
        .capability<PlatformSliderBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformSliderBuilder);
    }
    return builder.buildSlider(
      context,
      PlatformSliderSpec(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        semanticLabel: semanticLabel,
        overrides: overrides,
      ),
    );
  }
}
