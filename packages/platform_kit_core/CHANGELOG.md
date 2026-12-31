## 0.2.0

* Reworks platform selection around each kit's parameterless `supports()` and
  removes platform-id presets and `PlatformKit.platforms`. `PlatformKit`
  remains subclass-friendly with capability getters, optional diagnostic
  `id`, and `hostWrappers`; adds `PlatformThemeMode` /
  `PlatformApp.themeMode`.
* Targets Flutter >= 3.47.0 and Dart ^3.13.0; depends on `cupertino_ui` only
  for the `ObstructingPreferredSizeWidget` interface implemented by
  `PlatformAppBar`.

## 0.1.0

* Initial implementation of platform resolution, kit capability contracts,
  semantic controls, overlays, and the `PlatformApp` / `PlatformHost` entries.
* Adds eight semantic controls including `PlatformCheckbox` and
  `PlatformAppBar`, plus per-call `overrides` with ten `Platform*Options`
  classes supporting `transform` and native hooks.
