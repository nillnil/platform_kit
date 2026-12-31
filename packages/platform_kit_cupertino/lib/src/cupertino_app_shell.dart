import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

/// Builds a `CupertinoApp` or `CupertinoApp.router` from an [PlatformAppSpec].
class CupertinoAppShell implements PlatformAppShell {
  const CupertinoAppShell({this.theme});

  /// The theme passed to `CupertinoApp.theme`.
  final CupertinoThemeData? theme;

  @override
  Widget buildApp(BuildContext context, PlatformAppSpec spec) {
    final RouterConfig<Object>? routerConfig = spec.routerConfig;
    if (routerConfig != null) {
      return CupertinoApp.router(
        title: spec.title ?? '',
        theme: theme,
        routerConfig: routerConfig,
        builder: spec.builder,
        locale: spec.locale,
        localizationsDelegates: spec.localizationsDelegates,
        supportedLocales: spec.supportedLocales,
        localeListResolutionCallback: spec.localeListResolutionCallback,
        localeResolutionCallback: spec.localeResolutionCallback,
        debugShowCheckedModeBanner: spec.debugShowCheckedModeBanner,
        restorationScopeId: spec.restorationScopeId,
      );
    }
    return CupertinoApp(
      title: spec.title ?? '',
      theme: theme,
      home: spec.home,
      routes: spec.routes,
      initialRoute: spec.initialRoute,
      onGenerateRoute: spec.onGenerateRoute,
      onGenerateInitialRoutes: spec.onGenerateInitialRoutes,
      onUnknownRoute: spec.onUnknownRoute,
      navigatorKey: spec.navigatorKey,
      navigatorObservers: spec.navigatorObservers,
      builder: spec.builder,
      locale: spec.locale,
      localizationsDelegates: spec.localizationsDelegates,
      supportedLocales: spec.supportedLocales,
      localeListResolutionCallback: spec.localeListResolutionCallback,
      localeResolutionCallback: spec.localeResolutionCallback,
      debugShowCheckedModeBanner: spec.debugShowCheckedModeBanner,
      restorationScopeId: spec.restorationScopeId,
    );
  }
}
