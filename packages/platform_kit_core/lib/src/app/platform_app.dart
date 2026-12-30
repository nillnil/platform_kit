import 'package:flutter/widgets.dart';

import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';
import '../platform/platform_environment.dart';
import '../resolution/platform_resolver.dart';

/// The kit-selecting application entry point.
///
/// Resolves one [PlatformKit], then asks its [PlatformAppShell] to construct a
/// native app such as `MaterialApp` or `CupertinoApp`.
class PlatformApp extends StatelessWidget {
  const PlatformApp({
    super.key,
    required this.kits,
    this.resolve,
    this.fallback,
    this.environment,
    this.title,
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.navigatorKey,
    this.navigatorObservers = const <NavigatorObserver>[],
    this.builder,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.debugShowCheckedModeBanner = true,
    this.restorationScopeId,
  }) : routerConfig = null;

  const PlatformApp.router({
    super.key,
    required this.kits,
    this.resolve,
    this.fallback,
    this.environment,
    this.title,
    required RouterConfig<Object> routerConfig,
    this.builder,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.debugShowCheckedModeBanner = true,
    this.restorationScopeId,
  }) : routerConfig = routerConfig,
       home = null,
       routes = const <String, WidgetBuilder>{},
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorKey = null,
       navigatorObservers = const <NavigatorObserver>[];

  final List<PlatformKit> kits;
  final PlatformKitResolver? resolve;
  final PlatformKit? fallback;
  final PlatformEnvironment? environment;
  final String? title;
  final Widget? home;
  final Map<String, WidgetBuilder> routes;
  final String? initialRoute;
  final RouteFactory? onGenerateRoute;
  final InitialRouteListFactory? onGenerateInitialRoutes;
  final RouteFactory? onUnknownRoute;
  final GlobalKey<NavigatorState>? navigatorKey;
  final List<NavigatorObserver> navigatorObservers;
  final TransitionBuilder? builder;
  final Locale? locale;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final Iterable<Locale> supportedLocales;
  final LocaleListResolutionCallback? localeListResolutionCallback;
  final LocaleResolutionCallback? localeResolutionCallback;
  final bool debugShowCheckedModeBanner;
  final String? restorationScopeId;
  final RouterConfig<Object>? routerConfig;

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = resolvePlatformKit(
      kits: kits,
      resolve: resolve,
      fallback: fallback,
      environment: environment,
    );
    final PlatformAppShell? shell = kit.capability<PlatformAppShell>();
    if (shell == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformAppShell);
    }
    final PlatformAppSpec spec = PlatformAppSpec(
      title: title,
      home: home,
      routes: routes,
      initialRoute: initialRoute,
      onGenerateRoute: onGenerateRoute,
      onGenerateInitialRoutes: onGenerateInitialRoutes,
      onUnknownRoute: onUnknownRoute,
      navigatorKey: navigatorKey,
      navigatorObservers: navigatorObservers,
      builder: builder,
      locale: locale,
      localizationsDelegates: localizationsDelegates,
      supportedLocales: supportedLocales,
      localeListResolutionCallback: localeListResolutionCallback,
      localeResolutionCallback: localeResolutionCallback,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      restorationScopeId: restorationScopeId,
      routerConfig: routerConfig,
    );
    return PlatformKitScope(
      kit: kit,
      child: Builder(
        builder: (BuildContext context) => shell.buildApp(context, spec),
      ),
    );
  }
}
