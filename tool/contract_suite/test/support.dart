import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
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
  if (kit.id == PlatformKitIds.material) {
    return MaterialApp(
      home: PlatformKitScope(
        kit: kit,
        child: Scaffold(body: content),
      ),
    );
  }
  if (kit.id == PlatformKitIds.cupertino) {
    return CupertinoApp(
      home: PlatformKitScope(kit: kit, child: content),
    );
  }
  throw StateError('Unexpected kit ${kit.diagnosticName}');
}
