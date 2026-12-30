import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_core/kit.dart';

final class _CustomKit extends PlatformKit {
  const _CustomKit()
    : super(id: const PlatformKitId('custom'), capabilities: const <Object>[]);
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
    const _CustomKit bareKit = _CustomKit();
    expect(bareKit.id.value, 'custom');
    expect(bareKit.capabilities, isEmpty);

    const PlatformKit kit = PlatformKit(
      id: PlatformKitId('custom'),
      capabilities: <Object>[
        _CustomShell(),
        _CustomButtonBuilder(),
        _CustomHostWrapper(),
      ],
    );
    expect(kit.capability<PlatformAppShell>(), isA<_CustomShell>());
    expect(
      kit.capability<PlatformButtonBuilder>(),
      isA<_CustomButtonBuilder>(),
    );
    expect(kit.capability<PlatformHostWrapper>(), isA<_CustomHostWrapper>());
    expect(const _CustomKit(), isA<PlatformKit>());
  });
}
