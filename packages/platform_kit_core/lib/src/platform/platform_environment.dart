import 'package:flutter/foundation.dart';

/// The runtime environment used to select a kit.
@immutable
final class PlatformEnvironment {
  const PlatformEnvironment({required this.platform, this.isWeb = false});

  /// Captures the current [defaultTargetPlatform] and [kIsWeb].
  factory PlatformEnvironment.current() {
    return PlatformEnvironment(platform: defaultTargetPlatform, isWeb: kIsWeb);
  }

  final TargetPlatform platform;
  final bool isWeb;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlatformEnvironment &&
          other.platform == platform &&
          other.isWeb == isWeb;

  @override
  int get hashCode => Object.hash(platform, isWeb);

  @override
  String toString() =>
      'PlatformEnvironment(platform: $platform, isWeb: $isWeb)';
}
