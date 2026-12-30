import 'package:flutter/foundation.dart';

import 'platform_capabilities.dart';

/// A value object identifying a kit, such as `material` or `cupertino`.
@immutable
final class PlatformKitId {
  const PlatformKitId(this.value);

  static const PlatformKitId material = PlatformKitId('material');
  static const PlatformKitId cupertino = PlatformKitId('cupertino');

  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PlatformKitId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'PlatformKitId($value)';
}

/// An identifier paired with the capability implementations it provides.
class PlatformKit {
  const PlatformKit({required this.id, required this.capabilities});

  final PlatformKitId id;
  final List<Object> capabilities;

  /// Returns the first capability assignable to [T], or null when absent.
  T? capability<T extends Object>() {
    for (final Object candidate in capabilities) {
      if (candidate is T) {
        return candidate;
      }
    }
    return null;
  }
}

/// Thrown when the selected kit does not implement a required capability.
final class PlatformCapabilityMissing extends Error {
  PlatformCapabilityMissing(this.kitId, this.capabilityType);

  final PlatformKitId kitId;
  final Type capabilityType;

  @override
  String toString() {
    if (capabilityType == PlatformAppShell) {
      return 'PlatformCapabilityMissing: kit "${kitId.value}" 没有提供能力 '
          '$capabilityType。请在自定义 kit 中实现 PlatformAppShell，'
          '或改用 PlatformHost。';
    }
    return 'PlatformCapabilityMissing: kit "${kitId.value}" 没有提供能力 '
        '$capabilityType。请换用完整的 kit，或在自定义 kit 中实现该能力。';
  }
}
