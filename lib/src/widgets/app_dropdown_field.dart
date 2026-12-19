import 'package:flutter/material.dart';

import '../motion/app_haptic.dart';
import '../motion/press_scale.dart';
import '../theme/theme_context.dart';
import 'focus_glow.dart';

/// Dropdown with the look of [AppTextField] (filled, label always floating), a spring on touch
/// and a selection haptic when an option is chosen.
///
/// A `DropdownButtonFormField<T>` sits inside, so `find.byType(DropdownButtonFormField<T>)` finds
/// it. A null [onChanged] disables the field.
class AppDropdownField<T> extends StatefulWidget {
  const AppDropdownField({
    super.key,
    required this.items,
    required this.onChanged,
    this.initialValue,
    this.decoration,
    this.validator,
    this.isExpanded = false,
  });

  final List<DropdownMenuItem<T>>? items;
  final ValueChanged<T?>? onChanged;
  final T? initialValue;
  final InputDecoration? decoration;
  final FormFieldValidator<T>? validator;
  final bool isExpanded;

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final decoration = widget.decoration;
    final callback = widget.onChanged;
    final disabled = callback == null;
    return PressScale(
      haptic: false,
      enabled: !disabled,
      child: FocusGlow(
        focusNode: _focusNode,
        enabled: !disabled,
        child: DropdownButtonFormField<T>(
          focusNode: _focusNode,
          items: items,
          initialValue: widget.initialValue,
          validator: widget.validator,
          isExpanded: widget.isExpanded,
          // The Material default is `titleMedium`, which is heavier than the
          // `bodyLarge` an [AppTextField] uses: same look means same text style.
          style: Theme.of(context).textTheme.bodyLarge,
          onChanged: disabled
              ? null
              : (value) {
                  AppHaptic.selection.play();
                  callback(value);
                },
          decoration: (decoration ?? const InputDecoration()).copyWith(
            floatingLabelBehavior: FloatingLabelBehavior.always,
            filled: true,
            fillColor: disabled ? context.colors.surfaceContainerHighest : null,
          ),
        ),
      ),
    );
  }
}
