// ignore_for_file: deprecated_member_use

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';
import 'package:platform_kit_material/platform_kit_material.dart';

const List<PlatformKit> contractKits = <PlatformKit>[
  MaterialKit(),
  CupertinoKit(),
];

/// Hosts [body] under a kit without using [PlatformApp], so tests exercise the
/// kit scope and each semantic widget in isolation.
Widget contractHost(PlatformKit kit, Widget body) {
  final Widget content = SafeArea(
    child: Center(
      child: Padding(padding: const EdgeInsets.all(24), child: body),
    ),
  );
  if (kit.id == PlatformKitId.material) {
    return MaterialApp(
      home: PlatformKitScope(
        kit: kit,
        child: Scaffold(body: content),
      ),
    );
  }
  if (kit.id == PlatformKitId.cupertino) {
    return CupertinoApp(
      home: PlatformKitScope(kit: kit, child: content),
    );
  }
  throw StateError('Unexpected kit ${kit.id.value}');
}
