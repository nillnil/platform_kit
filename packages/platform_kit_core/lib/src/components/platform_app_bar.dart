// ignore_for_file: deprecated_member_use

import 'package:flutter/cupertino.dart' show ObstructingPreferredSizeWidget;
import 'package:flutter/widgets.dart';

import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// A semantic app bar whose native presentation is supplied by the active kit.
///
/// It can be passed directly to Material's `Scaffold.appBar` or Cupertino's
/// `CupertinoPageScaffold.navigationBar`. The default [preferredHeight] matches
/// Material's toolbar; pass `44` when using it as a Cupertino navigation bar.
class PlatformAppBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  const PlatformAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const <Widget>[],
    this.centerTitle = true,
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
    this.foregroundColor,
    this.preferredHeight = 56.0,
    this.overrides = const <Object>[],
  }) : assert(preferredHeight >= 0, 'preferredHeight must not be negative');

  final String? title;
  final Widget? leading;
  final List<Widget> actions;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double preferredHeight;
  final List<Object> overrides;

  @override
  Size get preferredSize => Size.fromHeight(preferredHeight);

  @override
  bool shouldFullyObstruct(BuildContext context) => true;

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = PlatformKitScope.of(context);
    final PlatformAppBarBuilder? builder = kit
        .capability<PlatformAppBarBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformAppBarBuilder);
    }
    return builder.buildAppBar(
      context,
      PlatformAppBarSpec(
        title: title,
        leading: leading,
        actions: actions,
        centerTitle: centerTitle,
        automaticallyImplyLeading: automaticallyImplyLeading,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        overrides: overrides,
      ),
    );
  }
}
