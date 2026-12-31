import 'package:flutter/widgets.dart';

import '../foundation/platform_types.dart';
import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// An indeterminate activity indicator rendered by the active kit.
class PlatformActivityIndicator extends StatelessWidget {
  const PlatformActivityIndicator({
    super.key,
    this.size = PlatformControlSize.medium,
    this.semanticLabel,
    this.overrides = const <Object>[],
  });

  final PlatformControlSize size;
  final String? semanticLabel;
  final List<Object> overrides;

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = PlatformKitScope.of(context);
    final PlatformActivityIndicatorBuilder? builder = kit
        .capability<PlatformActivityIndicatorBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformActivityIndicatorBuilder);
    }
    return builder.buildActivityIndicator(
      context,
      PlatformActivityIndicatorSpec(
        size: size,
        semanticLabel: semanticLabel,
        overrides: overrides,
      ),
    );
  }
}
