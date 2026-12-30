import 'package:flutter/material.dart' show MaterialApp, Scaffold;
import 'package:flutter/widgets.dart';
import 'package:platform_kit/platform_kit.dart';

import 'gallery_page.dart';

class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key, this.environment, this.useHost = false});

  final PlatformEnvironment? environment;
  final bool useHost;

  static const List<Locale> _supportedLocales = <Locale>[
    Locale('zh', 'CN'),
    Locale('en', 'US'),
  ];

  @override
  Widget build(BuildContext context) {
    if (useHost) {
      return MaterialApp(
        title: 'PlatformKit Gallery · Host',
        debugShowCheckedModeBanner: false,
        supportedLocales: _supportedLocales,
        home: PlatformHost(
          kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
          environment: environment,
          child: const Scaffold(body: GalleryPage()),
        ),
      );
    }
    return PlatformApp(
      kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
      environment: environment,
      title: 'PlatformKit Gallery',
      debugShowCheckedModeBanner: false,
      supportedLocales: _supportedLocales,
      home: const GalleryPage(),
    );
  }
}
