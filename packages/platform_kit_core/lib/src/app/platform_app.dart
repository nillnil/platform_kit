import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import '../foundation/platform_types.dart';
import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';
import '../resolution/platform_resolver.dart';

/// The kit-selecting application entry point.
///
/// Resolves one [PlatformKit], then asks its [PlatformAppShell] to construct a
/// native app such as `MaterialApp` or `CupertinoApp`.
class PlatformApp extends StatefulWidget {
  const PlatformApp({
    super.key,
    required this.kits,
    this.resolve,
    this.fallback,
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
    this.themeMode = PlatformThemeMode.system,
  }) : routerConfig = null;

  const PlatformApp.router({
    super.key,
    required this.kits,
    this.resolve,
    this.fallback,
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
    this.themeMode = PlatformThemeMode.system,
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
  final PlatformThemeMode themeMode;

  @override
  State<PlatformApp> createState() => _PlatformAppState();
}

class _PlatformAppState extends State<PlatformApp> {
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
  void didUpdateWidget(covariant PlatformApp oldWidget) {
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
    final PlatformAppShell? shell = kit.appShell;
    if (shell == null) {
      throw PlatformCapabilityMissing(kit, PlatformAppShell);
    }
    final PlatformAppSpec spec = PlatformAppSpec(
      title: widget.title,
      home: widget.home,
      routes: widget.routes,
      initialRoute: widget.initialRoute,
      onGenerateRoute: widget.onGenerateRoute,
      onGenerateInitialRoutes: widget.onGenerateInitialRoutes,
      onUnknownRoute: widget.onUnknownRoute,
      navigatorKey: widget.navigatorKey,
      navigatorObservers: widget.navigatorObservers,
      builder: widget.builder,
      locale: widget.locale,
      localizationsDelegates: widget.localizationsDelegates,
      supportedLocales: widget.supportedLocales,
      localeListResolutionCallback: widget.localeListResolutionCallback,
      localeResolutionCallback: widget.localeResolutionCallback,
      debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
      restorationScopeId: widget.restorationScopeId,
      routerConfig: widget.routerConfig,
      themeMode: widget.themeMode,
    );
    return PlatformKitScope(
      kit: kit,
      child: Builder(
        builder: (BuildContext context) => shell.buildApp(context, spec),
      ),
    );
  }
}
