import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_core/platform_kit_core.dart';

const PlatformKit _materialKit = PlatformKit(
  id: PlatformKitId.material,
  capabilities: <Object>[],
);
const PlatformKit _cupertinoKit = PlatformKit(
  id: PlatformKitId.cupertino,
  capabilities: <Object>[],
);
const PlatformKit _customKit = PlatformKit(
  id: PlatformKitId('custom'),
  capabilities: <Object>[],
);
const List<PlatformKit> _bothKits = <PlatformKit>[_materialKit, _cupertinoKit];

PlatformEnvironment _environment(
  TargetPlatform platform, {
  bool isWeb = false,
}) {
  return PlatformEnvironment(platform: platform, isWeb: isWeb);
}

void main() {
  group('resolvePlatformKit', () {
    test('maps every TargetPlatform to the documented preset', () {
      for (final TargetPlatform platform in TargetPlatform.values) {
        final bool expectsCupertino =
            platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
        final PlatformKit kit = resolvePlatformKit(
          kits: _bothKits,
          environment: _environment(platform),
        );
        expect(
          kit.id,
          expectsCupertino ? PlatformKitId.cupertino : PlatformKitId.material,
          reason: '$platform',
        );
      }
    });

    test('web environments keep the host platform preset', () {
      for (final TargetPlatform platform in TargetPlatform.values) {
        final bool expectsCupertino =
            platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
        expect(
          resolvePlatformKit(
            kits: _bothKits,
            environment: _environment(platform, isWeb: true),
          ).id,
          expectsCupertino ? PlatformKitId.cupertino : PlatformKitId.material,
          reason: '$platform web',
        );
      }
    });

    test(
      'explicit resolve wins, receives the environment, and null falls back',
      () {
        PlatformEnvironment? received;
        final PlatformKit overridden = resolvePlatformKit(
          kits: _bothKits,
          fallback: _customKit,
          environment: _environment(TargetPlatform.android, isWeb: true),
          resolve: (PlatformEnvironment env) {
            received = env;
            return _customKit;
          },
        );
        expect(overridden, same(_customKit));
        expect(received, _environment(TargetPlatform.android, isWeb: true));

        expect(
          resolvePlatformKit(
            kits: _bothKits,
            resolve: (PlatformEnvironment env) => null,
            environment: _environment(TargetPlatform.iOS),
          ).id,
          PlatformKitId.cupertino,
        );
      },
    );

    test(
      'uses fallback before the single-kit rule and handles missing presets',
      () {
        expect(
          resolvePlatformKit(
            kits: const <PlatformKit>[_materialKit],
            fallback: _customKit,
            environment: _environment(TargetPlatform.iOS),
          ),
          same(_customKit),
        );
        expect(
          resolvePlatformKit(
            kits: const <PlatformKit>[_cupertinoKit],
            environment: _environment(TargetPlatform.android),
          ).id,
          PlatformKitId.cupertino,
        );
      },
    );

    test('preset wins over fallback and throws a diagnostic for ambiguity', () {
      expect(
        resolvePlatformKit(
          kits: _bothKits,
          fallback: _customKit,
          environment: _environment(TargetPlatform.macOS),
        ).id,
        PlatformKitId.cupertino,
      );
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[_cupertinoKit, _customKit],
          environment: _environment(TargetPlatform.android),
        ),
        throwsA(
          isA<StateError>().having(
            (StateError error) => error.message,
            'message',
            allOf(
              contains('material'),
              contains('cupertino'),
              contains('custom'),
              contains('resolve'),
              contains('fallback'),
            ),
          ),
        ),
      );
    });

    test('rejects empty kits and duplicate ids', () {
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[],
          environment: _environment(TargetPlatform.android),
        ),
        throwsArgumentError,
      );
      const PlatformKit duplicate = PlatformKit(
        id: PlatformKitId.material,
        capabilities: <Object>[],
      );
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[_materialKit, duplicate],
          environment: _environment(TargetPlatform.android),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (ArgumentError error) => error.message,
            'message',
            contains('重复'),
          ),
        ),
      );
    });

    test('captures the current environment when none is provided', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final PlatformEnvironment current = PlatformEnvironment.current();
      expect(current.platform, TargetPlatform.iOS);
      expect(resolvePlatformKit(kits: _bothKits).id, PlatformKitId.cupertino);
    });
  });

  group('PlatformEnvironment and PlatformKit', () {
    test('environment is a value object', () {
      expect(
        _environment(TargetPlatform.iOS, isWeb: true),
        _environment(TargetPlatform.iOS, isWeb: true),
      );
      expect(
        _environment(TargetPlatform.iOS).hashCode,
        _environment(TargetPlatform.iOS).hashCode,
      );
      expect(
        _environment(TargetPlatform.iOS),
        isNot(_environment(TargetPlatform.iOS, isWeb: true)),
      );
    });

    test(
      'capability returns the first assignable value and ignores order gaps',
      () {
        const PlatformKit kit = PlatformKit(
          id: PlatformKitId('sample'),
          capabilities: <Object>['first-string', 7, 'second-string'],
        );
        expect(kit.capability<String>(), 'first-string');
        expect(kit.capability<int>(), 7);
        expect(kit.capability<double>(), isNull);
      },
    );

    test('kit ids compare by value and expose useful diagnostics', () {
      expect(const PlatformKitId('material'), PlatformKitId.material);
      expect(const PlatformKitId('other'), isNot(PlatformKitId.material));
      expect(PlatformKitId.material.value, 'material');
      expect(
        PlatformCapabilityMissing(
          PlatformKitId.material,
          PlatformAppShell,
        ).toString(),
        allOf(
          contains('material'),
          contains('PlatformAppShell'),
          contains('PlatformHost'),
        ),
      );
    });
  });
}
