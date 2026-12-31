import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

/// Builds a `MaterialApp` or `MaterialApp.router` from an [PlatformAppSpec].
class MaterialAppShell implements PlatformAppShell {
  const MaterialAppShell({this.theme, this.darkTheme});

  /// The theme passed to `MaterialApp.theme`.
  final ThemeData? theme;

  /// The dark theme passed to `MaterialApp.darkTheme`.
  final ThemeData? darkTheme;

  ThemeMode _themeMode(PlatformThemeMode mode) {
    return switch (mode) {
      PlatformThemeMode.system => ThemeMode.system,
      PlatformThemeMode.light => ThemeMode.light,
      PlatformThemeMode.dark => ThemeMode.dark,
    };
  }

  Widget _wrapContent(
    BuildContext context,
    Widget? child,
    TransitionBuilder? builder,
  ) {
    final Widget content =
        builder?.call(context, child) ?? child ?? const SizedBox.shrink();
    // Platform pages only use platform_kit widgets, so they may not include a
    // Material-specific Scaffold. Provide the ancestor that Material widgets
    // such as TextField require, regardless of whether a custom builder is set.
    return Material(child: content);
  }

  @override
  Widget buildApp(BuildContext context, PlatformAppSpec spec) {
    final RouterConfig<Object>? routerConfig = spec.routerConfig;
    final ThemeMode mode = _themeMode(spec.themeMode);
    if (routerConfig != null) {
      return MaterialApp.router(
        title: spec.title,
        theme: theme,
        darkTheme: darkTheme,
        themeMode: mode,
        routerConfig: routerConfig,
        builder: (BuildContext context, Widget? child) =>
            _wrapContent(context, child, spec.builder),
        locale: spec.locale,
        localizationsDelegates: spec.localizationsDelegates,
        supportedLocales: spec.supportedLocales,
        localeListResolutionCallback: spec.localeListResolutionCallback,
        localeResolutionCallback: spec.localeResolutionCallback,
        debugShowCheckedModeBanner: spec.debugShowCheckedModeBanner,
        restorationScopeId: spec.restorationScopeId,
      );
    }
    return MaterialApp(
      title: spec.title ?? '',
      theme: theme,
      darkTheme: darkTheme,
      themeMode: mode,
      home: spec.home,
      routes: spec.routes,
      initialRoute: spec.initialRoute,
      onGenerateRoute: spec.onGenerateRoute,
      onGenerateInitialRoutes: spec.onGenerateInitialRoutes,
      onUnknownRoute: spec.onUnknownRoute,
      navigatorKey: spec.navigatorKey,
      navigatorObservers: spec.navigatorObservers,
      builder: (BuildContext context, Widget? child) =>
          _wrapContent(context, child, spec.builder),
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
