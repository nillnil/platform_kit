import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/platform_types.dart';

const Object _unset = Object();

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
    this.overrides = const <Object>[],
  });

  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final Widget? leading;
  final Widget? trailing;
  final bool expand;
  final List<Object> overrides;

  PlatformButtonSpec copyWith({
    Object? label = _unset,
    Object? onPressed = _unset,
    Object? variant = _unset,
    Object? size = _unset,
    Object? loading = _unset,
    Object? leading = _unset,
    Object? trailing = _unset,
    Object? expand = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformButtonSpec(
      label: identical(label, _unset) ? this.label : label as String,
      onPressed: identical(onPressed, _unset)
          ? this.onPressed
          : onPressed as VoidCallback?,
      variant: identical(variant, _unset)
          ? this.variant
          : variant as PlatformButtonVariant,
      size: identical(size, _unset) ? this.size : size as PlatformControlSize,
      loading: identical(loading, _unset) ? this.loading : loading as bool,
      leading: identical(leading, _unset) ? this.leading : leading as Widget?,
      trailing: identical(trailing, _unset)
          ? this.trailing
          : trailing as Widget?,
      expand: identical(expand, _unset) ? this.expand : expand as bool,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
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
    this.overrides = const <Object>[],
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final PlatformButtonVariant variant;
  final PlatformControlSize size;
  final bool loading;
  final List<Object> overrides;

  PlatformIconButtonSpec copyWith({
    Object? icon = _unset,
    Object? label = _unset,
    Object? onPressed = _unset,
    Object? variant = _unset,
    Object? size = _unset,
    Object? loading = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformIconButtonSpec(
      icon: identical(icon, _unset) ? this.icon : icon as Widget,
      label: identical(label, _unset) ? this.label : label as String,
      onPressed: identical(onPressed, _unset)
          ? this.onPressed
          : onPressed as VoidCallback?,
      variant: identical(variant, _unset)
          ? this.variant
          : variant as PlatformButtonVariant,
      size: identical(size, _unset) ? this.size : size as PlatformControlSize,
      loading: identical(loading, _unset) ? this.loading : loading as bool,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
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
    this.overrides = const <Object>[],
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
  final List<Object> overrides;

  PlatformTextFieldSpec copyWith({
    Object? controller = _unset,
    Object? focusNode = _unset,
    Object? label = _unset,
    Object? hintText = _unset,
    Object? errorText = _unset,
    Object? obscureText = _unset,
    Object? enabled = _unset,
    Object? readOnly = _unset,
    Object? autofocus = _unset,
    Object? keyboardType = _unset,
    Object? textInputAction = _unset,
    Object? onChanged = _unset,
    Object? onSubmitted = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformTextFieldSpec(
      controller: identical(controller, _unset)
          ? this.controller
          : controller as TextEditingController?,
      focusNode: identical(focusNode, _unset)
          ? this.focusNode
          : focusNode as FocusNode?,
      label: identical(label, _unset) ? this.label : label as String?,
      hintText: identical(hintText, _unset)
          ? this.hintText
          : hintText as String?,
      errorText: identical(errorText, _unset)
          ? this.errorText
          : errorText as String?,
      obscureText: identical(obscureText, _unset)
          ? this.obscureText
          : obscureText as bool,
      enabled: identical(enabled, _unset) ? this.enabled : enabled as bool,
      readOnly: identical(readOnly, _unset) ? this.readOnly : readOnly as bool,
      autofocus: identical(autofocus, _unset)
          ? this.autofocus
          : autofocus as bool,
      keyboardType: identical(keyboardType, _unset)
          ? this.keyboardType
          : keyboardType as TextInputType?,
      textInputAction: identical(textInputAction, _unset)
          ? this.textInputAction
          : textInputAction as TextInputAction?,
      onChanged: identical(onChanged, _unset)
          ? this.onChanged
          : onChanged as ValueChanged<String>?,
      onSubmitted: identical(onSubmitted, _unset)
          ? this.onSubmitted
          : onSubmitted as ValueChanged<String>?,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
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
    this.overrides = const <Object>[],
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final List<Object> overrides;

  PlatformSwitchSpec copyWith({
    Object? value = _unset,
    Object? onChanged = _unset,
    Object? semanticLabel = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformSwitchSpec(
      value: identical(value, _unset) ? this.value : value as bool,
      onChanged: identical(onChanged, _unset)
          ? this.onChanged
          : onChanged as ValueChanged<bool>?,
      semanticLabel: identical(semanticLabel, _unset)
          ? this.semanticLabel
          : semanticLabel as String?,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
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
    this.overrides = const <Object>[],
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final String? semanticLabel;
  final List<Object> overrides;

  PlatformSliderSpec copyWith({
    Object? value = _unset,
    Object? onChanged = _unset,
    Object? min = _unset,
    Object? max = _unset,
    Object? divisions = _unset,
    Object? onChangeStart = _unset,
    Object? onChangeEnd = _unset,
    Object? semanticLabel = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformSliderSpec(
      value: identical(value, _unset) ? this.value : value as double,
      onChanged: identical(onChanged, _unset)
          ? this.onChanged
          : onChanged as ValueChanged<double>?,
      min: identical(min, _unset) ? this.min : min as double,
      max: identical(max, _unset) ? this.max : max as double,
      divisions: identical(divisions, _unset)
          ? this.divisions
          : divisions as int?,
      onChangeStart: identical(onChangeStart, _unset)
          ? this.onChangeStart
          : onChangeStart as ValueChanged<double>?,
      onChangeEnd: identical(onChangeEnd, _unset)
          ? this.onChangeEnd
          : onChangeEnd as ValueChanged<double>?,
      semanticLabel: identical(semanticLabel, _unset)
          ? this.semanticLabel
          : semanticLabel as String?,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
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
    this.overrides = const <Object>[],
  });

  final PlatformControlSize size;
  final String? semanticLabel;
  final List<Object> overrides;

  PlatformActivityIndicatorSpec copyWith({
    Object? size = _unset,
    Object? semanticLabel = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformActivityIndicatorSpec(
      size: identical(size, _unset) ? this.size : size as PlatformControlSize,
      semanticLabel: identical(semanticLabel, _unset)
          ? this.semanticLabel
          : semanticLabel as String?,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
}

/// Builds a native activity indicator for [PlatformActivityIndicator].
abstract interface class PlatformActivityIndicatorBuilder {
  Widget buildActivityIndicator(
    BuildContext context,
    PlatformActivityIndicatorSpec spec,
  );
}

/// The immutable data passed from [PlatformAppBar] to a kit implementation.
@immutable
final class PlatformAppBarSpec {
  const PlatformAppBarSpec({
    required this.title,
    required this.leading,
    required this.actions,
    required this.centerTitle,
    required this.automaticallyImplyLeading,
    required this.backgroundColor,
    required this.foregroundColor,
    this.overrides = const <Object>[],
  });

  final String? title;
  final Widget? leading;
  final List<Widget> actions;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final List<Object> overrides;

  PlatformAppBarSpec copyWith({
    Object? title = _unset,
    Object? leading = _unset,
    Object? actions = _unset,
    Object? centerTitle = _unset,
    Object? automaticallyImplyLeading = _unset,
    Object? backgroundColor = _unset,
    Object? foregroundColor = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformAppBarSpec(
      title: identical(title, _unset) ? this.title : title as String?,
      leading: identical(leading, _unset) ? this.leading : leading as Widget?,
      actions: identical(actions, _unset)
          ? this.actions
          : actions as List<Widget>,
      centerTitle: identical(centerTitle, _unset)
          ? this.centerTitle
          : centerTitle as bool,
      automaticallyImplyLeading: identical(automaticallyImplyLeading, _unset)
          ? this.automaticallyImplyLeading
          : automaticallyImplyLeading as bool,
      backgroundColor: identical(backgroundColor, _unset)
          ? this.backgroundColor
          : backgroundColor as Color?,
      foregroundColor: identical(foregroundColor, _unset)
          ? this.foregroundColor
          : foregroundColor as Color?,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
}

/// Builds a native app bar for [PlatformAppBar].
abstract interface class PlatformAppBarBuilder {
  Widget buildAppBar(BuildContext context, PlatformAppBarSpec spec);
}

/// The immutable data passed from [PlatformCheckbox] to a kit implementation.
@immutable
final class PlatformCheckboxSpec {
  const PlatformCheckboxSpec({
    required this.value,
    required this.tristate,
    required this.onChanged,
    required this.activeColor,
    required this.semanticLabel,
    this.overrides = const <Object>[],
  });

  final bool? value;
  final bool tristate;
  final ValueChanged<bool?>? onChanged;
  final Color? activeColor;
  final String? semanticLabel;
  final List<Object> overrides;

  PlatformCheckboxSpec copyWith({
    Object? value = _unset,
    Object? tristate = _unset,
    Object? onChanged = _unset,
    Object? activeColor = _unset,
    Object? semanticLabel = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformCheckboxSpec(
      value: identical(value, _unset) ? this.value : value as bool?,
      tristate: identical(tristate, _unset) ? this.tristate : tristate as bool,
      onChanged: identical(onChanged, _unset)
          ? this.onChanged
          : onChanged as ValueChanged<bool?>?,
      activeColor: identical(activeColor, _unset)
          ? this.activeColor
          : activeColor as Color?,
      semanticLabel: identical(semanticLabel, _unset)
          ? this.semanticLabel
          : semanticLabel as String?,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
}

/// Builds a native checkbox for [PlatformCheckbox].
abstract interface class PlatformCheckboxBuilder {
  Widget buildCheckbox(BuildContext context, PlatformCheckboxSpec spec);
}

/// The immutable data passed from [showPlatformDialog] to a kit implementation.
@immutable
final class PlatformDialogSpec<T> {
  const PlatformDialogSpec({
    required this.title,
    this.message,
    required this.actions,
    required this.barrierDismissible,
    this.overrides = const <Object>[],
  });

  final String title;
  final String? message;
  final List<PlatformAction<T>> actions;
  final bool barrierDismissible;
  final List<Object> overrides;

  PlatformDialogSpec<T> copyWith({
    Object? title = _unset,
    Object? message = _unset,
    Object? actions = _unset,
    Object? barrierDismissible = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformDialogSpec<T>(
      title: identical(title, _unset) ? this.title : title as String,
      message: identical(message, _unset) ? this.message : message as String?,
      actions: identical(actions, _unset)
          ? this.actions
          : actions as List<PlatformAction<T>>,
      barrierDismissible: identical(barrierDismissible, _unset)
          ? this.barrierDismissible
          : barrierDismissible as bool,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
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
    this.overrides = const <Object>[],
  });

  final String? title;
  final String? message;
  final List<PlatformAction<T>> actions;
  final bool barrierDismissible;
  final List<Object> overrides;

  PlatformActionSheetSpec<T> copyWith({
    Object? title = _unset,
    Object? message = _unset,
    Object? actions = _unset,
    Object? barrierDismissible = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformActionSheetSpec<T>(
      title: identical(title, _unset) ? this.title : title as String?,
      message: identical(message, _unset) ? this.message : message as String?,
      actions: identical(actions, _unset)
          ? this.actions
          : actions as List<PlatformAction<T>>,
      barrierDismissible: identical(barrierDismissible, _unset)
          ? this.barrierDismissible
          : barrierDismissible as bool,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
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
    this.themeMode = PlatformThemeMode.system,
    this.overrides = const <Object>[],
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
  final PlatformThemeMode themeMode;

  bool get isRouter => routerConfig != null;
  final List<Object> overrides;

  PlatformAppSpec copyWith({
    Object? title = _unset,
    Object? home = _unset,
    Object? routes = _unset,
    Object? initialRoute = _unset,
    Object? onGenerateRoute = _unset,
    Object? onGenerateInitialRoutes = _unset,
    Object? onUnknownRoute = _unset,
    Object? navigatorKey = _unset,
    Object? navigatorObservers = _unset,
    Object? builder = _unset,
    Object? locale = _unset,
    Object? localizationsDelegates = _unset,
    Object? supportedLocales = _unset,
    Object? localeListResolutionCallback = _unset,
    Object? localeResolutionCallback = _unset,
    Object? debugShowCheckedModeBanner = _unset,
    Object? restorationScopeId = _unset,
    Object? routerConfig = _unset,
    Object? themeMode = _unset,
    Object? overrides = _unset,
  }) {
    return PlatformAppSpec(
      title: identical(title, _unset) ? this.title : title as String?,
      home: identical(home, _unset) ? this.home : home as Widget?,
      routes: identical(routes, _unset)
          ? this.routes
          : routes as Map<String, WidgetBuilder>,
      initialRoute: identical(initialRoute, _unset)
          ? this.initialRoute
          : initialRoute as String?,
      onGenerateRoute: identical(onGenerateRoute, _unset)
          ? this.onGenerateRoute
          : onGenerateRoute as RouteFactory?,
      onGenerateInitialRoutes: identical(onGenerateInitialRoutes, _unset)
          ? this.onGenerateInitialRoutes
          : onGenerateInitialRoutes as InitialRouteListFactory?,
      onUnknownRoute: identical(onUnknownRoute, _unset)
          ? this.onUnknownRoute
          : onUnknownRoute as RouteFactory?,
      navigatorKey: identical(navigatorKey, _unset)
          ? this.navigatorKey
          : navigatorKey as GlobalKey<NavigatorState>?,
      navigatorObservers: identical(navigatorObservers, _unset)
          ? this.navigatorObservers
          : navigatorObservers as List<NavigatorObserver>,
      builder: identical(builder, _unset)
          ? this.builder
          : builder as TransitionBuilder?,
      locale: identical(locale, _unset) ? this.locale : locale as Locale?,
      localizationsDelegates: identical(localizationsDelegates, _unset)
          ? this.localizationsDelegates
          : localizationsDelegates as Iterable<LocalizationsDelegate<dynamic>>?,
      supportedLocales: identical(supportedLocales, _unset)
          ? this.supportedLocales
          : supportedLocales as Iterable<Locale>,
      localeListResolutionCallback:
          identical(localeListResolutionCallback, _unset)
          ? this.localeListResolutionCallback
          : localeListResolutionCallback as LocaleListResolutionCallback?,
      localeResolutionCallback: identical(localeResolutionCallback, _unset)
          ? this.localeResolutionCallback
          : localeResolutionCallback as LocaleResolutionCallback?,
      debugShowCheckedModeBanner: identical(debugShowCheckedModeBanner, _unset)
          ? this.debugShowCheckedModeBanner
          : debugShowCheckedModeBanner as bool,
      restorationScopeId: identical(restorationScopeId, _unset)
          ? this.restorationScopeId
          : restorationScopeId as String?,
      routerConfig: identical(routerConfig, _unset)
          ? this.routerConfig
          : routerConfig as RouterConfig<Object>?,
      themeMode: identical(themeMode, _unset)
          ? this.themeMode
          : themeMode as PlatformThemeMode,
      overrides: identical(overrides, _unset)
          ? this.overrides
          : overrides as List<Object>,
    );
  }
}

/// Creates the native App shell for [PlatformApp].
abstract interface class PlatformAppShell {
  Widget buildApp(BuildContext context, PlatformAppSpec spec);
}

/// Wraps an existing host's routing subtree with a native provider.
abstract interface class PlatformHostWrapper {
  Widget wrapHost(BuildContext context, Widget child);
}
