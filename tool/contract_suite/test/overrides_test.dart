import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit/platform_kit.dart';

void main() {
  group('Spec copyWith', () {
    test(
      'preserves unspecified fields, overrides and explicit null values',
      () {
        final Object first = Object();
        final List<Object> overrides = <Object>[first];
        final PlatformButtonSpec button = PlatformButtonSpec(
          label: 'Save',
          onPressed: () {},
          variant: PlatformButtonVariant.primary,
          size: PlatformControlSize.medium,
          loading: false,
          leading: const SizedBox.shrink(),
          trailing: const SizedBox.shrink(),
          expand: false,
          overrides: overrides,
        );

        final PlatformButtonSpec cleared = button.copyWith(
          label: 'Update',
          leading: null,
        );

        expect(cleared.label, 'Update');
        expect(cleared.onPressed, same(button.onPressed));
        expect(cleared.variant, button.variant);
        expect(cleared.size, button.size);
        expect(cleared.loading, button.loading);
        expect(cleared.leading, isNull);
        expect(cleared.trailing, same(button.trailing));
        expect(cleared.expand, button.expand);
        expect(cleared.overrides, same(overrides));
      },
    );
  });

  group('Material overrides', () {
    testWidgets('button applies transform then build hook and first match', (
      WidgetTester tester,
    ) async {
      PlatformButtonSpec? seen;
      int buildCalls = 0;
      final MaterialButtonOptions first = MaterialButtonOptions(
        transform: (PlatformButtonSpec spec) =>
            spec.copyWith(label: 'Transformed'),
        build:
            (
              BuildContext context,
              PlatformButtonSpec spec,
              Widget defaultButton,
            ) {
              seen = spec;
              buildCalls++;
              return KeyedSubtree(
                key: ValueKey<String>('material-button-${spec.label}'),
                child: defaultButton,
              );
            },
      );
      final MaterialButtonOptions second = MaterialButtonOptions(
        transform: (PlatformButtonSpec spec) => spec.copyWith(label: 'Second'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PlatformKitScope(
            kit: const MaterialKit(),
            child: Scaffold(
              body: PlatformButton(
                label: 'Original',
                expand: true,
                overrides: <Object>[Object(), first, second],
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Transformed'), findsOneWidget);
      expect(find.text('Original'), findsNothing);
      expect(find.text('Second'), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('material-button-Transformed')),
        findsOneWidget,
      );
      expect(buildCalls, 1);
      expect(seen!.label, 'Transformed');
      expect(seen!.expand, isTrue);
      expect(seen!.overrides, containsAll(<Object>[first, second]));
    });

    testWidgets('app bar and checkbox render and apply options', (
      WidgetTester tester,
    ) async {
      PlatformAppBarSpec? seenBar;
      final List<bool?> changes = <bool?>[];

      await tester.pumpWidget(
        MaterialApp(
          home: PlatformKitScope(
            kit: const MaterialKit(),
            child: Scaffold(
              appBar: PlatformAppBar(
                title: 'Settings',
                leading: const Icon(Icons.menu),
                actions: const <Widget>[Icon(Icons.more_vert)],
                centerTitle: false,
                automaticallyImplyLeading: false,
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                overrides: <Object>[
                  MaterialAppBarOptions(
                    transform: (PlatformAppBarSpec spec) =>
                        spec.copyWith(title: 'Preferences'),
                    build:
                        (
                          BuildContext context,
                          PlatformAppBarSpec spec,
                          Widget defaultAppBar,
                        ) {
                          seenBar = spec;
                          return KeyedSubtree(
                            key: const ValueKey<String>('material-app-bar'),
                            child: defaultAppBar,
                          );
                        },
                  ),
                ],
              ),
              body: Center(
                child: PlatformCheckbox(
                  value: true,
                  onChanged: changes.add,
                  activeColor: Colors.green,
                  semanticLabel: 'Accept terms',
                  overrides: <Object>[
                    MaterialCheckboxOptions(
                      build:
                          (
                            BuildContext context,
                            PlatformCheckboxSpec spec,
                            Widget defaultCheckbox,
                          ) {
                            return KeyedSubtree(
                              key: const ValueKey<String>('material-checkbox'),
                              child: defaultCheckbox,
                            );
                          },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Preferences'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
      expect(find.byType(AppBar), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('material-app-bar')),
        findsOneWidget,
      );
      expect(seenBar!.centerTitle, isFalse);
      expect(seenBar!.automaticallyImplyLeading, isFalse);
      expect(seenBar!.backgroundColor, Colors.blue);
      expect(seenBar!.foregroundColor, Colors.white);
      expect((seenBar!.leading! as Icon).icon, Icons.menu);
      expect((seenBar!.actions.single as Icon).icon, Icons.more_vert);

      expect(
        find.byKey(const ValueKey<String>('material-checkbox')),
        findsOneWidget,
      );
      expect(find.byType(Checkbox), findsOneWidget);
      final Checkbox checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isTrue);
      expect(checkbox.activeColor, Colors.green);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.label == 'Accept terms',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(changes, <bool?>[false]);
    });

    testWidgets('dialog options transform and present hook', (
      WidgetTester tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          home: PlatformKitScope(
            kit: const MaterialKit(),
            child: Builder(
              builder: (BuildContext value) {
                context = value;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      PlatformDialogSpec<String>? seen;
      final MaterialDialogOptions<String> options =
          MaterialDialogOptions<String>(
            transform: (PlatformDialogSpec<String> spec) =>
                spec.copyWith(title: 'Transformed'),
            present: (BuildContext context, PlatformDialogSpec<String> spec) {
              seen = spec;
              return Future<String?>.value('custom-dialog');
            },
          );

      final String? result = await showPlatformDialog<String>(
        context: context,
        title: 'Original',
        actions: const <PlatformAction<String>>[
          PlatformAction<String>(label: 'Confirm', value: 'confirm'),
        ],
        overrides: <Object>[options],
      );
      await tester.pump();

      expect(result, 'custom-dialog');
      expect(seen!.title, 'Transformed');
      expect(seen!.overrides, contains(options));
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  group('Cupertino overrides', () {
    testWidgets('button applies transform then build hook', (
      WidgetTester tester,
    ) async {
      PlatformButtonSpec? seen;
      int buildCalls = 0;
      final CupertinoButtonOptions options = CupertinoButtonOptions(
        transform: (PlatformButtonSpec spec) =>
            spec.copyWith(label: 'Transformed'),
        build:
            (
              BuildContext context,
              PlatformButtonSpec spec,
              Widget defaultButton,
            ) {
              seen = spec;
              buildCalls++;
              return KeyedSubtree(
                key: ValueKey<String>('cupertino-button-${spec.label}'),
                child: defaultButton,
              );
            },
      );

      await tester.pumpWidget(
        CupertinoApp(
          home: PlatformKitScope(
            kit: const CupertinoKit(),
            child: Center(
              child: PlatformButton(
                label: 'Original',
                onPressed: () {},
                overrides: <Object>[options],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Transformed'), findsOneWidget);
      expect(find.text('Original'), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('cupertino-button-Transformed')),
        findsOneWidget,
      );
      expect(buildCalls, 1);
      expect(seen!.label, 'Transformed');
      expect(seen!.overrides, contains(options));
    });

    testWidgets('app bar and checkbox render and apply options', (
      WidgetTester tester,
    ) async {
      PlatformAppBarSpec? seenBar;
      final List<bool?> changes = <bool?>[];

      await tester.pumpWidget(
        CupertinoApp(
          home: PlatformKitScope(
            kit: const CupertinoKit(),
            child: CupertinoPageScaffold(
              navigationBar: PlatformAppBar(
                title: 'Settings',
                leading: const Icon(CupertinoIcons.back),
                actions: const <Widget>[Icon(CupertinoIcons.share)],
                automaticallyImplyLeading: false,
                backgroundColor: CupertinoColors.systemBlue,
                foregroundColor: CupertinoColors.white,
                preferredHeight: 44,
                overrides: <Object>[
                  CupertinoAppBarOptions(
                    transform: (PlatformAppBarSpec spec) =>
                        spec.copyWith(title: 'Preferences'),
                    build:
                        (
                          BuildContext context,
                          PlatformAppBarSpec spec,
                          Widget defaultAppBar,
                        ) {
                          seenBar = spec;
                          return KeyedSubtree(
                            key: const ValueKey<String>('cupertino-app-bar'),
                            child: defaultAppBar,
                          );
                        },
                  ),
                ],
              ),
              child: Center(
                child: PlatformCheckbox(
                  tristate: true,
                  value: null,
                  onChanged: changes.add,
                  activeColor: CupertinoColors.activeGreen,
                  semanticLabel: 'Partial selection',
                  overrides: <Object>[
                    CupertinoCheckboxOptions(
                      build:
                          (
                            BuildContext context,
                            PlatformCheckboxSpec spec,
                            Widget defaultCheckbox,
                          ) {
                            return KeyedSubtree(
                              key: const ValueKey<String>('cupertino-checkbox'),
                              child: defaultCheckbox,
                            );
                          },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Preferences'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
      expect(find.byType(CupertinoNavigationBar), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('cupertino-app-bar')),
        findsOneWidget,
      );
      expect(seenBar!.automaticallyImplyLeading, isFalse);
      expect(seenBar!.backgroundColor, CupertinoColors.systemBlue);
      expect(seenBar!.foregroundColor, CupertinoColors.white);
      expect((seenBar!.leading! as Icon).icon, CupertinoIcons.back);
      expect((seenBar!.actions.single as Icon).icon, CupertinoIcons.share);

      expect(
        find.byKey(const ValueKey<String>('cupertino-checkbox')),
        findsOneWidget,
      );
      expect(find.byType(CupertinoCheckbox), findsOneWidget);
      final CupertinoCheckbox checkbox = tester.widget<CupertinoCheckbox>(
        find.byType(CupertinoCheckbox),
      );
      expect(checkbox.value, isNull);
      expect(checkbox.tristate, isTrue);
      expect(checkbox.activeColor, CupertinoColors.activeGreen);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == 'Partial selection',
        ),
        findsOneWidget,
      );
      checkbox.onChanged!(true);
      expect(changes, <bool?>[true]);
    });

    testWidgets('action sheet options transform and present hook', (
      WidgetTester tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        CupertinoApp(
          home: PlatformKitScope(
            kit: const CupertinoKit(),
            child: Builder(
              builder: (BuildContext value) {
                context = value;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      PlatformActionSheetSpec<String>? seen;
      final CupertinoActionSheetOptions<String> options =
          CupertinoActionSheetOptions<String>(
            transform: (PlatformActionSheetSpec<String> spec) =>
                spec.copyWith(message: 'Transformed'),
            present:
                (BuildContext context, PlatformActionSheetSpec<String> spec) {
                  seen = spec;
                  return Future<String?>.value('custom-sheet');
                },
          );

      final String? result = await showPlatformActionSheet<String>(
        context: context,
        title: 'Original',
        message: 'Message',
        actions: const <PlatformAction<String>>[
          PlatformAction<String>(label: 'Confirm', value: 'confirm'),
        ],
        overrides: <Object>[options],
      );
      await tester.pump();

      expect(result, 'custom-sheet');
      expect(seen!.title, 'Original');
      expect(seen!.message, 'Transformed');
      expect(seen!.overrides, contains(options));
      expect(find.byType(CupertinoActionSheet), findsNothing);
    });
  });
}
