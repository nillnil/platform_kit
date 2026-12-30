import 'package:flutter/widgets.dart';

import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';
import '../platform/platform_environment.dart';
import '../resolution/platform_resolver.dart';

/// Enables adaptive widgets inside an existing host app without replacing it.
///
/// Resolves one kit, wraps [child] with every [PlatformHostWrapper] in
/// capability order, and injects the selected kit through [PlatformKitScope].
class PlatformHost extends StatelessWidget {
  const PlatformHost({
    super.key,
    required this.kits,
    required this.child,
    this.resolve,
    this.fallback,
    this.environment,
  });

  final List<PlatformKit> kits;
  final Widget child;
  final PlatformKitResolver? resolve;
  final PlatformKit? fallback;
  final PlatformEnvironment? environment;

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = resolvePlatformKit(
      kits: kits,
      resolve: resolve,
      fallback: fallback,
      environment: environment,
    );
    return PlatformKitScope(
      kit: kit,
      child: Builder(
        builder: (BuildContext context) {
          Widget result = child;
          for (final Object capability in kit.capabilities) {
            if (capability is PlatformHostWrapper) {
              result = capability.wrapHost(context, result);
            }
          }
          return result;
        },
      ),
    );
  }
}
