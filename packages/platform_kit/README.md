# platform_kit

The default one-dependency entry for PlatformKit. It exports the semantic API
from `platform_kit_core` together with `MaterialKit`, `CupertinoKit`, their app
shells, their eight control builders and two overlay presenters per kit, and
the matching `Options` classes for per-call `overrides`.

## Installation

> **Release status:** v0.1.0 is implemented in this repository but has not
> been published to pub or a mirror yet. Until release, depend on it through
> the workspace, a path dependency, or a Git dependency; `flutter pub add`
> applies once the package is published.

```sh
flutter pub add platform_kit
```

## Usage

```dart
import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';

void main() {
  runApp(
    const PlatformApp(
      kits: <PlatformKit>[MaterialKit(), CupertinoKit()],
      home: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PlatformButton(label: 'Continue'),
            PlatformSwitch(value: true, onChanged: null),
          ],
        ),
      ),
    ),
  );
}
```

`PlatformApp` resolves a kit from the current platform, or from an explicit
`environment`, `resolve`, or `fallback`. For gradual adoption inside an
existing app, wrap the relevant subtree in `PlatformHost`.

To depend on only one visual kit, use `platform_kit_material` or
`platform_kit_cupertino` instead.

## Documentation

See the repository documentation for API guides and examples:
<https://github.com/nillnil/platform_kit>.

## License

MIT. See `LICENSE`.
