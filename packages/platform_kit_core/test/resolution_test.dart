import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_core/platform_kit_core.dart';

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

final class _ShellKit extends PlatformKit {
  const _ShellKit();

  @override
  bool supports() => false;

  @override
  PlatformAppShell get appShell => const _Shell();
}

final class _Shell implements PlatformAppShell {
  const _Shell();

  @override
  Widget buildApp(BuildContext context, PlatformAppSpec spec) {
    return const SizedBox.shrink();
  }
}

const PlatformKit _materialKit = _TestKit(
  id: PlatformKitIds.material,
  matches: <TargetPlatform>{
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.fuchsia,
  },
);
const PlatformKit _cupertinoKit = _TestKit(
  id: PlatformKitIds.cupertino,
  matches: <TargetPlatform>{TargetPlatform.iOS, TargetPlatform.macOS},
);
const PlatformKit _customKit = _TestKit(id: 'custom');
const List<PlatformKit> _bothKits = <PlatformKit>[_materialKit, _cupertinoKit];

void main() {
  setUp(() {
    debugDefaultTargetPlatformOverride = null;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  group('resolvePlatformKit', () {
    test('matches supports() results against the current platform', () {
      for (final TargetPlatform platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        final bool expectsCupertino =
            platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
        final PlatformKit kit = resolvePlatformKit(kits: _bothKits);
        expect(
          kit.id,
          expectsCupertino ? PlatformKitIds.cupertino : PlatformKitIds.material,
          reason: '$platform',
        );
      }
    });

    test('first kit returning true wins when several supports() overlap', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const PlatformKit first = _TestKit(
        id: 'first-brand',
        matches: <TargetPlatform>{TargetPlatform.android},
      );
      const PlatformKit second = _TestKit(
        id: 'second-brand',
        matches: <TargetPlatform>{TargetPlatform.android},
      );
      expect(
        resolvePlatformKit(kits: const <PlatformKit>[first, second]),
        same(first),
      );
      expect(
        resolvePlatformKit(kits: const <PlatformKit>[second, first]),
        same(second),
      );
    });

    test('custom supports can depend on configuration without an argument', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const PlatformKit colorKit = _TestKit(id: 'coloros', accepts: true);
      const PlatformKit rejectedKit = _TestKit(id: 'disabled-brand');
      expect(
        resolvePlatformKit(kits: const <PlatformKit>[colorKit, _materialKit]),
        same(colorKit),
      );
      expect(
        resolvePlatformKit(
          kits: const <PlatformKit>[rejectedKit, _materialKit],
        ),
        same(_materialKit),
      );
    });

    test('supports() is decided by each kit without arguments', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(_materialKit.supports(), isTrue);
      expect(_cupertinoKit.supports(), isFalse);
      expect(_customKit.supports(), isFalse);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(_cupertinoKit.supports(), isTrue);
      expect(_materialKit.supports(), isFalse);
    });

    test('explicit resolve wins and null falls through to supports', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      int calls = 0;
      final PlatformKit overridden = resolvePlatformKit(
        kits: _bothKits,
        fallback: _customKit,
        resolve: () {
          calls++;
          return _customKit;
        },
      );
      expect(overridden, same(_customKit));
      expect(calls, 1);

      expect(
        resolvePlatformKit(kits: _bothKits, resolve: () => null).id,
        PlatformKitIds.cupertino,
      );
    });

    test('resolver can select a kit whose supports() is false', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      const PlatformKit colorKit = _TestKit(id: 'coloros');
      bool isColorOs = true;
      PlatformKit? select() {
        return isColorOs ? colorKit : null;
      }

      final PlatformKit selected = resolvePlatformKit(
        kits: const <PlatformKit>[colorKit, _materialKit],
        resolve: select,
      );
      expect(selected, same(colorKit));

      isColorOs = false;
      expect(
        resolvePlatformKit(
          kits: const <PlatformKit>[colorKit, _materialKit],
          resolve: select,
        ),
        same(_materialKit),
      );
    });

    test('supports() wins over fallback; fallback precedes single kit', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(
        resolvePlatformKit(
          kits: const <PlatformKit>[_cupertinoKit],
          fallback: _customKit,
        ),
        same(_cupertinoKit),
      );

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(
        resolvePlatformKit(
          kits: const <PlatformKit>[_cupertinoKit],
          fallback: _customKit,
        ),
        same(_customKit),
      );
      expect(
        resolvePlatformKit(kits: const <PlatformKit>[_cupertinoKit]),
        same(_cupertinoKit),
      );
    });

    test('throws a diagnostic when multiple kits have no match', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[_cupertinoKit, _customKit],
        ),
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
        resolvePlatformKit(kits: const <PlatformKit>[_materialKit, duplicate]),
        same(_materialKit),
      );
    });

    test('allows id-less kits and falls back to runtimeType diagnostics', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      const PlatformKit anonymous = _TestKit();
      expect(anonymous.id, isNull);
      expect(anonymous.diagnosticName, isNotEmpty);
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[anonymous, _materialKit],
        ),
        throwsA(
          isA<StateError>().having(
            (StateError error) => error.message,
            'message',
            contains(anonymous.diagnosticName),
          ),
        ),
      );
    });

    test('uses the current platform when reporting errors', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      expect(
        () => resolvePlatformKit(
          kits: const <PlatformKit>[_cupertinoKit, _customKit],
        ),
        throwsA(
          isA<StateError>().having(
            (StateError error) => error.message,
            'message',
            contains('linux'),
          ),
        ),
      );
    });
  });

  group('PlatformKit', () {
    test('exposes getter-based capabilities', () {
      const PlatformKit kit = _ShellKit();
      expect(kit.appShell, isA<_Shell>());
      expect(kit.capability<PlatformAppShell>(), same(kit.appShell));
      expect(kit.capability<double>(), isNull);
      expect(kit.supports(), isFalse);
    });

    test('ids are plain strings and errors use readable diagnostics', () {
      expect(PlatformKitIds.material, 'material');
      expect(PlatformKitIds.cupertino, 'cupertino');
      expect(
        PlatformCapabilityMissing(_materialKit, PlatformAppShell).toString(),
        allOf(
          contains('material'),
          contains('PlatformAppShell'),
          contains('PlatformHost'),
        ),
      );
      const PlatformKit anonymous = _TestKit();
      expect(
        PlatformCapabilityMissing(anonymous, PlatformAppShell).toString(),
        contains(anonymous.diagnosticName),
      );
    });
  });
}
