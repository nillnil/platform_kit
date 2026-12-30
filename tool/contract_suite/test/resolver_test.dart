import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';
import 'package:platform_kit_material/platform_kit_material.dart';

const PlatformKit materialKit = MaterialKit();
const PlatformKit cupertinoKit = CupertinoKit();
const List<PlatformKit> bothKits = <PlatformKit>[materialKit, cupertinoKit];

PlatformEnvironment environmentFor(
  TargetPlatform platform, {
  bool isWeb = false,
}) {
  return PlatformEnvironment(platform: platform, isWeb: isWeb);
}

void main() {
  group('resolvePlatformKit', () {
    test('maps native platforms to the preset kit', () {
      for (final TargetPlatform platform in <TargetPlatform>[
        TargetPlatform.android,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        final PlatformKit kit = resolvePlatformKit(
          kits: bothKits,
          environment: environmentFor(platform),
        );
        expect(kit.id, PlatformKitId.material, reason: '$platform');
      }
      for (final TargetPlatform platform in <TargetPlatform>[
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ]) {
        final PlatformKit kit = resolvePlatformKit(
          kits: bothKits,
          environment: environmentFor(platform),
        );
        expect(kit.id, PlatformKitId.cupertino, reason: '$platform');
      }
    });

    test('uses the unique kit when the preset kit is absent', () {
      expect(
        resolvePlatformKit(
          kits: <PlatformKit>[cupertinoKit],
          environment: environmentFor(TargetPlatform.android),
        ).id,
        PlatformKitId.cupertino,
      );
      expect(
        resolvePlatformKit(
          kits: <PlatformKit>[materialKit],
          environment: environmentFor(TargetPlatform.iOS),
        ).id,
        PlatformKitId.material,
      );
    });

    test(
      'uses fallback before the single-kit rule when the preset is absent',
      () {
        const PlatformKit fallbackKit = PlatformKit(
          id: PlatformKitId('custom-fallback'),
          capabilities: <Object>[],
        );
        expect(
          resolvePlatformKit(
            kits: <PlatformKit>[materialKit],
            fallback: fallbackKit,
            environment: environmentFor(TargetPlatform.iOS),
          ),
          same(fallbackKit),
        );
      },
    );

    test('prefers the preset kit over fallback when both are present', () {
      const PlatformKit fallbackKit = PlatformKit(
        id: PlatformKitId('custom-fallback'),
        capabilities: <Object>[],
      );
      expect(
        resolvePlatformKit(
          kits: bothKits,
          fallback: fallbackKit,
          environment: environmentFor(TargetPlatform.iOS),
        ).id,
        PlatformKitId.cupertino,
      );
    });

    test('throws StateError when multiple kits cannot satisfy the preset', () {
      const PlatformKit custom = PlatformKit(
        id: PlatformKitId('custom'),
        capabilities: <Object>[],
      );
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[cupertinoKit, custom],
          environment: environmentFor(TargetPlatform.android),
        ),
        throwsStateError,
      );
    });

    test('prefers a custom resolve result over presets and fallback', () {
      const PlatformKit custom = PlatformKit(
        id: PlatformKitId('custom'),
        capabilities: <Object>[],
      );
      const PlatformKit fallbackKit = PlatformKit(
        id: PlatformKitId('fallback'),
        capabilities: <Object>[],
      );
      final PlatformKit result = resolvePlatformKit(
        kits: bothKits,
        fallback: fallbackKit,
        resolve: (PlatformEnvironment env) => custom,
        environment: environmentFor(TargetPlatform.android),
      );
      expect(result, same(custom));
    });

    test('falls through to the preset when resolve returns null', () {
      final PlatformKit result = resolvePlatformKit(
        kits: bothKits,
        resolve: (PlatformEnvironment env) => null,
        environment: environmentFor(TargetPlatform.macOS),
      );
      expect(result.id, PlatformKitId.cupertino);
    });

    test('rejects empty kits and duplicate ids', () {
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[],
          environment: environmentFor(TargetPlatform.android),
        ),
        throwsArgumentError,
      );
      const PlatformKit duplicate = PlatformKit(
        id: PlatformKitId.material,
        capabilities: <Object>[],
      );
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[materialKit, duplicate],
          environment: environmentFor(TargetPlatform.android),
        ),
        throwsArgumentError,
      );
    });

    test('web environments keep the platform preset', () {
      expect(
        resolvePlatformKit(
          kits: bothKits,
          environment: environmentFor(TargetPlatform.android, isWeb: true),
        ).id,
        PlatformKitId.material,
      );
      expect(
        resolvePlatformKit(
          kits: bothKits,
          environment: environmentFor(TargetPlatform.iOS, isWeb: true),
        ).id,
        PlatformKitId.cupertino,
      );
    });
  });

  group('PlatformKit', () {
    test('returns the first assignable capability', () {
      const PlatformKit kit = PlatformKit(
        id: PlatformKitId('sample'),
        capabilities: <Object>['first-string', 7, 'second-string'],
      );
      expect(kit.capability<String>(), 'first-string');
      expect(kit.capability<int>(), 7);
      expect(kit.capability<double>(), isNull);
    });
  });
}
