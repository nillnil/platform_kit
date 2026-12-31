import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';
import 'package:platform_kit_material/platform_kit_material.dart';

const PlatformKit materialKit = MaterialKit();
const PlatformKit cupertinoKit = CupertinoKit();
const List<PlatformKit> bothKits = <PlatformKit>[materialKit, cupertinoKit];

final class _TestKit extends PlatformKit {
  const _TestKit({
    super.id,
    this.accepts = false,
    this.matches = const <TargetPlatform>{},
  });

  final bool accepts;
  final Set<TargetPlatform> matches;

  @override
  bool supports() => accepts || matches.contains(defaultTargetPlatform);
}

void main() {
  setUp(() {
    debugDefaultTargetPlatformOverride = null;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  group('resolvePlatformKit', () {
    test('built-in kits decide supports() from the current platform', () {
      expect(materialKit.id, PlatformKitIds.material);
      expect(cupertinoKit.id, PlatformKitIds.cupertino);
      for (final TargetPlatform platform in <TargetPlatform>[
        TargetPlatform.android,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(materialKit.supports(), isTrue, reason: '$platform');
        expect(cupertinoKit.supports(), isFalse, reason: '$platform');
      }
      for (final TargetPlatform platform in <TargetPlatform>[
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(cupertinoKit.supports(), isTrue, reason: '$platform');
        expect(materialKit.supports(), isFalse, reason: '$platform');
      }
    });

    test('matches native platforms through parameterless supports', () {
      for (final TargetPlatform platform in <TargetPlatform>[
        TargetPlatform.android,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        final PlatformKit kit = resolvePlatformKit(kits: bothKits);
        expect(kit.id, PlatformKitIds.material, reason: '$platform');
      }
      for (final TargetPlatform platform in <TargetPlatform>[
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        final PlatformKit kit = resolvePlatformKit(kits: bothKits);
        expect(kit.id, PlatformKitIds.cupertino, reason: '$platform');
      }
    });

    test('uses the first kit that supports the current platform', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const PlatformKit brandKit = _TestKit(
        id: 'coloros',
        matches: <TargetPlatform>{TargetPlatform.android},
      );
      expect(
        resolvePlatformKit(kits: const <PlatformKit>[brandKit, materialKit]),
        same(brandKit),
      );
      expect(
        resolvePlatformKit(kits: const <PlatformKit>[materialKit, brandKit]),
        same(materialKit),
      );

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(
        resolvePlatformKit(
          kits: const <PlatformKit>[brandKit, materialKit, cupertinoKit],
        ),
        same(cupertinoKit),
      );
    });

    test('a kit can decide from its own configuration without arguments', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const PlatformKit enabledColorKit = _TestKit(
        id: 'coloros-enabled',
        accepts: true,
      );
      const PlatformKit disabledColorKit = _TestKit(
        id: 'coloros-disabled',
        accepts: false,
      );
      expect(
        resolvePlatformKit(
          kits: const <PlatformKit>[enabledColorKit, materialKit],
        ),
        same(enabledColorKit),
      );
      expect(
        resolvePlatformKit(
          kits: const <PlatformKit>[disabledColorKit, materialKit],
        ),
        same(materialKit),
      );
    });

    test('explicit resolve can select a branded kit on Android', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const PlatformKit brandKit = _TestKit(id: 'hyperos');
      int calls = 0;
      final PlatformKit result = resolvePlatformKit(
        kits: const <PlatformKit>[materialKit, cupertinoKit],
        resolve: () {
          calls++;
          return brandKit;
        },
      );
      expect(result, same(brandKit));
      expect(calls, 1);
    });

    test('null resolver result continues to kit supports checks', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      final PlatformKit result = resolvePlatformKit(
        kits: bothKits,
        resolve: () => null,
      );
      expect(result.id, PlatformKitIds.cupertino);
    });

    test('uses the unique kit when no kit supports the platform', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(
        resolvePlatformKit(kits: <PlatformKit>[cupertinoKit]).id,
        PlatformKitIds.cupertino,
      );
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(
        resolvePlatformKit(kits: <PlatformKit>[materialKit]).id,
        PlatformKitIds.material,
      );
    });

    test('uses fallback before the single-kit rule', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      const PlatformKit fallbackKit = _TestKit(id: 'custom-fallback');
      expect(
        resolvePlatformKit(
          kits: <PlatformKit>[materialKit],
          fallback: fallbackKit,
        ),
        same(fallbackKit),
      );
    });

    test('supporting kits win over fallback', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      const PlatformKit fallbackKit = _TestKit(id: 'custom-fallback');
      expect(
        resolvePlatformKit(kits: bothKits, fallback: fallbackKit).id,
        PlatformKitIds.cupertino,
      );
    });

    test('throws a diagnostic StateError when no kit matches', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const PlatformKit custom = _TestKit(id: 'custom');
      expect(
        () =>
            resolvePlatformKit(kits: const <PlatformKit>[cupertinoKit, custom]),
        throwsA(
          isA<StateError>().having(
            (StateError error) => error.message,
            'message',
            allOf(
              contains('cupertino'),
              contains('custom'),
              contains('android'),
              contains('supports'),
              contains('resolve'),
              contains('fallback'),
            ),
          ),
        ),
      );
    });

    test('prefers a custom resolve result over supports and fallback', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const PlatformKit custom = _TestKit(id: 'custom');
      const PlatformKit fallbackKit = _TestKit(id: 'fallback');
      final PlatformKit result = resolvePlatformKit(
        kits: bothKits,
        fallback: fallbackKit,
        resolve: () => custom,
      );
      expect(result, same(custom));
    });

    test('rejects empty kits and allows duplicate ids', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(
        () => resolvePlatformKit(kits: const <PlatformKit>[]),
        throwsArgumentError,
      );
      const PlatformKit duplicate = _TestKit(
        id: PlatformKitIds.material,
        matches: <TargetPlatform>{TargetPlatform.android},
      );
      expect(
        resolvePlatformKit(kits: const <PlatformKit>[materialKit, duplicate]),
        same(materialKit),
      );
    });

    test('PlatformKit ids are optional and diagnostics use runtimeType', () {
      const PlatformKit kit = _TestKit();
      expect(kit.id, isNull);
      expect(kit.diagnosticName, isNotEmpty);
      expect(kit.capability<PlatformAppShell>(), isNull);
    });
  });
}
