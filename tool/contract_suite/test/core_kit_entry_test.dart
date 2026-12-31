import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_core/kit.dart';

final class _CustomKit extends PlatformKit {
  const _CustomKit({this.enabled = true}) : super(id: 'custom');

  final bool enabled;

  @override
  bool supports() => enabled;

  @override
  PlatformAppShell get appShell => const _CustomShell();

  @override
  PlatformButtonBuilder get buttonBuilder => const _CustomButtonBuilder();

  @override
  List<PlatformHostWrapper> get hostWrappers => const <PlatformHostWrapper>[
    _CustomHostWrapper(),
  ];
}

final class _CustomShell implements PlatformAppShell {
  const _CustomShell();

  @override
  Widget buildApp(BuildContext context, PlatformAppSpec spec) {
    return Text(spec.title ?? 'Custom kit');
  }
}

final class _CustomButtonBuilder implements PlatformButtonBuilder {
  const _CustomButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    return Text(spec.label);
  }
}

final class _CustomHostWrapper implements PlatformHostWrapper {
  const _CustomHostWrapper();

  @override
  Widget wrapHost(BuildContext context, Widget child) => child;
}

void main() {
  test('kit.dart is sufficient for a custom kit author', () {
    const _CustomKit kit = _CustomKit();
    expect(kit.id, 'custom');
    expect(kit.capability<PlatformAppShell>(), isA<_CustomShell>());
    expect(
      kit.capability<PlatformButtonBuilder>(),
      isA<_CustomButtonBuilder>(),
    );
    expect(kit.capability<PlatformHostWrapper>(), isA<_CustomHostWrapper>());
    expect(kit.capabilities, hasLength(3));
    expect(kit.capabilities.first, isA<_CustomShell>());
    expect(kit.capabilities.last, isA<_CustomHostWrapper>());
    expect(kit.supports(), isTrue);
    expect(const _CustomKit(enabled: false).supports(), isFalse);
  });

  test('an empty kit starts without any capability', () {
    const _BareKit bare = _BareKit();
    expect(bare.capabilities, isEmpty);
    expect(bare.appShell, isNull);
    expect(bare.hostWrappers, isEmpty);
  });
}

final class _BareKit extends PlatformKit {
  const _BareKit();

  @override
  bool supports() => false;
}
