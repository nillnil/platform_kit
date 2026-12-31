import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

import '../kit/platform_kit.dart';

/// Chooses a kit, or returns null to continue with the kits' `supports()` checks.
typedef PlatformKitResolver = PlatformKit? Function();

/// Resolves the kit for the current runtime.
///
/// Precedence:
/// 1. return the non-null result of [resolve], when provided;
/// 2. use the first kit whose parameterless [PlatformKit.supports] returns true;
/// 3. use [fallback], when provided;
/// 4. use the sole kit when [kits] contains exactly one entry;
/// 5. otherwise throw [StateError].
///
/// Shared by `PlatformApp` and `PlatformHost`. An empty [kits] list throws
/// [ArgumentError]. Kit identifiers are never used for selection.
PlatformKit resolvePlatformKit({
  required List<PlatformKit> kits,
  PlatformKitResolver? resolve,
  PlatformKit? fallback,
}) {
  if (kits.isEmpty) {
    throw ArgumentError.value(kits, 'kits', '至少需要一个 PlatformKit，不能传入空列表');
  }

  final PlatformKit? resolved = resolve?.call();
  if (resolved != null) {
    return resolved;
  }

  for (final PlatformKit kit in kits) {
    if (kit.supports()) {
      return kit;
    }
  }

  if (fallback != null) {
    return fallback;
  }

  if (kits.length == 1) {
    return kits.first;
  }

  final String available = kits
      .map((PlatformKit kit) => kit.diagnosticName)
      .join(', ');
  final TargetPlatform platform = defaultTargetPlatform;
  throw StateError(
    '无法为平台 $platform 选择 PlatformKit：没有 kit 的 supports() 返回 true，'
    '且未提供 resolve 或 fallback。候选 kit：[$available]。'
    '请传入 resolve 显式返回 kit、提供 fallback，或覆写对应 kit 的 '
    'supports()；如果只想用当前这一套实现，也可以只传入一个 kit。',
  );
}
