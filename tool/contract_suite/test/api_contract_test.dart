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
        expect(
          kit.capability<PlatformAppBarBuilder>(),
          isA<PlatformAppBarBuilder>(),
        );
        expect(
          kit.capability<PlatformCheckboxBuilder>(),
          isA<PlatformCheckboxBuilder>(),
        );
        expect(kit.capabilities, hasLength(11));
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

    test('exports per-kit options that extend the core contracts', () {
      expect(const MaterialButtonOptions(), isA<PlatformButtonOptions>());
      expect(
        const MaterialIconButtonOptions(),
        isA<PlatformIconButtonOptions>(),
      );
      expect(const MaterialTextFieldOptions(), isA<PlatformTextFieldOptions>());
      expect(const MaterialSwitchOptions(), isA<PlatformSwitchOptions>());
      expect(const MaterialSliderOptions(), isA<PlatformSliderOptions>());
      expect(
        const MaterialActivityIndicatorOptions(),
        isA<PlatformActivityIndicatorOptions>(),
      );
      expect(const MaterialAppBarOptions(), isA<PlatformAppBarOptions>());
      expect(const MaterialCheckboxOptions(), isA<PlatformCheckboxOptions>());
      expect(
        const MaterialDialogOptions<void>(),
        isA<PlatformDialogOptions<void>>(),
      );
      expect(
        const MaterialActionSheetOptions<void>(),
        isA<PlatformActionSheetOptions<void>>(),
      );

      expect(const CupertinoButtonOptions(), isA<PlatformButtonOptions>());
      expect(
        const CupertinoIconButtonOptions(),
        isA<PlatformIconButtonOptions>(),
      );
      expect(
        const CupertinoTextFieldOptions(),
        isA<PlatformTextFieldOptions>(),
      );
      expect(const CupertinoSwitchOptions(), isA<PlatformSwitchOptions>());
      expect(const CupertinoSliderOptions(), isA<PlatformSliderOptions>());
      expect(
        const CupertinoActivityIndicatorOptions(),
        isA<PlatformActivityIndicatorOptions>(),
      );
      expect(const CupertinoAppBarOptions(), isA<PlatformAppBarOptions>());
      expect(const CupertinoCheckboxOptions(), isA<PlatformCheckboxOptions>());
      expect(
        const CupertinoDialogOptions<void>(),
        isA<PlatformDialogOptions<void>>(),
      );
      expect(
        const CupertinoActionSheetOptions<void>(),
        isA<PlatformActionSheetOptions<void>>(),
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
      expect(
        material.capability<PlatformAppBarBuilder>(),
        isA<MaterialAppBarBuilder>(),
      );
      expect(
        material.capability<PlatformCheckboxBuilder>(),
        isA<MaterialCheckboxBuilder>(),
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
      expect(
        cupertino.capability<PlatformAppBarBuilder>(),
        isA<CupertinoAppBarBuilder>(),
      );
      expect(
        cupertino.capability<PlatformCheckboxBuilder>(),
        isA<CupertinoCheckboxBuilder>(),
      );
    });
  });
}
