import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';

import 'src/gallery_app.dart';

/// Optional preview override:
/// `--dart-define=PLATFORM_KIT_PREVIEW=cupertino` or `material`.
const String _preview = String.fromEnvironment('PLATFORM_KIT_PREVIEW');

/// Set `--dart-define=PLATFORM_KIT_USE_HOST=true` to embed the gallery in an
/// existing Material host through [PlatformHost] instead of [PlatformApp].
const bool _useHost = bool.fromEnvironment('PLATFORM_KIT_USE_HOST');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final PlatformEnvironment? environment = switch (_preview) {
    'cupertino' => const PlatformEnvironment(platform: TargetPlatform.iOS),
    'material' => const PlatformEnvironment(platform: TargetPlatform.android),
    _ => null,
  };
  runApp(GalleryApp(environment: environment, useHost: _useHost));
}
