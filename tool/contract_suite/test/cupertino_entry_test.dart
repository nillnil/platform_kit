import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';

void main() {
  test('cupertino entry provides core application APIs and its kit', () {
    expect(PlatformApp, isNotNull);
    expect(PlatformHost, isNotNull);
    expect(PlatformButton, isNotNull);
    expect(showPlatformDialog, isNotNull);

    const CupertinoKit kit = CupertinoKit();
    expect(kit.id, PlatformKitIds.cupertino);
    expect(kit.capability<PlatformAppShell>(), isA<CupertinoAppShell>());
    expect(
      kit.capability<PlatformButtonBuilder>(),
      isA<CupertinoButtonBuilder>(),
    );
    expect(
      kit.capability<PlatformIconButtonBuilder>(),
      isA<CupertinoIconButtonBuilder>(),
    );
    expect(
      kit.capability<PlatformTextFieldBuilder>(),
      isA<CupertinoTextFieldBuilder>(),
    );
    expect(
      kit.capability<PlatformSwitchBuilder>(),
      isA<CupertinoSwitchBuilder>(),
    );
    expect(
      kit.capability<PlatformSliderBuilder>(),
      isA<CupertinoSliderBuilder>(),
    );
    expect(
      kit.capability<PlatformActivityIndicatorBuilder>(),
      isA<CupertinoActivityIndicatorBuilder>(),
    );
    expect(
      kit.capability<PlatformDialogPresenter>(),
      isA<CupertinoDialogPresenter>(),
    );
    expect(
      kit.capability<PlatformActionSheetPresenter>(),
      isA<CupertinoActionSheetPresenter>(),
    );
  });
}
