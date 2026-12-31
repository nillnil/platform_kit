import 'dart:ui' show Tristate;

import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoActionSheet,
        CupertinoActionSheetAction,
        CupertinoActivityIndicator,
        CupertinoAlertDialog,
        CupertinoButton,
        CupertinoDialogAction,
        CupertinoSlider,
        CupertinoSwitch,
        CupertinoTextField;
import 'package:material_ui/material_ui.dart'
    show
        AlertDialog,
        CircularProgressIndicator,
        ColorScheme,
        Divider,
        FilledButton,
        IconButton,
        ListTile,
        OutlinedButton,
        Slider,
        Switch,
        TextButton,
        TextField,
        Theme;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_core/platform_kit_core.dart';
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';
import 'package:platform_kit_material/platform_kit_material.dart';

import 'support.dart';

void main() {
  for (final PlatformKit kit in contractKits) {
    group('${kit.diagnosticName} kit contract', () {
      testWidgets(
        'buttons cover variants, sizes, loading and disabled states',
        (WidgetTester tester) async {
          int taps = 0;
          await tester.pumpWidget(
            contractHost(
              kit,
              SizedBox(
                width: 480,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    PlatformButton(label: 'Primary', onPressed: () => taps++),
                    PlatformButton(
                      label: 'Secondary',
                      variant: PlatformButtonVariant.secondary,
                      onPressed: () => taps++,
                    ),
                    PlatformButton(
                      label: 'Plain',
                      variant: PlatformButtonVariant.plain,
                      onPressed: () => taps++,
                    ),
                    PlatformButton(
                      label: 'Destructive',
                      variant: PlatformButtonVariant.destructive,
                      onPressed: () => taps++,
                    ),
                    PlatformButton(
                      label: 'Small',
                      variant: PlatformButtonVariant.secondary,
                      size: PlatformControlSize.small,
                      onPressed: () => taps++,
                    ),
                    PlatformButton(
                      label: 'Large',
                      size: PlatformControlSize.large,
                      onPressed: () => taps++,
                    ),
                    const PlatformButton(label: 'Disabled', onPressed: null),
                    PlatformButton(
                      label: 'Loading',
                      loading: true,
                      onPressed: () => taps++,
                    ),
                    PlatformButton(
                      label: 'Expanded',
                      variant: PlatformButtonVariant.secondary,
                      leading: const Text('L'),
                      trailing: const Text('T'),
                      expand: true,
                      onPressed: () => taps++,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pump();

          if (kit.id == PlatformKitIds.material) {
            // Primary, destructive, large, disabled and loading all use filled.
            expect(find.byType(FilledButton), findsNWidgets(5));
            expect(find.byType(OutlinedButton), findsNWidgets(3));
            expect(find.byType(TextButton), findsOneWidget);
          } else {
            expect(find.byType(CupertinoButton), findsNWidgets(9));
          }

          for (final String label in <String>[
            'Primary',
            'Secondary',
            'Plain',
            'Destructive',
            'Small',
            'Large',
            'Expanded',
          ]) {
            await tester.tap(find.text(label));
          }
          await tester.tap(find.text('Disabled'), warnIfMissed: false);
          await tester.tap(find.text('Loading'), warnIfMissed: false);
          await tester.pump();

          expect(taps, 7);
          expect(find.text('Loading'), findsOneWidget);
        },
      );

      testWidgets('icon buttons keep labels and ignore taps while loading', (
        WidgetTester tester,
      ) async {
        final SemanticsHandle semantics = tester.ensureSemantics();
        int taps = 0;

        await tester.pumpWidget(
          contractHost(
            kit,
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                PlatformIconButton(
                  key: const Key('primary-icon'),
                  label: 'Favorite',
                  icon: const Text('★'),
                  variant: PlatformButtonVariant.primary,
                  onPressed: () => taps++,
                ),
                PlatformIconButton(
                  key: const Key('plain-icon'),
                  label: 'More options',
                  icon: const Text('…'),
                  variant: PlatformButtonVariant.plain,
                  size: PlatformControlSize.small,
                  onPressed: () => taps++,
                ),
                PlatformIconButton(
                  key: const Key('destructive-icon'),
                  label: 'Remove',
                  icon: const Text('脳'),
                  variant: PlatformButtonVariant.destructive,
                  size: PlatformControlSize.large,
                  onPressed: () => taps++,
                ),
                PlatformIconButton(
                  key: const Key('loading-icon'),
                  label: 'Sync',
                  icon: const Text('↻'),
                  loading: true,
                  onPressed: () => taps++,
                ),
                const PlatformIconButton(
                  key: Key('disabled-icon'),
                  label: 'Unavailable',
                  icon: Text('脳'),
                  onPressed: null,
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        if (kit.id == PlatformKitIds.material) {
          expect(find.byType(IconButton), findsNWidgets(5));
        } else {
          expect(find.byType(CupertinoButton), findsNWidgets(5));
        }
        expect(find.bySemanticsLabel(RegExp('Favorite')), findsWidgets);
        expect(find.bySemanticsLabel(RegExp('More options')), findsWidgets);
        expect(find.bySemanticsLabel(RegExp('Unavailable')), findsWidgets);

        await tester.tap(find.byKey(const Key('primary-icon')));
        await tester.tap(find.byKey(const Key('plain-icon')));
        await tester.tap(find.byKey(const Key('destructive-icon')));
        await tester.tap(
          find.byKey(const Key('loading-icon')),
          warnIfMissed: false,
        );
        await tester.tap(
          find.byKey(const Key('disabled-icon')),
          warnIfMissed: false,
        );
        await tester.pump();

        expect(taps, 3);
        semantics.dispose();
      });

      testWidgets(
        'text field forwards edits and displays label, hint and error',
        (WidgetTester tester) async {
          final SemanticsHandle semantics = tester.ensureSemantics();
          final TextEditingController controller = TextEditingController();
          addTearDown(controller.dispose);
          final List<String> changes = <String>[];
          String? submitted;

          await tester.pumpWidget(
            contractHost(
              kit,
              SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    PlatformTextField(
                      controller: controller,
                      label: 'Name',
                      hintText: 'Your name',
                      errorText: 'Name is required',
                      textInputAction: TextInputAction.done,
                      onChanged: changes.add,
                      onSubmitted: (String value) => submitted = value,
                    ),
                    const SizedBox(height: 16),
                    const PlatformTextField(
                      label: 'Empty',
                      hintText: 'No controller',
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Name'), findsOneWidget);
          expect(find.text('Your name'), findsOneWidget);
          expect(find.text('Name is required'), findsOneWidget);
          expect(find.byType(EditableText), findsNWidgets(2));
          final SemanticsNode fieldNode = tester.getSemantics(
            find.byType(EditableText).first,
          );
          expect(fieldNode.label, contains('Name'));
          expect(fieldNode.hint, contains('Name is required'));

          await tester.enterText(find.byType(EditableText).first, 'Grace');
          await tester.pump();
          expect(changes, <String>['Grace']);
          expect(controller.text, 'Grace');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pump();
          expect(submitted, 'Grace');

          await tester.enterText(find.byType(EditableText).last, 'Linus');
          await tester.pump();
          expect(find.text('Linus'), findsOneWidget);
          semantics.dispose();
        },
      );

      testWidgets(
        'disabled text field is natively disabled and rejects focus',
        (WidgetTester tester) async {
          final SemanticsHandle semantics = tester.ensureSemantics();
          final TextEditingController controller = TextEditingController(
            text: 'Locked',
          );
          addTearDown(controller.dispose);
          final List<String> changes = <String>[];

          await tester.pumpWidget(
            contractHost(
              kit,
              SizedBox(
                width: 420,
                child: PlatformTextField(
                  controller: controller,
                  label: 'Locked field',
                  enabled: false,
                  onChanged: changes.add,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          if (kit.id == PlatformKitIds.material) {
            expect(
              tester.widget<TextField>(find.byType(TextField)).enabled,
              isFalse,
            );
          } else {
            expect(
              tester
                  .widget<CupertinoTextField>(find.byType(CupertinoTextField))
                  .enabled,
              isFalse,
            );
          }
          expect(
            tester
                .getSemantics(find.byType(EditableText))
                .flagsCollection
                .isEnabled,
            isNot(Tristate.isTrue),
          );

          await tester.tap(find.byType(PlatformTextField), warnIfMissed: false);
          await tester.pump();
          expect(tester.testTextInput.isVisible, isFalse);
          expect(controller.text, 'Locked');
          expect(changes, isEmpty);
          semantics.dispose();
        },
      );

      testWidgets('switch toggles and exposes its semantic label', (
        WidgetTester tester,
      ) async {
        final SemanticsHandle semantics = tester.ensureSemantics();
        bool value = false;
        final List<bool> changes = <bool>[];

        await tester.pumpWidget(
          contractHost(
            kit,
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return PlatformSwitch(
                  value: value,
                  semanticLabel: 'Notifications',
                  onChanged: (bool next) {
                    setState(() => value = next);
                    changes.add(next);
                  },
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel(RegExp('Notifications')), findsWidgets);
        if (kit.id == PlatformKitIds.material) {
          expect(find.byType(Switch), findsOneWidget);
        } else {
          expect(find.byType(CupertinoSwitch), findsOneWidget);
        }

        await tester.tap(find.byType(PlatformSwitch));
        await tester.pumpAndSettle();
        expect(value, isTrue);
        expect(changes, <bool>[true]);

        await tester.tap(find.byType(PlatformSwitch));
        await tester.pumpAndSettle();
        expect(value, isFalse);
        expect(changes, <bool>[true, false]);
        semantics.dispose();
      });

      testWidgets('disabled switch and slider ignore pointer input', (
        WidgetTester tester,
      ) async {
        final SemanticsHandle semantics = tester.ensureSemantics();

        await tester.pumpWidget(
          contractHost(
            kit,
            const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PlatformSwitch(
                  value: false,
                  semanticLabel: 'Disabled switch',
                  onChanged: null,
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: 360,
                  child: PlatformSlider(
                    value: 0.5,
                    semanticLabel: 'Disabled slider',
                    onChanged: null,
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(PlatformSwitch), warnIfMissed: false);
        await tester.drag(find.byType(PlatformSlider), const Offset(120, 0));
        await tester.pumpAndSettle();

        expect(
          tester.widget<PlatformSwitch>(find.byType(PlatformSwitch)).value,
          isFalse,
        );
        expect(
          tester.widget<PlatformSlider>(find.byType(PlatformSlider)).value,
          0.5,
        );
        if (kit.id == PlatformKitIds.material) {
          expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
          expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
          expect(
            tester.getSemantics(find.byType(Switch)).flagsCollection.isEnabled,
            isNot(Tristate.isTrue),
          );
          expect(
            tester.getSemantics(find.byType(Slider)).flagsCollection.isEnabled,
            isNot(Tristate.isTrue),
          );
        } else {
          expect(
            tester
                .widget<CupertinoSwitch>(find.byType(CupertinoSwitch))
                .onChanged,
            isNull,
          );
          expect(
            tester
                .widget<CupertinoSlider>(find.byType(CupertinoSlider))
                .onChanged,
            isNull,
          );
          expect(
            tester
                .getSemantics(find.byType(CupertinoSwitch))
                .flagsCollection
                .isEnabled,
            isNot(Tristate.isTrue),
          );
          expect(
            tester
                .getSemantics(find.byType(CupertinoSlider))
                .flagsCollection
                .isEnabled,
            isNot(Tristate.isTrue),
          );
        }
        semantics.dispose();
      });

      testWidgets('slider forwards changes and end-of-interaction value', (
        WidgetTester tester,
      ) async {
        final SemanticsHandle semantics = tester.ensureSemantics();
        double value = 0.5;
        double? started;
        double? ended;

        await tester.pumpWidget(
          contractHost(
            kit,
            SizedBox(
              width: 420,
              child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return PlatformSlider(
                    value: value,
                    min: 0,
                    max: 1,
                    divisions: 10,
                    semanticLabel: 'Progress',
                    onChanged: (double next) {
                      setState(() => value = next);
                    },
                    onChangeStart: (double next) => started = next,
                    onChangeEnd: (double next) => ended = next,
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(RegExp('Progress')), findsWidgets);

        final Offset center = tester.getCenter(find.byType(PlatformSlider));
        await tester.dragFrom(center, const Offset(140, 0));
        await tester.pumpAndSettle();

        expect(value, greaterThan(0.5));
        expect(started, isNotNull);
        expect(ended, isNotNull);
        expect(ended, value);
        semantics.dispose();
      });

      testWidgets('activity indicators render all sizes with labels', (
        WidgetTester tester,
      ) async {
        final SemanticsHandle semantics = tester.ensureSemantics();

        await tester.pumpWidget(
          contractHost(
            kit,
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PlatformActivityIndicator(
                  size: PlatformControlSize.small,
                  semanticLabel: 'Small loading',
                ),
                SizedBox(width: 16),
                PlatformActivityIndicator(semanticLabel: 'Medium loading'),
                SizedBox(width: 16),
                PlatformActivityIndicator(
                  size: PlatformControlSize.large,
                  semanticLabel: 'Large loading',
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        for (final String label in <String>[
          'Small loading',
          'Medium loading',
          'Large loading',
        ]) {
          expect(find.bySemanticsLabel(RegExp(label)), findsWidgets);
        }
        if (kit.id == PlatformKitIds.material) {
          expect(find.byType(CircularProgressIndicator), findsNWidgets(3));
        } else {
          expect(find.byType(CupertinoActivityIndicator), findsNWidgets(3));
        }
        semantics.dispose();
      });

      testWidgets('dialog returns action values and ignores disabled actions', (
        WidgetTester tester,
      ) async {
        String? result = 'unchanged';

        await tester.pumpWidget(
          contractHost(
            kit,
            Builder(
              builder: (BuildContext context) {
                return PlatformButton(
                  label: 'Open dialog',
                  onPressed: () async {
                    result = await showPlatformDialog<String>(
                      context: context,
                      title: 'Delete draft?',
                      message: 'This cannot be undone.',
                      actions: const <PlatformAction<String>>[
                        PlatformAction<String>(
                          label: 'Disabled action',
                          value: 'disabled',
                          enabled: false,
                        ),
                        PlatformAction<String>(
                          label: 'Cancel',
                          role: PlatformActionRole.cancel,
                        ),
                        PlatformAction<String>(
                          label: 'Delete',
                          value: 'delete',
                          role: PlatformActionRole.destructive,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open dialog'));
        await tester.pumpAndSettle();
        expect(find.text('Delete draft?'), findsOneWidget);
        expect(find.text('This cannot be undone.'), findsOneWidget);
        if (kit.id == PlatformKitIds.material) {
          expect(
            tester
                .widget<TextButton>(
                  find.widgetWithText(TextButton, 'Disabled action'),
                )
                .onPressed,
            isNull,
          );
        } else {
          expect(
            tester
                .widget<CupertinoDialogAction>(
                  find.widgetWithText(CupertinoDialogAction, 'Disabled action'),
                )
                .onPressed,
            isNull,
          );
        }

        await tester.tap(find.text('Disabled action'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Delete draft?'), findsOneWidget);

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(result, 'delete');
        expect(find.text('Delete draft?'), findsNothing);

        await tester.tap(find.text('Open dialog'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(result, isNull);
      });

      testWidgets('dialog maps action roles and allows an absent message', (
        WidgetTester tester,
      ) async {
        String? result;

        await tester.pumpWidget(
          contractHost(
            kit,
            Builder(
              builder: (BuildContext context) {
                return PlatformButton(
                  label: 'Open role dialog',
                  onPressed: () async {
                    result = await showPlatformDialog<String>(
                      context: context,
                      title: 'Role dialog',
                      actions: const <PlatformAction<String>>[
                        PlatformAction<String>(
                          label: 'Primary',
                          value: 'primary',
                          role: PlatformActionRole.primary,
                        ),
                        PlatformAction<String>(
                          label: 'Destructive',
                          value: 'destructive',
                          role: PlatformActionRole.destructive,
                        ),
                        PlatformAction<String>(
                          label: 'Normal',
                          value: 'normal',
                        ),
                        PlatformAction<String>(
                          label: 'Cancel',
                          value: 'cancel',
                          role: PlatformActionRole.cancel,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open role dialog'));
        await tester.pumpAndSettle();

        if (kit.id == PlatformKitIds.material) {
          final AlertDialog dialog = tester.widget<AlertDialog>(
            find.byType(AlertDialog),
          );
          expect(dialog.content, isNull);
          expect(find.widgetWithText(FilledButton, 'Primary'), findsOneWidget);
          expect(
            find.widgetWithText(TextButton, 'Destructive'),
            findsOneWidget,
          );
          expect(find.widgetWithText(TextButton, 'Normal'), findsOneWidget);
          expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
          final TextButton destructive = tester.widget<TextButton>(
            find.widgetWithText(TextButton, 'Destructive'),
          );
          final Color error = Theme.of(tester.element(find.byType(AlertDialog)))
              .colorScheme
              .error;
          expect(
            destructive.style?.foregroundColor?.resolve(<WidgetState>{}),
            error,
          );
        } else {
          final CupertinoAlertDialog dialog = tester
              .widget<CupertinoAlertDialog>(find.byType(CupertinoAlertDialog));
          expect(dialog.content, isNull);
          CupertinoDialogAction actionFor(String label) {
            return tester.widget<CupertinoDialogAction>(
              find.widgetWithText(CupertinoDialogAction, label),
            );
          }

          expect(actionFor('Primary').isDefaultAction, isTrue);
          expect(actionFor('Primary').isDestructiveAction, isFalse);
          expect(actionFor('Destructive').isDefaultAction, isFalse);
          expect(actionFor('Destructive').isDestructiveAction, isTrue);
          for (final String label in <String>['Normal', 'Cancel']) {
            expect(actionFor(label).isDefaultAction, isFalse);
            expect(actionFor(label).isDestructiveAction, isFalse);
          }
        }

        await tester.tap(find.text('Primary'));
        await tester.pumpAndSettle();
        expect(result, 'primary');
      });

      testWidgets('dialog respects barrierDismissible and system back', (
        WidgetTester tester,
      ) async {
        String? result = 'sentinel';

        await tester.pumpWidget(
          contractHost(
            kit,
            Builder(
              builder: (BuildContext context) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    PlatformButton(
                      label: 'Open dismissible',
                      onPressed: () async {
                        result = await showPlatformDialog<String>(
                          context: context,
                          title: 'Dismissible dialog',
                          message: 'Tap the barrier to close.',
                          actions: const <PlatformAction<String>>[
                            PlatformAction<String>(
                              label: 'OK',
                              value: 'ok',
                              role: PlatformActionRole.primary,
                            ),
                          ],
                        );
                      },
                    ),
                    PlatformButton(
                      label: 'Open blocking',
                      variant: PlatformButtonVariant.secondary,
                      onPressed: () async {
                        result = await showPlatformDialog<String>(
                          context: context,
                          title: 'Blocking dialog',
                          message: 'The barrier and system back are disabled.',
                          barrierDismissible: false,
                          actions: const <PlatformAction<String>>[
                            PlatformAction<String>(
                              label: 'Acknowledge',
                              value: 'acknowledged',
                              role: PlatformActionRole.primary,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open dismissible'));
        await tester.pumpAndSettle();
        expect(find.text('Dismissible dialog'), findsOneWidget);
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(find.text('Dismissible dialog'), findsNothing);
        expect(result, isNull);

        result = 'sentinel';
        await tester.tap(find.text('Open blocking'));
        await tester.pumpAndSettle();
        expect(find.text('Blocking dialog'), findsOneWidget);

        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(find.text('Blocking dialog'), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Blocking dialog'), findsOneWidget);

        await tester.tap(find.text('Acknowledge'));
        await tester.pumpAndSettle();
        expect(find.text('Blocking dialog'), findsNothing);
        expect(result, 'acknowledged');
      });

      testWidgets('action sheet returns primary and cancel values', (
        WidgetTester tester,
      ) async {
        final SemanticsHandle semantics = tester.ensureSemantics();
        String? result = 'unchanged';

        await tester.pumpWidget(
          contractHost(
            kit,
            Builder(
              builder: (BuildContext context) {
                return PlatformButton(
                  label: 'Open sheet',
                  onPressed: () async {
                    result = await showPlatformActionSheet<String>(
                      context: context,
                      title: 'Share choices',
                      message: 'Pick one destination.',
                      actions: const <PlatformAction<String>>[
                        PlatformAction<String>(
                          label: 'Save offline',
                          value: 'save',
                          enabled: false,
                        ),
                        PlatformAction<String>(
                          label: 'Copy link',
                          value: 'copy',
                        ),
                        PlatformAction<String>(
                          label: 'Share now',
                          value: 'share',
                          role: PlatformActionRole.primary,
                        ),
                        PlatformAction<String>(
                          label: 'Cancel',
                          value: 'cancel',
                          role: PlatformActionRole.cancel,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Share choices'), findsOneWidget);
        expect(find.text('Pick one destination.'), findsOneWidget);
        if (kit.id == PlatformKitIds.material) {
          final ListTile disabledTile = tester.widget<ListTile>(
            find.ancestor(
              of: find.text('Save offline'),
              matching: find.byType(ListTile),
            ),
          );
          expect(disabledTile.enabled, isFalse);
          expect(disabledTile.onTap, isNull);
        } else {
          final Finder disabledSemantics = find.bySemanticsLabel(
            'Save offline',
          );
          expect(disabledSemantics, findsOneWidget);
          expect(
            tester.getSemantics(disabledSemantics).flagsCollection.isEnabled,
            isNot(Tristate.isTrue),
          );
        }

        await tester.tap(find.text('Save offline'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Share choices'), findsOneWidget);

        await tester.tap(find.text('Copy link'));
        await tester.pumpAndSettle();
        expect(result, 'copy');
        expect(find.text('Share choices'), findsNothing);

        await tester.tap(find.text('Open sheet'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(result, 'cancel');
        expect(find.text('Share choices'), findsNothing);

        await tester.tap(find.text('Open sheet'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Share now'));
        await tester.pumpAndSettle();
        expect(result, 'share');
        semantics.dispose();
      });

      testWidgets('action sheet maps roles and allows absent headings', (
        WidgetTester tester,
      ) async {
        String? result;

        await tester.pumpWidget(
          contractHost(
            kit,
            Builder(
              builder: (BuildContext context) {
                return PlatformButton(
                  label: 'Open role sheet',
                  onPressed: () async {
                    result = await showPlatformActionSheet<String>(
                      context: context,
                      actions: const <PlatformAction<String>>[
                        PlatformAction<String>(
                          label: 'Primary',
                          value: 'primary',
                          role: PlatformActionRole.primary,
                        ),
                        PlatformAction<String>(
                          label: 'Destructive',
                          value: 'destructive',
                          role: PlatformActionRole.destructive,
                        ),
                        PlatformAction<String>(
                          label: 'Normal',
                          value: 'normal',
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open role sheet'));
        await tester.pumpAndSettle();

        if (kit.id == PlatformKitIds.material) {
          expect(find.byType(Divider), findsNothing);
          expect(find.byType(ListTile), findsNWidgets(3));
          ListTile tileFor(String label) {
            return tester.widget<ListTile>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(ListTile),
              ),
            );
          }

          final ColorScheme colors = Theme.of(
            tester.element(find.byType(ListTile).first),
          ).colorScheme;
          expect(tileFor('Primary').textColor, colors.primary);
          expect(tileFor('Destructive').textColor, colors.error);
          expect(tileFor('Normal').textColor, isNull);
          expect(
            tester.widget<Text>(find.text('Primary')).style?.fontWeight,
            FontWeight.w600,
          );
          expect(
            tester.widget<Text>(find.text('Destructive')).style?.fontWeight,
            isNull,
          );
        } else {
          final CupertinoActionSheet sheet = tester
              .widget<CupertinoActionSheet>(find.byType(CupertinoActionSheet));
          expect(sheet.title, isNull);
          expect(sheet.message, isNull);
          expect(sheet.cancelButton, isNull);

          CupertinoActionSheetAction actionFor(String label) {
            return tester.widget<CupertinoActionSheetAction>(
              find.widgetWithText(CupertinoActionSheetAction, label),
            );
          }

          expect(actionFor('Primary').isDefaultAction, isTrue);
          expect(actionFor('Primary').isDestructiveAction, isFalse);
          expect(actionFor('Destructive').isDefaultAction, isFalse);
          expect(actionFor('Destructive').isDestructiveAction, isTrue);
          expect(actionFor('Normal').isDefaultAction, isFalse);
          expect(actionFor('Normal').isDestructiveAction, isFalse);
        }

        await tester.tap(find.text('Primary'));
        await tester.pumpAndSettle();
        expect(result, 'primary');
      });

      testWidgets('action sheet respects barrierDismissible and system back', (
        WidgetTester tester,
      ) async {
        String? result = 'sentinel';

        await tester.pumpWidget(
          contractHost(
            kit,
            Builder(
              builder: (BuildContext context) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    PlatformButton(
                      label: 'Open dismissible sheet',
                      onPressed: () async {
                        result = await showPlatformActionSheet<String>(
                          context: context,
                          title: 'Dismissible sheet',
                          actions: const <PlatformAction<String>>[
                            PlatformAction<String>(
                              label: 'Done',
                              value: 'done',
                            ),
                          ],
                        );
                      },
                    ),
                    PlatformButton(
                      label: 'Open blocking sheet',
                      variant: PlatformButtonVariant.secondary,
                      onPressed: () async {
                        result = await showPlatformActionSheet<String>(
                          context: context,
                          title: 'Blocking sheet',
                          barrierDismissible: false,
                          actions: const <PlatformAction<String>>[
                            PlatformAction<String>(
                              label: 'Finish',
                              value: 'finished',
                              role: PlatformActionRole.primary,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open dismissible sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Dismissible sheet'), findsOneWidget);
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(find.text('Dismissible sheet'), findsNothing);
        expect(result, isNull);

        result = 'sentinel';
        await tester.tap(find.text('Open blocking sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Blocking sheet'), findsOneWidget);

        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(find.text('Blocking sheet'), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Blocking sheet'), findsOneWidget);

        await tester.tap(find.text('Finish'));
        await tester.pumpAndSettle();
        expect(find.text('Blocking sheet'), findsNothing);
        expect(result, 'finished');
      });
    });
  }
}
