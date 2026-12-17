import 'package:flutter/material.dart';

import '../icons/app_icons.dart';
import '../motion/app_haptic.dart';
import '../motion/icon_swap.dart';
import '../motion/press_scale.dart';
import '../motion/shake_on_error.dart';
import 'autofill_form_reset.dart';
import 'focus_glow.dart';

/// Password field with a show/hide eye button and autofill support.
///
/// Starts hidden. The eye toggles the visibility (the icon morphs with [IconSwap]
/// and a light haptic tick confirms it) and calls [resetAutofillForm] first, so
/// the browser does not lock the field on the web. Put it inside an
/// `AutofillGroup` together with the e-mail field so the password manager fills
/// and saves both; when the submit fails, the screen calls [resetAutofillForm]
/// too.
///
/// [focusNode] and [controller] are optional: when either is `null`, the widget
/// creates its own and disposes it — never the one that came from outside.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText = 'Senha',
    this.errorText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.done,
    this.autofillHints = const [AutofillHints.password],
    this.enabled = true,
    this.autofocus = false,
    this.style,
    this.decoration,
    this.toggleKey,
  });

  /// The field's controller. When `null`, the widget creates and disposes its own.
  final TextEditingController? controller;

  /// The field's focus node. When `null`, the widget creates and disposes its own.
  final FocusNode? focusNode;

  /// The floating label.
  final String labelText;

  /// Error message shown below the field. When `null`, no error is shown.
  final String? errorText;

  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  /// Fired when the keyboard action is confirmed ("done"/Enter).
  final void Function(String)? onSubmitted;

  final TextInputAction textInputAction;

  /// What the password manager fills in. Use [AutofillHints.newPassword] on
  /// sign-up and change-password screens.
  final Iterable<String>? autofillHints;

  /// Whether the field accepts interaction. `false` while a submit is in flight.
  final bool enabled;

  final bool autofocus;
  final TextStyle? style;

  /// Extra decoration. The label, the error and the eye button are applied on
  /// top; everything else (helper, prefix, border, padding) comes from here.
  final InputDecoration? decoration;

  /// Key of the eye button, for tests that tap it.
  final Key? toggleKey;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscured = true;
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller => widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode => widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  void _toggleVisibility() {
    resetAutofillForm();
    AppHaptic.selection.play();
    setState(() => _obscured = !_obscured);
  }

  @override
  void didUpdateWidget(AppPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null && _ownController != null) {
      _ownController!.dispose();
      _ownController = null;
    }
    if (widget.focusNode != null && _ownFocusNode != null) {
      _ownFocusNode!.dispose();
      _ownFocusNode = null;
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final input = TextFormField(
      controller: _controller,
      focusNode: _focusNode,
      style: widget.style,
      obscureText: _obscured,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textCapitalization: TextCapitalization.none,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      decoration: (widget.decoration ?? const InputDecoration()).copyWith(
        labelText: widget.labelText,
        errorText: widget.errorText,
        // The haptic tick already plays in _toggleVisibility, so the squash is visual only.
        suffixIcon: PressScale(
          haptic: false,
          enabled: widget.enabled,
          child: IconButton(
            key: widget.toggleKey,
            tooltip: _obscured ? 'Mostrar senha' : 'Esconder senha',
            icon: IconSwap(
              child: Icon(
                _obscured ? AppIcons.eye.regular : AppIcons.eyeOff.regular,
                key: ValueKey(_obscured),
              ),
            ),
            onPressed: widget.enabled ? _toggleVisibility : null,
          ),
        ),
      ),
    );
    final field = FocusGlow(
      focusNode: _focusNode,
      enabled: widget.enabled && widget.errorText == null,
      child: input,
    );
    // Same as AppTextField: shakes when [errorText] appears, unless the form around already does.
    if (ShakeOnError.isInside(context)) return field;
    return ShakeOnError(
      trigger: widget.errorText,
      haptic: AppHaptic.error,
      child: field,
    );
  }
}
