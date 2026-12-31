import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';

import 'gallery_page.dart';

class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key, this.previewKit, this.useHost = false});

  /// Forces a specific kit for previews. When null, each kit's `supports()`
  /// decides which implementation is selected.
  final PlatformKit? previewKit;
  final bool useHost;

  static const List<Locale> _supportedLocales = <Locale>[
    Locale('zh', 'CN'),
    Locale('en', 'US'),
  ];

  PlatformKitResolver? get _resolver {
    final PlatformKit? preview = previewKit;
    return preview == null ? null : () => preview;
  }

  @override
  Widget build(BuildContext context) {
    if (useHost) {
      return MaterialApp(
        title: 'PlatformKit Gallery · Host',
        debugShowCheckedModeBanner: false,
        supportedLocales: _supportedLocales,
        home: PlatformHost(
          kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
          resolve: _resolver,
          child: const Scaffold(body: GalleryPage()),
        ),
      );
    }
    return PlatformApp(
      kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
      resolve: _resolver,
      title: 'PlatformKit Gallery',
      debugShowCheckedModeBanner: false,
      supportedLocales: _supportedLocales,
      home: const GalleryPage(),
    );
  }
}
