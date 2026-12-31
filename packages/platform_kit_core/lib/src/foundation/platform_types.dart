import 'package:flutter/foundation.dart';

/// The visual prominence and intent of an adaptive button.
enum PlatformButtonVariant { primary, secondary, plain, destructive }

/// Relative size intent for an adaptive control.
enum PlatformControlSize { small, medium, large }

/// The semantic role of an action shown in an adaptive overlay.
enum PlatformActionRole { normal, primary, destructive, cancel }

/// The theme brightness requested from the active kit's app shell.
enum PlatformThemeMode { system, light, dark }

/// One action offered by an adaptive dialog or action sheet.
@immutable
final class PlatformAction<T> {
  const PlatformAction({
    required this.label,
    this.value,
    this.role = PlatformActionRole.normal,
    this.enabled = true,
  });

  /// The visible label of the action.
  final String label;

  /// The value used to complete the overlay future when this action is chosen.
  final T? value;

  /// The semantic and visual role of the action.
  final PlatformActionRole role;

  /// A disabled action is visible but cannot be chosen.
  final bool enabled;
}
