import 'package:flutter/foundation.dart'
    show
        TargetPlatform,
        debugDefaultTargetPlatformOverride,
        defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_core/platform_kit_core.dart';

void _noop() {}

final class _TestKit extends PlatformKit {
  const _TestKit({
    super.id,
    this.appShell,
    this.hostWrappers = const <PlatformHostWrapper>[],
    this.accepts = false,
    this.matches = const <TargetPlatform>{},
  });

  @override
  final PlatformAppShell? appShell;
  @override
  final List<PlatformHostWrapper> hostWrappers;
  final bool accepts;
  final Set<TargetPlatform> matches;

  @override
  bool supports() => accepts || matches.contains(defaultTargetPlatform);
}

class _TestShell implements PlatformAppShell {
  final List<PlatformAppSpec> specs = <PlatformAppSpec>[];
  PlatformKit? seenKit;

  @override
  Widget buildApp(BuildContext context, PlatformAppSpec spec) {
    specs.add(spec);
    seenKit = PlatformKitScope.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: spec.home ?? const SizedBox.shrink(),
    );
  }
}

class _RecordingWrapper implements PlatformHostWrapper {
  _RecordingWrapper(this.name, this.calls, this.seenKits);

  final String name;
  final List<String> calls;
  final Map<String, PlatformKit> seenKits;

  @override
  Widget wrapHost(BuildContext context, Widget child) {
    calls.add(name);
    seenKits[name] = PlatformKitScope.of(context);
    return KeyedSubtree(key: ValueKey<String>(name), child: child);
  }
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
    return const SizedBox.shrink();
  }
}

void main() {
  group('PlatformApp', () {
    testWidgets('passes shared fields to the selected shell and sets scope', (
      WidgetTester tester,
    ) async {
      final _TestShell shell = _TestShell();
      final List<String> calls = <String>[];
      final Map<String, PlatformKit> seenKits = <String, PlatformKit>{};
      final PlatformKit kit = _TestKit(
        id: 'starter',
        appShell: shell,
        hostWrappers: <PlatformHostWrapper>[
          _RecordingWrapper('must-not-run-in-app-mode', calls, seenKits),
        ],
      );

      final GlobalKey<NavigatorState> navigatorKey =
          GlobalKey<NavigatorState>();
      final NavigatorObserver observer = NavigatorObserver();
      final Widget home = Builder(
        builder: (BuildContext context) {
          expect(PlatformKitScope.of(context), same(kit));
          return const Text('home');
        },
      );
      final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
        '/second': (BuildContext context) => const Text('second'),
      };
      final List<NavigatorObserver> observers = <NavigatorObserver>[observer];
      final List<LocalizationsDelegate<dynamic>> delegates =
          <LocalizationsDelegate<dynamic>>[
            DefaultWidgetsLocalizations.delegate,
          ];
      final List<Locale> supportedLocales = <Locale>[
        const Locale('zh', 'CN'),
        const Locale('en', 'US'),
      ];
      Route<dynamic>? onGenerateRoute(RouteSettings settings) => null;
      List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) =>
          const <Route<dynamic>>[];
      Route<dynamic>? onUnknownRoute(RouteSettings settings) => null;
      Locale? localeListResolutionCallback(
        List<Locale>? locales,
        Iterable<Locale> supported,
      ) => null;
      Locale? localeResolutionCallback(
        Locale? locale,
        Iterable<Locale> supported,
      ) => null;
      Widget builder(BuildContext context, Widget? child) =>
          child ?? const SizedBox.shrink();

      await tester.pumpWidget(
        PlatformApp(
          kits: <PlatformKit>[kit],
          title: 'Core App',
          home: home,
          routes: routes,
          initialRoute: '/second',
          onGenerateRoute: onGenerateRoute,
          onGenerateInitialRoutes: onGenerateInitialRoutes,
          onUnknownRoute: onUnknownRoute,
          navigatorKey: navigatorKey,
          navigatorObservers: observers,
          builder: builder,
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: delegates,
          supportedLocales: supportedLocales,
          localeListResolutionCallback: localeListResolutionCallback,
          localeResolutionCallback: localeResolutionCallback,
          debugShowCheckedModeBanner: false,
          restorationScopeId: 'core-app-scope',
          themeMode: PlatformThemeMode.dark,
        ),
      );
      await tester.pump();

      expect(find.text('home'), findsOneWidget);
      expect(calls, isEmpty, reason: 'App mode must not call host wrappers');
      expect(shell.specs, hasLength(1));
      expect(shell.seenKit, same(kit));

      final PlatformAppSpec spec = shell.specs.single;
      expect(spec.isRouter, isFalse);
      expect(spec.title, 'Core App');
      expect(spec.home, same(home));
      expect(spec.routes, same(routes));
      expect(spec.initialRoute, '/second');
      expect(spec.onGenerateRoute, same(onGenerateRoute));
      expect(spec.onGenerateInitialRoutes, same(onGenerateInitialRoutes));
      expect(spec.onUnknownRoute, same(onUnknownRoute));
      expect(spec.navigatorKey, same(navigatorKey));
      expect(spec.navigatorObservers, same(observers));
      expect(spec.builder, same(builder));
      expect(spec.locale, const Locale('zh', 'CN'));
      expect(spec.localizationsDelegates, same(delegates));
      expect(spec.supportedLocales, same(supportedLocales));
      expect(
        spec.localeListResolutionCallback,
        same(localeListResolutionCallback),
      );
      expect(spec.localeResolutionCallback, same(localeResolutionCallback));
      expect(spec.debugShowCheckedModeBanner, isFalse);
      expect(spec.restorationScopeId, 'core-app-scope');
      expect(spec.themeMode, PlatformThemeMode.dark);
      expect(spec.routerConfig, isNull);
    });

    testWidgets('router mode forwards only router fields', (
      WidgetTester tester,
    ) async {
      final _TestShell shell = _TestShell();
      final PlatformKit kit = _TestKit(id: 'starter', appShell: shell);
      final _TestRouterDelegate delegate = _TestRouterDelegate();
      addTearDown(delegate.dispose);
      final RouterConfig<Object> routerConfig = RouterConfig<Object>(
        routerDelegate: delegate,
      );

      await tester.pumpWidget(
        PlatformApp.router(
          kits: <PlatformKit>[kit],
          title: 'Router App',
          routerConfig: routerConfig,
          debugShowCheckedModeBanner: false,
          restorationScopeId: 'router-app-scope',
        ),
      );
      await tester.pump();

      expect(shell.specs, hasLength(1));
      final PlatformAppSpec spec = shell.specs.single;
      expect(spec.isRouter, isTrue);
      expect(spec.routerConfig, same(routerConfig));
      expect(spec.title, 'Router App');
      expect(spec.home, isNull);
      expect(spec.routes, isEmpty);
      expect(spec.initialRoute, isNull);
      expect(spec.onGenerateRoute, isNull);
      expect(spec.onGenerateInitialRoutes, isNull);
      expect(spec.onUnknownRoute, isNull);
      expect(spec.navigatorKey, isNull);
      expect(spec.navigatorObservers, isEmpty);
      expect(spec.debugShowCheckedModeBanner, isFalse);
      expect(spec.restorationScopeId, 'router-app-scope');
      expect(spec.themeMode, PlatformThemeMode.system);
    });

    testWidgets('reports a missing shell with Host guidance', (
      WidgetTester tester,
    ) async {
      const PlatformKit emptyKit = _TestKit(id: 'empty');
      await tester.pumpWidget(
        const PlatformApp(
          kits: <PlatformKit>[emptyKit],
          home: SizedBox.shrink(),
        ),
      );
      final Object? error = tester.takeException();
      expect(error, isA<PlatformCapabilityMissing>());
      expect(error.toString(), contains('PlatformHost'));
    });

    testWidgets(
      'keeps selection across rebuilds and updates on input changes',
      (WidgetTester tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final _TestShell materialShell = _TestShell();
        final _TestShell cupertinoShell = _TestShell();
        final PlatformKit materialKit = _TestKit(
          id: 'material',
          matches: const <TargetPlatform>{TargetPlatform.android},
          appShell: materialShell,
        );
        final PlatformKit cupertinoKit = _TestKit(
          id: 'cupertino',
          matches: const <TargetPlatform>{TargetPlatform.iOS},
          appShell: cupertinoShell,
        );
        final PlatformKit extraKit = _TestKit(
          id: 'extra',
          appShell: materialShell,
        );
        String? selectedId;
        final Widget home = Builder(
          builder: (BuildContext context) {
            selectedId = PlatformKitScope.of(context).id;
            return const SizedBox.shrink();
          },
        );

        int selections = 0;
        PlatformKit? resolvedKit;
        PlatformKitResolver resolveCallback = () {
          selections++;
          return resolvedKit;
        };

        List<PlatformKit> kits = <PlatformKit>[materialKit, cupertinoKit];
        PlatformKit? fallback;

        Widget buildApp() {
          return PlatformApp(
            kits: kits,
            resolve: resolveCallback,
            fallback: fallback,
            home: home,
          );
        }

        await tester.pumpWidget(buildApp());
        expect(selections, 1);
        expect(selectedId, 'material');

        kits = <PlatformKit>[materialKit, cupertinoKit];
        await tester.pumpWidget(buildApp());
        expect(selections, 1, reason: 'an equal kits list keeps the selection');
        expect(selectedId, 'material');

        resolvedKit = materialKit;
        resolveCallback = () {
          selections++;
          return resolvedKit;
        };
        await tester.pumpWidget(buildApp());
        expect(selections, 2);
        expect(selectedId, 'material');

        resolvedKit = cupertinoKit;
        resolveCallback = () {
          selections++;
          return resolvedKit;
        };
        await tester.pumpWidget(buildApp());
        expect(selections, 3);
        expect(selectedId, 'cupertino');

        fallback = cupertinoKit;
        await tester.pumpWidget(buildApp());
        expect(selections, 4);

        kits = <PlatformKit>[materialKit, cupertinoKit, extraKit];
        await tester.pumpWidget(buildApp());
        expect(selections, 5);
      },
    );
  });

  group('PlatformHost', () {
    testWidgets('applies wrappers in capability order inside the kit scope', (
      WidgetTester tester,
    ) async {
      final List<String> calls = <String>[];
      final Map<String, PlatformKit> seenKits = <String, PlatformKit>{};
      final _RecordingWrapper first = _RecordingWrapper(
        'first',
        calls,
        seenKits,
      );
      final _RecordingWrapper second = _RecordingWrapper(
        'second',
        calls,
        seenKits,
      );
      final PlatformKit kit = _TestKit(
        id: 'host-kit',
        hostWrappers: <PlatformHostWrapper>[first, second],
      );

      await tester.pumpWidget(
        PlatformHost(
          kits: <PlatformKit>[kit],
          child: const SizedBox(key: ValueKey<String>('host-child')),
        ),
      );
      await tester.pump();

      expect(calls, <String>['first', 'second']);
      expect(seenKits['first'], same(kit));
      expect(seenKits['second'], same(kit));
      expect(find.byKey(const ValueKey<String>('host-child')), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byKey(const ValueKey<String>('first')),
          matching: find.byKey(const ValueKey<String>('second')),
        ),
        findsOneWidget,
        reason: 'later wrappers wrap earlier wrappers',
      );
    });

    testWidgets('needs neither wrappers nor an app shell', (
      WidgetTester tester,
    ) async {
      final _TestShell shell = _TestShell();
      final PlatformKit kit = _TestKit(id: 'shell-only', appShell: shell);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PlatformHost(
            kits: <PlatformKit>[kit],
            child: const Text('plain child'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('plain child'), findsOneWidget);
      expect(shell.specs, isEmpty);
    });

    testWidgets('scope helpers throw or return null as documented', (
      WidgetTester tester,
    ) async {
      const PlatformKit kit = _TestKit(id: 'scope');
      late BuildContext outside;
      late BuildContext inside;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (BuildContext context) {
              outside = context;
              return PlatformKitScope(
                kit: kit,
                child: Builder(
                  builder: (BuildContext context) {
                    inside = context;
                    return const SizedBox.shrink();
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(PlatformKitScope.maybeOf(outside), isNull);
      expect(PlatformKitScope.maybeOf(inside), same(kit));
      expect(PlatformKitScope.of(inside), same(kit));
      expect(() => PlatformKitScope.of(outside), throwsA(isA<FlutterError>()));
    });

    testWidgets('caches selection and updates only when inputs change', (
      WidgetTester tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      const PlatformKit materialKit = _TestKit(id: 'material', accepts: true);
      const PlatformKit cupertinoKit = _TestKit(id: 'cupertino');
      const PlatformKit extraKit = _TestKit(id: 'extra');
      String? selectedId;
      final Widget child = Builder(
        builder: (BuildContext context) {
          selectedId = PlatformKitScope.of(context).id;
          return const SizedBox.shrink();
        },
      );

      int selections = 0;
      PlatformKit? resolvedKit;
      PlatformKitResolver resolveCallback = () {
        selections++;
        return resolvedKit;
      };

      List<PlatformKit> kits = <PlatformKit>[materialKit, cupertinoKit];
      PlatformKit? fallback;

      Widget buildHost() {
        return PlatformHost(
          kits: kits,
          resolve: resolveCallback,
          fallback: fallback,
          child: child,
        );
      }

      await tester.pumpWidget(buildHost());
      expect(selections, 1);
      expect(selectedId, 'material');

      kits = <PlatformKit>[materialKit, cupertinoKit];
      await tester.pumpWidget(buildHost());
      expect(selections, 1, reason: 'an equal kits list keeps the selection');
      expect(selectedId, 'material');

      resolvedKit = materialKit;
      resolveCallback = () {
        selections++;
        return resolvedKit;
      };
      await tester.pumpWidget(buildHost());
      expect(selections, 2);
      expect(selectedId, 'material');

      resolvedKit = cupertinoKit;
      resolveCallback = () {
        selections++;
        return resolvedKit;
      };
      await tester.pumpWidget(buildHost());
      expect(selections, 3);
      expect(selectedId, 'cupertino');

      fallback = cupertinoKit;
      await tester.pumpWidget(buildHost());
      expect(selections, 4);

      kits = <PlatformKit>[materialKit, cupertinoKit, extraKit];
      await tester.pumpWidget(buildHost());
      expect(selections, 5);
    });
  });

  group('missing capabilities', () {
    testWidgets('each semantic widget reports its missing builder', (
      WidgetTester tester,
    ) async {
      const PlatformKit emptyKit = _TestKit(id: 'empty');
      final Map<String, Widget> cases = <String, Widget>{
        'button': const PlatformButton(label: 'Button', onPressed: _noop),
        'icon button': const PlatformIconButton(
          label: 'Icon',
          icon: SizedBox.shrink(),
          onPressed: _noop,
        ),
        'text field': const PlatformTextField(label: 'Field'),
        'switch': PlatformSwitch(value: true, onChanged: (_) {}),
        'slider': PlatformSlider(value: 0.5, onChanged: (_) {}),
        'activity indicator': const PlatformActivityIndicator(),
        'app bar': const PlatformAppBar(title: 'Title'),
        'checkbox': PlatformCheckbox(value: true, onChanged: (_) {}),
      };

      for (final MapEntry<String, Widget> entry in cases.entries) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: PlatformKitScope(kit: emptyKit, child: entry.value),
          ),
        );
        final Object? error = tester.takeException();
        expect(error, isA<PlatformCapabilityMissing>(), reason: entry.key);
        expect(
          (error! as PlatformCapabilityMissing).kit,
          same(emptyKit),
          reason: entry.key,
        );
      }
    });

    testWidgets('overlay helpers report missing presenters', (
      WidgetTester tester,
    ) async {
      const PlatformKit emptyKit = _TestKit(id: 'empty');
      late BuildContext context;
      await tester.pumpWidget(
        PlatformKitScope(
          kit: emptyKit,
          child: Builder(
            builder: (BuildContext value) {
              context = value;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(
        () => showPlatformDialog<void>(
          context: context,
          title: 'Dialog',
          actions: const <PlatformAction<void>>[
            PlatformAction<void>(label: 'OK'),
          ],
        ),
        throwsA(
          isA<PlatformCapabilityMissing>().having(
            (PlatformCapabilityMissing error) => error.capabilityType,
            'capabilityType',
            PlatformDialogPresenter,
          ),
        ),
      );
      expect(
        () => showPlatformActionSheet<void>(
          context: context,
          actions: const <PlatformAction<void>>[
            PlatformAction<void>(label: 'OK'),
          ],
        ),
        throwsA(
          isA<PlatformCapabilityMissing>().having(
            (PlatformCapabilityMissing error) => error.capabilityType,
            'capabilityType',
            PlatformActionSheetPresenter,
          ),
        ),
      );
    });

    testWidgets('overlay helpers reject empty actions synchronously', (
      WidgetTester tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        Builder(
          builder: (BuildContext value) {
            context = value;
            return const SizedBox.shrink();
          },
        ),
      );
      expect(
        () => showPlatformDialog<void>(
          context: context,
          title: 'Dialog',
          actions: const <PlatformAction<void>>[],
        ),
        throwsArgumentError,
      );
      expect(
        () => showPlatformActionSheet<void>(
          context: context,
          actions: const <PlatformAction<void>>[],
        ),
        throwsArgumentError,
      );
    });
  });
}
