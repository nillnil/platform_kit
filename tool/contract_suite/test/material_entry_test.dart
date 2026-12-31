import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_material/platform_kit_material.dart';

void main() {
  test('material entry provides core application APIs and its kit', () {
    expect(PlatformApp, isNotNull);
    expect(PlatformHost, isNotNull);
    expect(PlatformButton, isNotNull);
    expect(showPlatformDialog, isNotNull);

    const MaterialKit kit = MaterialKit();
    expect(kit.id, PlatformKitIds.material);
    expect(kit.capability<PlatformAppShell>(), isA<MaterialAppShell>());
    expect(
      kit.capability<PlatformButtonBuilder>(),
      isA<MaterialButtonBuilder>(),
    );
    expect(
      kit.capability<PlatformIconButtonBuilder>(),
      isA<MaterialIconButtonBuilder>(),
    );
    expect(
      kit.capability<PlatformTextFieldBuilder>(),
      isA<MaterialTextFieldBuilder>(),
    );
    expect(
      kit.capability<PlatformSwitchBuilder>(),
      isA<MaterialSwitchBuilder>(),
    );
    expect(
      kit.capability<PlatformSliderBuilder>(),
      isA<MaterialSliderBuilder>(),
    );
    expect(
      kit.capability<PlatformActivityIndicatorBuilder>(),
      isA<MaterialActivityIndicatorBuilder>(),
    );
    expect(
      kit.capability<PlatformDialogPresenter>(),
      isA<MaterialDialogPresenter>(),
    );
    expect(
      kit.capability<PlatformActionSheetPresenter>(),
      isA<MaterialActionSheetPresenter>(),
    );
  });
}
