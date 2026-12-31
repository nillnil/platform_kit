# platform_kit_material

Material Design implementations for PlatformKit: `MaterialKit`,
`MaterialAppShell`, eight control builders, their `Material*Options` classes,
and two overlay presenters.

## Installation

> **Release status:** v0.2.0 is implemented in this repository but has not
> been published to pub or a mirror yet. Until release, depend on it through
> the workspace, a path dependency, or a Git dependency; `flutter pub add`
> applies once the package is published.

```sh
flutter pub add platform_kit_material
```

Use this package when your application should only ship the Material kit. It
re-exports the application-level API from `platform_kit_core`.

The Material implementation uses Flutter's standalone `material_ui` package.
Add `material_ui` as a direct dependency if application code imports
`package:material_ui/material_ui.dart` for native widgets or `ThemeData`.

Each component and overlay supports per-call `overrides`, for example
`MaterialButtonOptions(transform: ...)` or `MaterialDialogOptions(present: ...)`.

`MaterialKit` accepts `theme: ThemeData(...)` and `darkTheme: ThemeData(...)`,
and can be subclassed to override individual capability getters:

```dart
final class CompanyMaterialKit extends MaterialKit {
  const CompanyMaterialKit({super.theme, super.darkTheme});

  @override
  PlatformButtonBuilder get buttonBuilder => const CompanyButtonBuilder();
}
```

## Usage

```dart
import 'package:flutter/widgets.dart';
import 'package:platform_kit_material/platform_kit_material.dart';

void main() {
  runApp(
    const PlatformApp(
      kits: <PlatformKit>[MaterialKit()],
      home: Center(child: PlatformButton(label: 'Continue')),
    ),
  );
}
```

Use `PlatformHost` instead of `PlatformApp` to integrate PlatformKit controls into
an existing `MaterialApp` without replacing the application root. Use the
aggregate `platform_kit` package when both Material and Cupertino kits are
needed.

## Documentation

See the repository documentation for the full API, theming, localization, and
overflow guidance: <https://github.com/nillnil/platform_kit>.

## License

MIT. See `LICENSE`.
