import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformActivityIndicatorBuilder].
final class MaterialActivityIndicatorBuilder
    implements PlatformActivityIndicatorBuilder {
  const MaterialActivityIndicatorBuilder();

  @override
  Widget buildActivityIndicator(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
  ) {
    final MaterialActivityIndicatorOptions? options =
        findPlatformOptions<MaterialActivityIndicatorOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final double dimension = switch (spec.size) {
      PlatformControlSize.small => 16,
      PlatformControlSize.medium => 24,
      PlatformControlSize.large => 36,
    };
    final double strokeWidth = switch (spec.size) {
      PlatformControlSize.small => 2,
      PlatformControlSize.medium => 3,
      PlatformControlSize.large => 4,
    };
    final Widget result = SizedBox.square(
      dimension: dimension,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        semanticsLabel: spec.semanticLabel,
      ),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
