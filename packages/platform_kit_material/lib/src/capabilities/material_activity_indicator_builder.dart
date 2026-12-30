import 'package:flutter/material.dart';
import 'package:platform_kit_core/kit.dart';

/// Material implementation of [PlatformActivityIndicatorBuilder].
final class MaterialActivityIndicatorBuilder
    implements PlatformActivityIndicatorBuilder {
  const MaterialActivityIndicatorBuilder();

  @override
  Widget buildActivityIndicator(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
  ) {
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
    return SizedBox.square(
      dimension: dimension,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        semanticsLabel: spec.semanticLabel,
      ),
    );
  }
}
