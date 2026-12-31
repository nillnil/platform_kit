import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit_core/platform_kit_core.dart';

final class _ButtonRecorder implements PlatformButtonBuilder {
  final List<PlatformButtonSpec> specs = <PlatformButtonSpec>[];

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    specs.add(spec);
    return TextButton(onPressed: spec.onPressed, child: Text(spec.label));
  }
}

final class _IconButtonRecorder implements PlatformIconButtonBuilder {
  final List<PlatformIconButtonSpec> specs = <PlatformIconButtonSpec>[];

  @override
  Widget buildIconButton(BuildContext context, PlatformIconButtonSpec spec) {
    specs.add(spec);
    return IconButton(
      tooltip: spec.label,
      onPressed: spec.onPressed,
      icon: spec.icon,
    );
  }
}

final class _TextFieldRecorder implements PlatformTextFieldBuilder {
  final List<PlatformTextFieldSpec> specs = <PlatformTextFieldSpec>[];

  @override
  Widget buildTextField(BuildContext context, PlatformTextFieldSpec spec) {
    specs.add(spec);
    return const SizedBox.shrink();
  }
}

final class _SwitchRecorder implements PlatformSwitchBuilder {
  final List<PlatformSwitchSpec> specs = <PlatformSwitchSpec>[];

  @override
  Widget buildSwitch(BuildContext context, PlatformSwitchSpec spec) {
    specs.add(spec);
    return Switch(value: spec.value, onChanged: spec.onChanged);
  }
}

final class _SliderRecorder implements PlatformSliderBuilder {
  final List<PlatformSliderSpec> specs = <PlatformSliderSpec>[];

  @override
  Widget buildSlider(BuildContext context, PlatformSliderSpec spec) {
    specs.add(spec);
    return Slider(
      value: spec.value,
      min: spec.min,
      max: spec.max,
      divisions: spec.divisions,
      onChanged: spec.onChanged,
      onChangeStart: spec.onChangeStart,
      onChangeEnd: spec.onChangeEnd,
      semanticFormatterCallback: (double value) =>
          '${spec.semanticLabel}: $value',
    );
  }
}

final class _IndicatorRecorder implements PlatformActivityIndicatorBuilder {
  final List<PlatformActivityIndicatorSpec> specs =
      <PlatformActivityIndicatorSpec>[];

  @override
  Widget buildActivityIndicator(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
  ) {
    specs.add(spec);
    return const SizedBox.shrink();
  }
}

final class _DialogRecorder implements PlatformDialogPresenter {
  final List<PlatformDialogSpec<Object?>> specs =
      <PlatformDialogSpec<Object?>>[];

  @override
  Future<T?> presentDialog<T>(
    BuildContext context,
    PlatformDialogSpec<T> spec,
  ) async {
    specs.add(spec);
    return 'dialog-result' as T?;
  }
}

final class _SheetRecorder implements PlatformActionSheetPresenter {
  final List<PlatformActionSheetSpec<Object?>> specs =
      <PlatformActionSheetSpec<Object?>>[];

  @override
  Future<T?> presentActionSheet<T>(
    BuildContext context,
    PlatformActionSheetSpec<T> spec,
  ) async {
    specs.add(spec);
    return 'sheet-result' as T?;
  }
}

final class _AppBarRecorder implements PlatformAppBarBuilder {
  final List<PlatformAppBarSpec> specs = <PlatformAppBarSpec>[];

  @override
  Widget buildAppBar(BuildContext context, PlatformAppBarSpec spec) {
    specs.add(spec);
    return const SizedBox.shrink();
  }
}

final class _CheckboxRecorder implements PlatformCheckboxBuilder {
  final List<PlatformCheckboxSpec> specs = <PlatformCheckboxSpec>[];

  @override
  Widget buildCheckbox(BuildContext context, PlatformCheckboxSpec spec) {
    specs.add(spec);
    return const SizedBox.shrink();
  }
}

final class _RecordingKit extends PlatformKit {
  const _RecordingKit({
    required this.buttonBuilder,
    required this.iconButtonBuilder,
    required this.textFieldBuilder,
    required this.switchBuilder,
    required this.sliderBuilder,
    required this.activityIndicatorBuilder,
    required this.dialogPresenter,
    required this.actionSheetPresenter,
    required this.appBarBuilder,
    required this.checkboxBuilder,
  });

  @override
  bool supports() => false;

  @override
  final PlatformButtonBuilder buttonBuilder;
  @override
  final PlatformIconButtonBuilder iconButtonBuilder;
  @override
  final PlatformTextFieldBuilder textFieldBuilder;
  @override
  final PlatformSwitchBuilder switchBuilder;
  @override
  final PlatformSliderBuilder sliderBuilder;
  @override
  final PlatformActivityIndicatorBuilder activityIndicatorBuilder;
  @override
  final PlatformDialogPresenter dialogPresenter;
  @override
  final PlatformActionSheetPresenter actionSheetPresenter;
  @override
  final PlatformAppBarBuilder appBarBuilder;
  @override
  final PlatformCheckboxBuilder checkboxBuilder;
}

void main() {
  testWidgets(
    'semantic components forward complete specs to every capability',
    (WidgetTester tester) async {
      final _ButtonRecorder buttons = _ButtonRecorder();
      final _IconButtonRecorder iconButtons = _IconButtonRecorder();
      final _TextFieldRecorder textFields = _TextFieldRecorder();
      final _SwitchRecorder switches = _SwitchRecorder();
      final _SliderRecorder sliders = _SliderRecorder();
      final _IndicatorRecorder indicators = _IndicatorRecorder();
      final _DialogRecorder dialogs = _DialogRecorder();
      final _SheetRecorder sheets = _SheetRecorder();
      final _AppBarRecorder appBars = _AppBarRecorder();
      final _CheckboxRecorder checkboxes = _CheckboxRecorder();
      final PlatformKit kit = _RecordingKit(
        buttonBuilder: buttons,
        iconButtonBuilder: iconButtons,
        textFieldBuilder: textFields,
        switchBuilder: switches,
        sliderBuilder: sliders,
        activityIndicatorBuilder: indicators,
        dialogPresenter: dialogs,
        actionSheetPresenter: sheets,
        appBarBuilder: appBars,
        checkboxBuilder: checkboxes,
      );

      final TextEditingController controller = TextEditingController();
      final FocusNode focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);

      int buttonTaps = 0;
      int iconTaps = 0;
      final List<String> textChanges = <String>[];
      String? submitted;
      final List<bool> switchChanges = <bool>[];
      final List<double> sliderChanges = <double>[];
      final List<double> sliderStarts = <double>[];
      final List<double> sliderEnds = <double>[];
      String? dialogResult;
      String? sheetResult;
      final List<bool?> checkboxChanges = <bool?>[];

      await tester.pumpWidget(
        MaterialApp(
          home: PlatformKitScope(
            kit: kit,
            child: Scaffold(
              body: SingleChildScrollView(
                child: Builder(
                  builder: (BuildContext context) {
                    return Column(
                      children: <Widget>[
                        PlatformButton(
                          label: 'Submit',
                          variant: PlatformButtonVariant.destructive,
                          size: PlatformControlSize.large,
                          loading: true,
                          leading: const Text('L'),
                          trailing: const Text('T'),
                          expand: true,
                          onPressed: () => buttonTaps++,
                        ),
                        PlatformIconButton(
                          icon: const Icon(Icons.star),
                          label: 'Favorite',
                          variant: PlatformButtonVariant.secondary,
                          size: PlatformControlSize.small,
                          loading: true,
                          onPressed: () => iconTaps++,
                        ),
                        PlatformTextField(
                          controller: controller,
                          focusNode: focusNode,
                          label: 'Email',
                          hintText: 'you@example.com',
                          errorText: 'Required',
                          obscureText: true,
                          enabled: false,
                          readOnly: true,
                          autofocus: true,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.search,
                          onChanged: textChanges.add,
                          onSubmitted: (String value) => submitted = value,
                        ),
                        PlatformSwitch(
                          value: true,
                          semanticLabel: 'Notifications',
                          onChanged: switchChanges.add,
                        ),
                        PlatformSlider(
                          value: 0.3,
                          min: 0.1,
                          max: 0.9,
                          divisions: 4,
                          semanticLabel: 'Volume',
                          onChanged: sliderChanges.add,
                          onChangeStart: sliderStarts.add,
                          onChangeEnd: sliderEnds.add,
                        ),
                        const PlatformActivityIndicator(
                          size: PlatformControlSize.large,
                          semanticLabel: 'Loading',
                        ),
                        PlatformAppBar(
                          title: 'Details',
                          leading: const Text('L'),
                          actions: const <Widget>[Text('A')],
                          centerTitle: false,
                          automaticallyImplyLeading: false,
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                        ),
                        PlatformCheckbox(
                          value: null,
                          tristate: true,
                          onChanged: checkboxChanges.add,
                          activeColor: Colors.green,
                          semanticLabel: 'Partial selection',
                        ),
                        PlatformButton(
                          label: 'Open dialog',
                          onPressed: () async {
                            dialogResult = await showPlatformDialog<String>(
                              context: context,
                              title: 'Title',
                              message: 'Message',
                              barrierDismissible: false,
                              actions: const <PlatformAction<String>>[
                                PlatformAction<String>(
                                  label: 'Confirm',
                                  value: 'confirm',
                                  role: PlatformActionRole.primary,
                                ),
                              ],
                            );
                          },
                        ),
                        PlatformButton(
                          label: 'Open sheet',
                          onPressed: () async {
                            sheetResult = await showPlatformActionSheet<String>(
                              context: context,
                              title: 'Sheet title',
                              message: 'Sheet message',
                              actions: const <PlatformAction<String>>[
                                PlatformAction<String>(
                                  label: 'Copy',
                                  value: 'copy',
                                  role: PlatformActionRole.cancel,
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
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(buttons.specs, hasLength(3));
      final PlatformButtonSpec button = buttons.specs.first;
      expect(button.label, 'Submit');
      expect(button.variant, PlatformButtonVariant.destructive);
      expect(button.size, PlatformControlSize.large);
      expect(button.loading, isTrue);
      expect(button.expand, isTrue);
      expect((button.leading! as Text).data, 'L');
      expect((button.trailing! as Text).data, 'T');
      button.onPressed!();
      expect(buttonTaps, 1);

      final PlatformIconButtonSpec icon = iconButtons.specs.single;
      expect(icon.label, 'Favorite');
      expect(icon.variant, PlatformButtonVariant.secondary);
      expect(icon.size, PlatformControlSize.small);
      expect(icon.loading, isTrue);
      expect(icon.onPressed, isNotNull);
      expect((icon.icon as Icon).icon, Icons.star);
      icon.onPressed!();
      expect(iconTaps, 1);

      final PlatformTextFieldSpec field = textFields.specs.single;
      expect(field.controller, same(controller));
      expect(field.focusNode, same(focusNode));
      expect(field.label, 'Email');
      expect(field.hintText, 'you@example.com');
      expect(field.errorText, 'Required');
      expect(field.obscureText, isTrue);
      expect(field.enabled, isFalse);
      expect(field.readOnly, isTrue);
      expect(field.autofocus, isTrue);
      expect(field.keyboardType, TextInputType.emailAddress);
      expect(field.textInputAction, TextInputAction.search);
      field.onChanged!('a');
      field.onSubmitted!('a');
      expect(textChanges, <String>['a']);
      expect(submitted, 'a');

      final PlatformSwitchSpec toggle = switches.specs.single;
      expect(toggle.value, isTrue);
      expect(toggle.semanticLabel, 'Notifications');
      expect(toggle.onChanged, isNotNull);
      toggle.onChanged!(false);
      expect(switchChanges, <bool>[false]);

      final PlatformSliderSpec slider = sliders.specs.single;
      expect(slider.value, 0.3);
      expect(slider.min, 0.1);
      expect(slider.max, 0.9);
      expect(slider.divisions, 4);
      expect(slider.semanticLabel, 'Volume');
      slider.onChanged!(0.5);
      slider.onChangeStart!(0.3);
      slider.onChangeEnd!(0.5);
      expect(sliderChanges, <double>[0.5]);
      expect(sliderStarts, <double>[0.3]);
      expect(sliderEnds, <double>[0.5]);

      final PlatformActivityIndicatorSpec indicator = indicators.specs.single;
      expect(indicator.size, PlatformControlSize.large);
      expect(indicator.semanticLabel, 'Loading');

      final PlatformAppBarSpec appBar = appBars.specs.single;
      expect(appBar.title, 'Details');
      expect((appBar.leading! as Text).data, 'L');
      expect((appBar.actions.single as Text).data, 'A');
      expect(appBar.centerTitle, isFalse);
      expect(appBar.automaticallyImplyLeading, isFalse);
      expect(appBar.backgroundColor, Colors.amber);
      expect(appBar.foregroundColor, Colors.black);

      final PlatformCheckboxSpec checkbox = checkboxes.specs.single;
      expect(checkbox.value, isNull);
      expect(checkbox.tristate, isTrue);
      expect(checkbox.onChanged, isNotNull);
      expect(checkbox.activeColor, Colors.green);
      expect(checkbox.semanticLabel, 'Partial selection');
      checkbox.onChanged!(true);
      expect(checkboxChanges, <bool?>[true]);

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      expect(dialogResult, 'dialog-result');
      final PlatformDialogSpec<Object?> dialog = dialogs.specs.single;
      expect(dialog.title, 'Title');
      expect(dialog.message, 'Message');
      expect(dialog.barrierDismissible, isFalse);
      expect(dialog.actions.single.label, 'Confirm');
      expect(dialog.actions.single.value, 'confirm');
      expect(dialog.actions.single.role, PlatformActionRole.primary);

      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      expect(sheetResult, 'sheet-result');
      final PlatformActionSheetSpec<Object?> sheet = sheets.specs.single;
      expect(sheet.title, 'Sheet title');
      expect(sheet.message, 'Sheet message');
      expect(sheet.barrierDismissible, isTrue);
      expect(sheet.actions.single.label, 'Copy');
      expect(sheet.actions.single.value, 'copy');
      expect(sheet.actions.single.role, PlatformActionRole.cancel);
    },
  );
}
