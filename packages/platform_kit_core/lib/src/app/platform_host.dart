import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';
import '../resolution/platform_resolver.dart';

/// Enables adaptive widgets inside an existing host app without replacing it.
///
/// Resolves one kit, wraps [child] with every [PlatformHostWrapper] in kit
/// order, and injects the selected kit through [PlatformKitScope].
class PlatformHost extends StatefulWidget {
  const PlatformHost({
    super.key,
    required this.kits,
    required this.child,
    this.resolve,
    this.fallback,
  });

  final List<PlatformKit> kits;
  final Widget child;
  final PlatformKitResolver? resolve;
  final PlatformKit? fallback;

  @override
  State<PlatformHost> createState() => _PlatformHostState();
}

class _PlatformHostState extends State<PlatformHost> {
  late PlatformKit _kit;

  @override
  void initState() {
    super.initState();
    _kit = _resolveKit();
  }

  PlatformKit _resolveKit() {
    return resolvePlatformKit(
      kits: widget.kits,
      resolve: widget.resolve,
      fallback: widget.fallback,
    );
  }

  @override
  void didUpdateWidget(covariant PlatformHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool selectionChanged =
        oldWidget.fallback != widget.fallback ||
        oldWidget.resolve != widget.resolve ||
        !listEquals(oldWidget.kits, widget.kits);
    if (selectionChanged) {
      _kit = _resolveKit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = _kit;
    return PlatformKitScope(
      kit: kit,
      child: Builder(
        builder: (BuildContext context) {
          Widget result = widget.child;
          for (final PlatformHostWrapper wrapper in kit.hostWrappers) {
            result = wrapper.wrapHost(context, result);
          }
          return result;
        },
      ),
    );
  }
}
