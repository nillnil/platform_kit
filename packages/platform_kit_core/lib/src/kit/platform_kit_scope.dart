import 'package:flutter/widgets.dart';

import 'platform_kit.dart';

/// Provides the selected kit to semantic widgets and overlay functions.
class PlatformKitScope extends InheritedWidget {
  const PlatformKitScope({super.key, required this.kit, required super.child});

  final PlatformKit kit;

  /// Returns the nearest scope, throwing a diagnostic error when absent.
  static PlatformKit of(BuildContext context) {
    final PlatformKitScope? scope = context
        .dependOnInheritedWidgetOfExactType<PlatformKitScope>();
    if (scope == null) {
      throw FlutterError(
        'PlatformKitScope.of(context) 找不到 PlatformKitScope。'
        '请在子树上方使用 PlatformApp、PlatformHost，或直接注入 PlatformKitScope。',
      );
    }
    return scope.kit;
  }

  /// Returns the nearest scope, or null when no scope is present.
  static PlatformKit? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PlatformKitScope>()?.kit;
  }

  @override
  bool updateShouldNotify(PlatformKitScope oldWidget) {
    return kit != oldWidget.kit;
  }
}
