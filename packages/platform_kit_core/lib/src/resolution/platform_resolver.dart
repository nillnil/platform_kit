import 'package:flutter/foundation.dart';

import '../kit/platform_kit.dart';
import '../platform/platform_environment.dart';

/// Custom platform-to-kit override used by the resolver.
typedef PlatformKitResolver = PlatformKit? Function(PlatformEnvironment env);

/// Resolves the kit for an environment.
///
/// Shared by `PlatformApp` and `PlatformHost`. See the docs for the complete
/// precedence rules. Throws [ArgumentError] for invalid [kits] and [StateError]
/// when no kit can be selected.
PlatformKit resolvePlatformKit({
  required List<PlatformKit> kits,
  PlatformKitResolver? resolve,
  PlatformKit? fallback,
  PlatformEnvironment? environment,
}) {
  if (kits.isEmpty) {
    throw ArgumentError.value(kits, 'kits', '至少需要一个 PlatformKit，不能传入空列表');
  }

  final Set<PlatformKitId> seen = <PlatformKitId>{};
  for (final PlatformKit kit in kits) {
    if (!seen.add(kit.id)) {
      throw ArgumentError.value(
        kits,
        'kits',
        'PlatformKitId "${kit.id.value}" 重复；每个 id 最多只能出现一次',
      );
    }
  }

  final PlatformEnvironment env = environment ?? PlatformEnvironment.current();

  final PlatformKit? resolved = resolve?.call(env);
  if (resolved != null) {
    return resolved;
  }

  final PlatformKitId? preferredId = _presetKitId(env.platform);
  if (preferredId != null) {
    for (final PlatformKit kit in kits) {
      if (kit.id == preferredId) {
        return kit;
      }
    }
  }

  if (fallback != null) {
    return fallback;
  }

  if (kits.length == 1) {
    return kits.first;
  }

  final String preferred = preferredId?.value ?? '<无>';
  final String available = kits
      .map((PlatformKit kit) => kit.id.value)
      .join(', ');
  throw StateError(
    '无法为环境 $env 选择 PlatformKit：期望 kit id "$preferred" 未在 kits 中找到，'
    '可用 kit id: [$available]。'
    '请传入 resolve 显式返回 kit、提供 fallback，或在 kits 中补齐对应的 kit；'
    '如果只想用当前这一套实现，也可以只传入一个 kit。',
  );
}

PlatformKitId? _presetKitId(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => PlatformKitId.cupertino,
    TargetPlatform.android ||
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.fuchsia => PlatformKitId.material,
  };
}
