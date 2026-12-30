import 'package:flutter/cupertino.dart';
import 'package:platform_kit_core/kit.dart';

/// Cupertino implementation of [PlatformActivityIndicatorBuilder].
final class CupertinoActivityIndicatorBuilder
    implements PlatformActivityIndicatorBuilder {
  const CupertinoActivityIndicatorBuilder();

  @override
  Widget buildActivityIndicator(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
  ) {
    final double radius = switch (spec.size) {
      PlatformControlSize.small => 8,
      PlatformControlSize.medium => 11,
      PlatformControlSize.large => 16,
    };
    return Semantics(
      label: spec.semanticLabel,
      child: CupertinoActivityIndicator(radius: radius),
    );
  }
}
