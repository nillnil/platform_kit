# platform_kit_core

Core semantic widgets, kit contracts, platform resolution, and the
`PlatformApp` / `PlatformHost` entry points for PlatformKit.

Most applications should depend on the aggregate [`platform_kit`](../platform_kit)
package instead of importing core directly. Kit authors import the narrower
`package:platform_kit_core/kit.dart` entry point.

## What is included

- Platform resolution with `resolvePlatformKit` and `PlatformEnvironment`.
- The `PlatformKit` capability container and the `PlatformCapabilityMissing`
  error type.
- Eight semantic controls: `PlatformButton`, `PlatformIconButton`,
  `PlatformTextField`, `PlatformSwitch`, `PlatformSlider`, `PlatformCheckbox`,
  `PlatformActivityIndicator`, and `PlatformAppBar`.
- `overrides` on every semantic control and both overlays, using the ten core
  `Platform*Options` classes (`transform` plus native hooks).
- Overlay helpers `showPlatformDialog` and `showPlatformActionSheet`, including
  return values, disabled actions, and barrier dismissal.
- The `PlatformApp` / `PlatformApp.router` application shell entry and the
  `PlatformHost` integration entry for existing applications.

## Installation

> **Release status:** v0.1.0 is implemented in this repository but has not
> been published to pub or a mirror yet. Until release, depend on it through
> the workspace, a path dependency, or a Git dependency; `flutter pub add`
> applies once the package is published.

```sh
flutter pub add platform_kit_core
```

Core only depends on the Flutter SDK. A working app also needs a kit such as
`platform_kit_material`, `platform_kit_cupertino`, or the all-in-one
`platform_kit` package.

## Entry points

```dart
import 'package:platform_kit_core/platform_kit_core.dart';
import 'package:platform_kit_core/kit.dart';
```

`kit.dart` contains the contracts used to implement a custom kit and does not
export `PlatformApp` or `PlatformHost`.

## Documentation

See the repository documentation for architecture, integration guidance, and
custom kit examples:
<https://github.com/nillnil/platform_kit>.

## License

MIT. See `LICENSE`.
