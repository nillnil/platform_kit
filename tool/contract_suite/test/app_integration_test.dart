import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoApp,
        CupertinoButton,
        CupertinoColors,
        CupertinoPageRoute,
        CupertinoSwitch,
        CupertinoThemeData,
        DefaultCupertinoLocalizations;
import 'package:material_ui/material_ui.dart'
    show
        ColorScheme,
        Colors,
        DefaultMaterialLocalizations,
        FilledButton,
        MaterialApp,
        MaterialPageRoute,
        Scaffold,
        ThemeData,
        ThemeMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit/platform_kit.dart';

void _noop() {}

final class _EmptyKit extends PlatformKit {
  const _EmptyKit({super.id});

  @override
  bool supports() => false;
}

final class _WrappersKit extends PlatformKit {
  _WrappersKit({super.id, required this.hostWrappers});

  @override
  bool supports() => false;

  @override
  final List<PlatformHostWrapper> hostWrappers;
}

final class _AppOnlyKit extends PlatformKit {
  const _AppOnlyKit({super.id, this.hostWrappers = const []});

  @override
  bool supports() => false;

  @override
  PlatformAppShell get appShell => const MaterialAppShell();
  @override
  final List<PlatformHostWrapper> hostWrappers;
}

final class _CustomButtonBuilder implements PlatformButtonBuilder {
  const _CustomButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    return Text('Custom ${spec.label}');
  }
}

final class _CustomMaterialKit extends MaterialKit {
  const _CustomMaterialKit();

  @override
  PlatformButtonBuilder get buttonBuilder => const _CustomButtonBuilder();
}

class _TestRouterDelegate extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Object? get currentConfiguration => null;

  @override
  Future<void> setNewRoutePath(Object configuration) async {}

  @override
  Future<bool> popRoute() async => false;

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Router home'));
  }
}

class _MarkerWrapper implements PlatformHostWrapper {
  _MarkerWrapper(this.marker, this.order, this.seenKitIds);

  final String marker;
  final List<String> order;
  final Map<String, String> seenKitIds;

  @override
  Widget wrapHost(BuildContext context, Widget child) {
    order.add(marker);
    seenKitIds[marker] = PlatformKitScope.of(context).diagnosticName;
    return KeyedSubtree(key: ValueKey<String>(marker), child: child);
  }
}

class _FailIfCalledWrapper implements PlatformHostWrapper {
  const _FailIfCalledWrapper();

  @override
  Widget wrapHost(BuildContext context, Widget child) {
    throw StateError('PlatformHostWrapper must not be called in App mode');
  }
}

void main() {
  for (final bool useCupertino in <bool>[false, true]) {
    final String kitName = useCupertino ? 'cupertino' : 'material';

    group('PlatformApp ($kitName)', () {
      testWidgets('selects the matching native shell and kit scope', (
        WidgetTester tester,
      ) async {
        int taps = 0;
        String? seenKit;

        await tester.pumpWidget(
          PlatformApp(
            kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
            resolve: () =>
                useCupertino ? const CupertinoKit() : const MaterialKit(),
            title: 'Contract App',
            home: Builder(
              builder: (BuildContext context) {
                seenKit = PlatformKitScope.of(context).id;
                return Center(
                  child: PlatformButton(
                    label: 'Tap in app',
                    onPressed: () => taps++,
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          seenKit,
          useCupertino ? PlatformKitIds.cupertino : PlatformKitIds.material,
        );
        if (useCupertino) {
          expect(find.byType(CupertinoApp), findsOneWidget);
          expect(find.byType(MaterialApp), findsNothing);
          expect(find.byType(CupertinoButton), findsOneWidget);
        } else {
          expect(find.byType(MaterialApp), findsOneWidget);
          expect(find.byType(CupertinoApp), findsNothing);
          expect(find.byType(FilledButton), findsOneWidget);
        }

        await tester.tap(find.text('Tap in app'));
        await tester.pump();
        expect(taps, 1);
      });

      testWidgets('maps shared fields into the native shell', (
        WidgetTester tester,
      ) async {
        final GlobalKey<NavigatorState> navigatorKey =
            GlobalKey<NavigatorState>();
        final NavigatorObserver observer = NavigatorObserver();
        final List<NavigatorObserver> observers = <NavigatorObserver>[observer];
        final Widget home = const Text('Mapped home');
        final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
          '/second': (BuildContext context) => const Text('Second'),
        };
        final List<LocalizationsDelegate<dynamic>> delegates =
            <LocalizationsDelegate<dynamic>>[
              DefaultWidgetsLocalizations.delegate,
              DefaultMaterialLocalizations.delegate,
              DefaultCupertinoLocalizations.delegate,
            ];
        final List<Locale> supportedLocales = <Locale>[
          const Locale('zh', 'CN'),
          const Locale('en', 'US'),
        ];
        final Locale locale = const Locale('en', 'US');
        Route<dynamic>? onGenerateRoute(RouteSettings settings) => null;
        Route<dynamic>? onUnknownRoute(RouteSettings settings) => null;
        Locale? localeListResolutionCallback(
          List<Locale>? locales,
          Iterable<Locale> supported,
        ) => null;
        Locale? localeResolutionCallback(
          Locale? locale,
          Iterable<Locale> supported,
        ) => null;
        int builderCalls = 0;
        bool? builderSawNullChild;
        Widget customBuilder(BuildContext context, Widget? child) {
          builderCalls++;
          builderSawNullChild = child == null;
          return KeyedSubtree(
            key: const ValueKey<String>('app-builder'),
            child: child ?? const SizedBox.shrink(),
          );
        }

        await tester.pumpWidget(
          PlatformApp(
            kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
            resolve: () =>
                useCupertino ? const CupertinoKit() : const MaterialKit(),
            title: 'Mapped App',
            home: home,
            routes: routes,
            onGenerateRoute: onGenerateRoute,
            onUnknownRoute: onUnknownRoute,
            navigatorKey: navigatorKey,
            navigatorObservers: observers,
            builder: customBuilder,
            locale: locale,
            localizationsDelegates: delegates,
            supportedLocales: supportedLocales,
            localeListResolutionCallback: localeListResolutionCallback,
            localeResolutionCallback: localeResolutionCallback,
            debugShowCheckedModeBanner: false,
            restorationScopeId: 'mapped-app-scope',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mapped home'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('app-builder')),
          findsOneWidget,
        );
        expect(builderCalls, greaterThan(0));
        expect(builderSawNullChild, isFalse);

        final Widget app = tester.widget(
          find.byType(useCupertino ? CupertinoApp : MaterialApp),
        );
        expect(
          find.byType(useCupertino ? MaterialApp : CupertinoApp),
          findsNothing,
        );
        if (useCupertino) {
          final CupertinoApp cupertinoApp = app as CupertinoApp;
          expect(cupertinoApp.title, 'Mapped App');
          expect(cupertinoApp.home, same(home));
          expect(cupertinoApp.routes, same(routes));
          expect(cupertinoApp.onGenerateRoute, same(onGenerateRoute));
          expect(cupertinoApp.onUnknownRoute, same(onUnknownRoute));
          expect(cupertinoApp.navigatorKey, same(navigatorKey));
          expect(cupertinoApp.navigatorObservers, same(observers));
          expect(cupertinoApp.builder, same(customBuilder));
          expect(cupertinoApp.locale, locale);
          expect(cupertinoApp.localizationsDelegates, same(delegates));
          expect(cupertinoApp.supportedLocales, same(supportedLocales));
          expect(
            cupertinoApp.localeListResolutionCallback,
            same(localeListResolutionCallback),
          );
          expect(
            cupertinoApp.localeResolutionCallback,
            same(localeResolutionCallback),
          );
          expect(cupertinoApp.debugShowCheckedModeBanner, isFalse);
          expect(cupertinoApp.restorationScopeId, 'mapped-app-scope');
        } else {
          final MaterialApp materialApp = app as MaterialApp;
          expect(materialApp.title, 'Mapped App');
          expect(materialApp.home, same(home));
          expect(materialApp.routes, same(routes));
          expect(materialApp.onGenerateRoute, same(onGenerateRoute));
          expect(materialApp.onUnknownRoute, same(onUnknownRoute));
          expect(materialApp.navigatorKey, same(navigatorKey));
          expect(materialApp.navigatorObservers, same(observers));
          expect(materialApp.builder, isNotNull);
          expect(materialApp.locale, locale);
          expect(materialApp.localizationsDelegates, same(delegates));
          expect(materialApp.supportedLocales, same(supportedLocales));
          expect(
            materialApp.localeListResolutionCallback,
            same(localeListResolutionCallback),
          );
          expect(
            materialApp.localeResolutionCallback,
            same(localeResolutionCallback),
          );
          expect(materialApp.debugShowCheckedModeBanner, isFalse);
          expect(materialApp.restorationScopeId, 'mapped-app-scope');
        }
      });

      testWidgets('honors initialRoute and onGenerateRoute in both shells', (
        WidgetTester tester,
      ) async {
        final List<String?> requestedRoutes = <String?>[];
        Route<dynamic>? onGenerateRoute(RouteSettings settings) {
          requestedRoutes.add(settings.name);
          if (settings.name != '/generated') {
            return null;
          }
          return useCupertino
              ? CupertinoPageRoute<void>(
                  settings: settings,
                  builder: (BuildContext context) =>
                      const Center(child: Text('Generated route')),
                )
              : MaterialPageRoute<void>(
                  settings: settings,
                  builder: (BuildContext context) =>
                      const Center(child: Text('Generated route')),
                );
        }

        await tester.pumpWidget(
          PlatformApp(
            kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
            resolve: () =>
                useCupertino ? const CupertinoKit() : const MaterialKit(),
            title: 'Route App',
            initialRoute: '/generated',
            onGenerateRoute: onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        expect(requestedRoutes, contains('/generated'));
        expect(find.text('Generated route'), findsOneWidget);
      });

      testWidgets('forwards onGenerateInitialRoutes without home', (
        WidgetTester tester,
      ) async {
        final List<String> requestedInitialRoutes = <String>[];

        await tester.pumpWidget(
          PlatformApp(
            kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
            resolve: () =>
                useCupertino ? const CupertinoKit() : const MaterialKit(),
            title: 'Initial Routes App',
            initialRoute: '/initial',
            onGenerateRoute: (RouteSettings settings) => useCupertino
                ? CupertinoPageRoute<void>(
                    settings: settings,
                    builder: (BuildContext context) =>
                        const Center(child: Text('Fallback route')),
                  )
                : MaterialPageRoute<void>(
                    settings: settings,
                    builder: (BuildContext context) =>
                        const Center(child: Text('Fallback route')),
                  ),
            onGenerateInitialRoutes: (String initialRoute) {
              requestedInitialRoutes.add(initialRoute);
              return <Route<dynamic>>[
                useCupertino
                    ? CupertinoPageRoute<void>(
                        settings: const RouteSettings(name: '/initial'),
                        builder: (BuildContext context) =>
                            const Center(child: Text('Initial route')),
                      )
                    : MaterialPageRoute<void>(
                        settings: const RouteSettings(name: '/initial'),
                        builder: (BuildContext context) =>
                            const Center(child: Text('Initial route')),
                      ),
              ];
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(requestedInitialRoutes, <String>['/initial']);
        expect(find.text('Initial route'), findsOneWidget);
      });

      testWidgets('supports PlatformApp.router with the same shell parity', (
        WidgetTester tester,
      ) async {
        final _TestRouterDelegate delegate = _TestRouterDelegate();
        addTearDown(delegate.dispose);
        final RouterConfig<Object> routerConfig = RouterConfig<Object>(
          routerDelegate: delegate,
        );
        int builderCalls = 0;
        Widget customBuilder(BuildContext context, Widget? child) {
          builderCalls++;
          return KeyedSubtree(
            key: const ValueKey<String>('router-builder'),
            child: child ?? const SizedBox.shrink(),
          );
        }

        await tester.pumpWidget(
          PlatformApp.router(
            kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
            resolve: () =>
                useCupertino ? const CupertinoKit() : const MaterialKit(),
            title: 'Router App',
            routerConfig: routerConfig,
            builder: customBuilder,
            locale: const Locale('zh', 'CN'),
            debugShowCheckedModeBanner: false,
            restorationScopeId: 'router-scope',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Router home'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('router-builder')),
          findsOneWidget,
        );
        expect(builderCalls, greaterThan(0));
        if (useCupertino) {
          final CupertinoApp app = tester.widget(find.byType(CupertinoApp));
          expect(find.byType(MaterialApp), findsNothing);
          expect(app.routerConfig, same(routerConfig));
          expect(app.title, 'Router App');
          expect(app.builder, same(customBuilder));
          expect(app.locale, const Locale('zh', 'CN'));
          expect(app.debugShowCheckedModeBanner, isFalse);
          expect(app.restorationScopeId, 'router-scope');
        } else {
          final MaterialApp app = tester.widget(find.byType(MaterialApp));
          expect(find.byType(CupertinoApp), findsNothing);
          expect(app.routerConfig, same(routerConfig));
          expect(app.title, 'Router App');
          expect(app.builder, isNotNull);
          expect(app.locale, const Locale('zh', 'CN'));
          expect(app.debugShowCheckedModeBanner, isFalse);
          expect(app.restorationScopeId, 'router-scope');
        }
      });
    });
  }

  group('PlatformHost and error handling', () {
    testWidgets('PlatformHost applies the resolved kit inside a native host', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PlatformHost(
            kits: const <PlatformKit>[MaterialKit(), CupertinoKit()],
            resolve: () => const CupertinoKit(),
            child: Scaffold(
              body: PlatformSwitch(
                value: true,
                semanticLabel: 'Host switch',
                onChanged: (bool value) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoSwitch), findsOneWidget);
      expect(find.byType(CupertinoApp), findsNothing);
    });

    testWidgets(
      'PlatformHost applies wrappers in capability order with scope',
      (WidgetTester tester) async {
        final List<String> order = <String>[];
        final Map<String, String> seenKitIds = <String, String>{};
        const String kitId = 'host-wrappers';
        final PlatformKit kit = _WrappersKit(
          id: kitId,
          hostWrappers: <PlatformHostWrapper>[
            _MarkerWrapper('first', order, seenKitIds),
            _MarkerWrapper('second', order, seenKitIds),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: PlatformHost(
              kits: <PlatformKit>[kit],
              child: const Text('Wrapped host'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Wrapped host'), findsOneWidget);
        expect(order, <String>['first', 'second']);
        expect(seenKitIds['first'], kitId);
        expect(seenKitIds['second'], kitId);
      },
    );

    testWidgets(
      'PlatformApp does not invoke PlatformHostWrapper capabilities',
      (WidgetTester tester) async {
        const PlatformKit appOnly = _AppOnlyKit(
          id: 'app-only',
          hostWrappers: <PlatformHostWrapper>[_FailIfCalledWrapper()],
        );

        await tester.pumpWidget(
          PlatformApp(
            kits: <PlatformKit>[appOnly],
            home: const SizedBox.shrink(),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(MaterialApp), findsOneWidget);
      },
    );

    testWidgets('semantic widgets report a missing PlatformKitScope', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PlatformButton(label: 'No scope', onPressed: _noop),
        ),
      );
      expect(tester.takeException(), isA<FlutterError>());
    });

    testWidgets('a missing capability raises PlatformCapabilityMissing', (
      WidgetTester tester,
    ) async {
      const PlatformKit partial = _EmptyKit(id: 'partial');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PlatformKitScope(
            kit: partial,
            child: PlatformButton(label: 'Missing', onPressed: _noop),
          ),
        ),
      );
      expect(tester.takeException(), isA<PlatformCapabilityMissing>());
    });

    testWidgets('PlatformApp reports a kit without an app shell', (
      WidgetTester tester,
    ) async {
      const PlatformKit partial = _EmptyKit(id: 'partial');
      await tester.pumpWidget(
        const PlatformApp(
          kits: <PlatformKit>[partial],
          home: SizedBox.shrink(),
        ),
      );
      expect(tester.takeException(), isA<PlatformCapabilityMissing>());
    });

    testWidgets('overlay APIs reject empty actions before opening', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PlatformKitScope(
            kit: const MaterialKit(),
            child: Scaffold(
              body: Builder(
                builder: (BuildContext context) {
                  return Column(
                    children: <Widget>[
                      PlatformButton(
                        label: 'Empty dialog',
                        onPressed: () {
                          showPlatformDialog<void>(
                            context: context,
                            title: 'Empty dialog should not open',
                            actions: const <PlatformAction<void>>[],
                          );
                        },
                      ),
                      PlatformButton(
                        label: 'Empty sheet',
                        variant: PlatformButtonVariant.secondary,
                        onPressed: () {
                          showPlatformActionSheet<void>(
                            context: context,
                            title: 'Empty sheet should not open',
                            actions: const <PlatformAction<void>>[],
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Empty dialog'));
      await tester.pump();
      expect(tester.takeException(), isA<ArgumentError>());
      expect(find.text('Empty dialog should not open'), findsNothing);

      await tester.tap(find.text('Empty sheet'));
      await tester.pump();
      expect(tester.takeException(), isA<ArgumentError>());
      expect(find.text('Empty sheet should not open'), findsNothing);
    });
  });

  group('kit themes and inheritance', () {
    testWidgets('MaterialKit passes theme, darkTheme and themeMode', (
      WidgetTester tester,
    ) async {
      final ThemeData theme = ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      );
      final ThemeData darkTheme = ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      );

      await tester.pumpWidget(
        PlatformApp(
          kits: <PlatformKit>[MaterialKit(theme: theme, darkTheme: darkTheme)],
          themeMode: PlatformThemeMode.dark,
          home: const Text('Themed material'),
        ),
      );
      await tester.pumpAndSettle();

      final MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.theme, same(theme));
      expect(app.darkTheme, same(darkTheme));
      expect(app.themeMode, ThemeMode.dark);
    });

    testWidgets('MaterialKit router shell receives the same theme options', (
      WidgetTester tester,
    ) async {
      final ThemeData theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      );
      final _TestRouterDelegate delegate = _TestRouterDelegate();
      addTearDown(delegate.dispose);
      final RouterConfig<Object> routerConfig = RouterConfig<Object>(
        routerDelegate: delegate,
      );

      await tester.pumpWidget(
        PlatformApp.router(
          kits: <PlatformKit>[MaterialKit(theme: theme)],
          routerConfig: routerConfig,
          themeMode: PlatformThemeMode.light,
        ),
      );
      await tester.pumpAndSettle();

      final MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.theme, same(theme));
      expect(app.themeMode, ThemeMode.light);
    });

    testWidgets('CupertinoKit passes its CupertinoThemeData', (
      WidgetTester tester,
    ) async {
      final CupertinoThemeData theme = CupertinoThemeData(
        primaryColor: CupertinoColors.activeOrange,
        brightness: Brightness.dark,
      );

      await tester.pumpWidget(
        PlatformApp(
          kits: <PlatformKit>[CupertinoKit(theme: theme)],
          home: const Text('Themed cupertino'),
        ),
      );
      await tester.pumpAndSettle();

      final CupertinoApp app = tester.widget(find.byType(CupertinoApp));
      expect(app.theme, same(theme));
    });

    testWidgets('subclassing a first-party kit replaces only overrides', (
      WidgetTester tester,
    ) async {
      const _CustomMaterialKit kit = _CustomMaterialKit();

      await tester.pumpWidget(
        PlatformApp(
          kits: const <PlatformKit>[kit],
          home: const Scaffold(
            body: Column(
              children: <Widget>[
                PlatformButton(label: 'Inherited', onPressed: _noop),
                PlatformTextField(label: 'Still material'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Custom Inherited'), findsOneWidget);
      expect(kit.appShell, isA<MaterialAppShell>());
      expect(kit.textFieldBuilder, isA<MaterialTextFieldBuilder>());
      expect(kit.appBarBuilder, isA<MaterialAppBarBuilder>());
      expect(kit.dialogPresenter, isA<MaterialDialogPresenter>());
      expect(kit.actionSheetPresenter, isA<MaterialActionSheetPresenter>());
    });
  });
}
