import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../cupertino_options.dart';

/// Cupertino implementation of [PlatformAppBarBuilder].
final class CupertinoAppBarBuilder implements PlatformAppBarBuilder {
  const CupertinoAppBarBuilder();

  @override
  Widget buildAppBar(BuildContext context, PlatformAppBarSpec spec) {
    final CupertinoAppBarOptions? options =
        findPlatformOptions<CupertinoAppBarOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    Widget result = CupertinoNavigationBar(
      leading: spec.leading,
      middle: spec.title == null ? null : Text(spec.title!),
      trailing: spec.actions.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: spec.actions),
      automaticallyImplyLeading: spec.automaticallyImplyLeading,
      backgroundColor: spec.backgroundColor,
    );
    if (spec.foregroundColor != null) {
      result = IconTheme.merge(
        data: IconThemeData(color: spec.foregroundColor),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: spec.foregroundColor),
          child: result,
        ),
      );
    }
    return options?.build?.call(context, spec, result) ?? result;
  }
}
