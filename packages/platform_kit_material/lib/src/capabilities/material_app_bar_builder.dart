import 'package:material_ui/material_ui.dart';
import 'package:platform_kit_core/kit.dart';

import '../material_options.dart';

/// Material implementation of [PlatformAppBarBuilder].
final class MaterialAppBarBuilder implements PlatformAppBarBuilder {
  const MaterialAppBarBuilder();

  @override
  Widget buildAppBar(BuildContext context, PlatformAppBarSpec spec) {
    final MaterialAppBarOptions? options =
        findPlatformOptions<MaterialAppBarOptions>(spec.overrides);
    spec = options?.transform?.call(spec) ?? spec;
    final Widget result = AppBar(
      title: spec.title == null ? null : Text(spec.title!),
      leading: spec.leading,
      actions: spec.actions,
      centerTitle: spec.centerTitle,
      automaticallyImplyLeading: spec.automaticallyImplyLeading,
      backgroundColor: spec.backgroundColor,
      foregroundColor: spec.foregroundColor,
    );
    return options?.build?.call(context, spec, result) ?? result;
  }
}
