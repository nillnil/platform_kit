import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../kit/platform_capabilities.dart';
import '../kit/platform_kit.dart';
import '../kit/platform_kit_scope.dart';

/// A single-line semantic text field.
///
/// When [controller] or [focusNode] is omitted, this widget creates and owns
/// the corresponding object and disposes it with its state. Caller-provided
/// instances remain the caller's responsibility.
class PlatformTextField extends StatefulWidget {
  const PlatformTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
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

  @override
  State<PlatformTextField> createState() => _PlatformTextFieldState();
}

class _PlatformTextFieldState extends State<PlatformTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _ownsController = false;
  bool _ownsFocusNode = false;

  @override
  void initState() {
    super.initState();
    _attachController();
    _attachFocusNode();
  }

  void _attachController() {
    final TextEditingController? provided = widget.controller;
    if (provided == null) {
      _controller = TextEditingController();
      _ownsController = true;
    } else {
      _controller = provided;
      _ownsController = false;
    }
  }

  void _attachFocusNode() {
    final FocusNode? provided = widget.focusNode;
    if (provided == null) {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    } else {
      _focusNode = provided;
      _ownsFocusNode = false;
    }
  }

  @override
  void didUpdateWidget(PlatformTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (_ownsController) {
        _controller.dispose();
      }
      _attachController();
    }
    if (oldWidget.focusNode != widget.focusNode) {
      if (_ownsFocusNode) {
        _focusNode.dispose();
      }
      _attachFocusNode();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlatformKit kit = PlatformKitScope.of(context);
    final PlatformTextFieldBuilder? builder = kit
        .capability<PlatformTextFieldBuilder>();
    if (builder == null) {
      throw PlatformCapabilityMissing(kit.id, PlatformTextFieldBuilder);
    }
    return builder.buildTextField(
      context,
      PlatformTextFieldSpec(
        controller: _controller,
        focusNode: _focusNode,
        label: widget.label,
        hintText: widget.hintText,
        errorText: widget.errorText,
        obscureText: widget.obscureText,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        overrides: widget.overrides,
      ),
    );
  }
}
