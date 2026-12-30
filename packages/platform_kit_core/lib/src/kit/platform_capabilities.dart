import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/platform_types.dart';

/// The immutable data passed from [PlatformButton] to a kit implementation.
@immutable
final class PlatformButtonSpec {
  const PlatformButtonSpec({
    required this.label,
    required this.onPressed,
    required this.variant,
    required this.size,
    required this.loading,
    required this.leading,
    required this.trailing,
    required this.expand,
  });

  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final Widget? leading;
  final Widget? trailing;
  final bool expand;
}

/// Builds a native button for [PlatformButton].
abstract interface class PlatformButtonBuilder {
  Widget buildButton(BuildContext context, PlatformButtonSpec spec);
}

/// The immutable data passed from [PlatformIconButton] to a kit implementation.
@immutable
final class PlatformIconButtonSpec {
  const PlatformIconButtonSpec({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.variant,
    required this.size,
    required this.loading,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
}

/// Builds a native icon button for [PlatformIconButton].
abstract interface class PlatformIconButtonBuilder {
  Widget buildIconButton(BuildContext context, PlatformIconButtonSpec spec);
}

/// The immutable data passed from [PlatformTextField] to a kit implementation.
@immutable
final class PlatformTextFieldSpec {
  const PlatformTextFieldSpec({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hintText,
    required this.errorText,
    required this.obscureText,
    required this.enabled,
    required this.readOnly,
    required this.autofocus,
    required this.keyboardType,
    required this.textInputAction,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? errorText;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
}

/// Builds a native text field for [PlatformTextField].
abstract interface class PlatformTextFieldBuilder {
  Widget buildTextField(BuildContext context, PlatformTextFieldSpec spec);
}

/// The immutable data passed from [PlatformSwitch] to a kit implementation.
@immutable
final class PlatformSwitchSpec {
  const PlatformSwitchSpec({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
}

/// Builds a native switch for [PlatformSwitch].
abstract interface class PlatformSwitchBuilder {
  Widget buildSwitch(BuildContext context, PlatformSwitchSpec spec);
}

/// The immutable data passed from [PlatformSlider] to a kit implementation.
@immutable
final class PlatformSliderSpec {
  const PlatformSliderSpec({
    required this.value,
    required this.onChanged,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChangeStart,
    required this.onChangeEnd,
    required this.semanticLabel,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final String? semanticLabel;
}

/// Builds a native slider for [PlatformSlider].
abstract interface class PlatformSliderBuilder {
  Widget buildSlider(BuildContext context, PlatformSliderSpec spec);
}

/// The immutable data passed from [PlatformActivityIndicator] to a kit implementation.
@immutable
final class PlatformActivityIndicatorSpec {
  const PlatformActivityIndicatorSpec({
    required this.size,
    required this.semanticLabel,
  });

  final PlatformControlSize size;
  final String? semanticLabel;
}

/// Builds a native activity indicator for [PlatformActivityIndicator].
abstract interface class PlatformActivityIndicatorBuilder {
  Widget buildActivityIndicator(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
  );
}

/// The immutable data passed from [showPlatformDialog] to a kit implementation.
@immutable
final class PlatformDialogSpec<T> {
  const PlatformDialogSpec({
    required this.title,
    this.message,
    required this.actions,
    required this.barrierDismissible,
  });

  final String title;
  final String? message;
  final List<PlatformAction<T>> actions;
  final bool barrierDismissible;
}

/// Presents a native dialog for [showPlatformDialog].
abstract interface class PlatformDialogPresenter {
  Future<T?> presentDialog<T>(BuildContext context, PlatformDialogSpec<T> spec);
}

/// The immutable data passed from [showPlatformActionSheet] to a kit implementation.
@immutable
final class PlatformActionSheetSpec<T> {
  const PlatformActionSheetSpec({
    this.title,
    this.message,
    required this.actions,
    required this.barrierDismissible,
  });

  final String? title;
  final String? message;
  final List<PlatformAction<T>> actions;
  final bool barrierDismissible;
}

/// Presents a native action sheet for [showPlatformActionSheet].
abstract interface class PlatformActionSheetPresenter {
  Future<T?> presentActionSheet<T>(
    BuildContext context,
    PlatformActionSheetSpec<T> spec,
  );
}

/// Shared, theme-free App parameters handed to an [PlatformAppShell].
///
/// When [routerConfig] is non-null the App is in router mode and all ordinary
/// route fields are empty.
@immutable
final class PlatformAppSpec {
  const PlatformAppSpec({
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
    this.routerConfig,
  });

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

  bool get isRouter => routerConfig != null;
}

/// Creates the native App shell for [PlatformApp].
abstract interface class PlatformAppShell {
  Widget buildApp(BuildContext context, PlatformAppSpec spec);
}

/// Wraps an existing host's routing subtree with a native provider.
abstract interface class PlatformHostWrapper {
  Widget wrapHost(BuildContext context, Widget child);
}
