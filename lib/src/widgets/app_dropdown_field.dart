import 'package:flutter/material.dart';

import '../motion/app_haptic.dart';
import '../motion/press_scale.dart';
import '../theme/theme_context.dart';

/// Dropdown with the look of [AppTextField] (filled, label always floating), a spring on touch
/// and a selection haptic when an option is chosen.
///
/// A `DropdownButtonFormField<T>` sits inside, so `find.byType(DropdownButtonFormField<T>)` finds
/// it. A null [onChanged] disables the field.
class AppDropdownField<T> extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final callback = onChanged;
    final disabled = callback == null;
    return PressScale(
      haptic: false,
      enabled: !disabled,
      child: DropdownButtonFormField<T>(
        items: items,
        initialValue: initialValue,
        validator: validator,
        isExpanded: isExpanded,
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
    );
  }
}
