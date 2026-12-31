## 0.2.0

* `MaterialKit` accepts `theme` / `darkTheme`, supports subclass overrides of
  capability getters, and `MaterialAppShell` applies `PlatformThemeMode`.
* Targets Flutter >= 3.47.0 and Dart ^3.13.0 and uses the standalone
  `material_ui` package for native Material widgets and themes.

## 0.1.0

* Initial Material kit with `MaterialAppShell`, eight control builders (including
  app bar and checkbox), dialog presenter, and action sheet presenter.
* Adds ten `Material*Options` classes for per-call `overrides` with `transform`,
  `build`, and `present` hooks.
* Wraps the app builder content in a `Material` ancestor so semantic-only pages
  work without a native `Scaffold`.
