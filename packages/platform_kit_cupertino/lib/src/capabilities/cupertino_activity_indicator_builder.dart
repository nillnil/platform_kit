import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformActivityIndicatorBuilder].
final class CupertinoActivityIndicatorBuilder
    implements PlatformActivityIndicatorBuilder {
  const CupertinoActivityIndicatorBuilder();

  @override
  Widget buildActivityIndicator(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
  ) {
    final CupertinoActivityIndicatorOptions? options =
        findPlatformOptions<CupertinoActivityIndicatorOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final double radius = switch (spec.size) {
      PlatformControlSize.small => 8,
      PlatformControlSize.medium => 11,
      PlatformControlSize.large => 16,
    };
    final Widget result = Semantics(
      label: spec.semanticLabel,
      child: CupertinoActivityIndicator(radius: radius),
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
