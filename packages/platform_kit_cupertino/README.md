# platform_kit_cupertino

Cupertino implementations for PlatformKit: `CupertinoKit`,
`CupertinoAppShell`, eight control builders, their `Cupertino*Options` classes,
and two overlay presenters.

## Installation

> **Release status:** v0.2.0 is implemented in this repository but has not
> been published to pub or a mirror yet. Until release, depend on it through
> the workspace, a path dependency, or a Git dependency; `flutter pub add`
> applies once the package is published.

```sh
flutter pub add platform_kit_cupertino
```

Use this package when your application should only ship the Cupertino kit. It
re-exports the application-level API from `platform_kit_core`.

The Cupertino implementation uses Flutter's standalone `cupertino_ui` package.
Add `cupertino_ui` as a direct dependency if application code imports
`package:cupertino_ui/cupertino_ui.dart` for native widgets or
`CupertinoThemeData`.

Each component and overlay supports per-call `overrides`, for example
`CupertinoButtonOptions(transform: ...)` or
`CupertinoActionSheetOptions(present: ...)`.

`CupertinoKit` accepts `theme: CupertinoThemeData(...)`, and can be subclassed
to override individual capability getters:

```dart
final class CompanyCupertinoKit extends CupertinoKit {
  const CompanyCupertinoKit({super.theme});

  @override
  PlatformButtonBuilder get buttonBuilder =>
      const CompanyCupertinoButtonBuilder();
}
```

## Usage

```dart
import 'package:flutter/widgets.dart';
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';

void main() {
  runApp(
    const PlatformApp(
      kits: <PlatformKit>[CupertinoKit()],
      home: Center(child: PlatformButton(label: 'Continue')),
    ),
  );
}
```

Use `PlatformHost` instead of `PlatformApp` to integrate PlatformKit controls into
an existing `CupertinoApp` without replacing the application root. Use the
aggregate `platform_kit` package when both Cupertino and Material kits are
needed.

## Documentation

See the repository documentation for the full API, theming, localization, and
overflow guidance: <https://github.com/nillnil/platform_kit>.

## License

MIT. See `LICENSE`.
