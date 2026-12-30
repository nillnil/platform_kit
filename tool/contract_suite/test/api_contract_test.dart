import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit/platform_kit.dart';

void main() {
  group('aggregate package', () {
    test('exports both first-party kits and every required capability', () {
      for (final PlatformKit kit in const <PlatformKit>[
        MaterialKit(),
        CupertinoKit(),
      ]) {
        expect(kit.capability<PlatformAppShell>(), isA<PlatformAppShell>());
        expect(
          kit.capability<PlatformButtonBuilder>(),
          isA<PlatformButtonBuilder>(),
        );
        expect(
          kit.capability<PlatformIconButtonBuilder>(),
          isA<PlatformIconButtonBuilder>(),
        );
        expect(
          kit.capability<PlatformTextFieldBuilder>(),
          isA<PlatformTextFieldBuilder>(),
        );
        expect(
          kit.capability<PlatformSwitchBuilder>(),
          isA<PlatformSwitchBuilder>(),
        );
        expect(
          kit.capability<PlatformSliderBuilder>(),
          isA<PlatformSliderBuilder>(),
        );
        expect(
          kit.capability<PlatformActivityIndicatorBuilder>(),
          isA<PlatformActivityIndicatorBuilder>(),
        );
        expect(
          kit.capability<PlatformDialogPresenter>(),
          isA<PlatformDialogPresenter>(),
        );
        expect(
          kit.capability<PlatformActionSheetPresenter>(),
          isA<PlatformActionSheetPresenter>(),
        );
        expect(kit.capabilities, hasLength(9));
      }
    });

    test('preserves stable kit identifiers', () {
      expect(const MaterialKit().id, PlatformKitId.material);
      expect(const MaterialKit().id.value, 'material');
      expect(const CupertinoKit().id, PlatformKitId.cupertino);
      expect(const CupertinoKit().id.value, 'cupertino');
      expect(const MaterialKit().id, isNot(const CupertinoKit().id));
    });

    test('exposes concrete app shells for both kits', () {
      expect(
        const MaterialKit().capability<PlatformAppShell>(),
        isA<MaterialAppShell>(),
      );
      expect(
        const CupertinoKit().capability<PlatformAppShell>(),
        isA<CupertinoAppShell>(),
      );
    });

    test('exposes concrete first-party capability implementations', () {
      const MaterialKit material = MaterialKit();
      expect(
        material.capability<PlatformButtonBuilder>(),
        isA<MaterialButtonBuilder>(),
      );
      expect(
        material.capability<PlatformIconButtonBuilder>(),
        isA<MaterialIconButtonBuilder>(),
      );
      expect(
        material.capability<PlatformTextFieldBuilder>(),
        isA<MaterialTextFieldBuilder>(),
      );
      expect(
        material.capability<PlatformSwitchBuilder>(),
        isA<MaterialSwitchBuilder>(),
      );
      expect(
        material.capability<PlatformSliderBuilder>(),
        isA<MaterialSliderBuilder>(),
      );
      expect(
        material.capability<PlatformActivityIndicatorBuilder>(),
        isA<MaterialActivityIndicatorBuilder>(),
      );
      expect(
        material.capability<PlatformDialogPresenter>(),
        isA<MaterialDialogPresenter>(),
      );
      expect(
        material.capability<PlatformActionSheetPresenter>(),
        isA<MaterialActionSheetPresenter>(),
      );

      const CupertinoKit cupertino = CupertinoKit();
      expect(
        cupertino.capability<PlatformButtonBuilder>(),
        isA<CupertinoButtonBuilder>(),
      );
      expect(
        cupertino.capability<PlatformIconButtonBuilder>(),
        isA<CupertinoIconButtonBuilder>(),
      );
      expect(
        cupertino.capability<PlatformTextFieldBuilder>(),
        isA<CupertinoTextFieldBuilder>(),
      );
      expect(
        cupertino.capability<PlatformSwitchBuilder>(),
        isA<CupertinoSwitchBuilder>(),
      );
      expect(
        cupertino.capability<PlatformSliderBuilder>(),
        isA<CupertinoSliderBuilder>(),
      );
      expect(
        cupertino.capability<PlatformActivityIndicatorBuilder>(),
        isA<CupertinoActivityIndicatorBuilder>(),
      );
      expect(
        cupertino.capability<PlatformDialogPresenter>(),
        isA<CupertinoDialogPresenter>(),
      );
      expect(
        cupertino.capability<PlatformActionSheetPresenter>(),
        isA<CupertinoActionSheetPresenter>(),
      );
    });
  });
}
