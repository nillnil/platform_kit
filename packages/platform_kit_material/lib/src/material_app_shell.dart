import 'package:flutter/material.dart';
import 'package:platform_kit_core/kit.dart';

/// Builds a `MaterialApp` or `MaterialApp.router` from an [PlatformAppSpec].
class MaterialAppShell implements PlatformAppShell {
  const MaterialAppShell();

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
    if (routerConfig != null) {
      return MaterialApp.router(
        title: spec.title,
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
