import '../icons/app_icons.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import '../motion/app_haptic.dart';

import '../motion/icon_swap.dart';
import '../motion/press_scale.dart';
import '../theme/theme_context.dart';
import '../widgets/app_text_field.dart';
import 'list_tiles.dart';

/// Chip animations on the motion tokens (fast in, faster out), zero under reduce motion.
ChipAnimationStyle _chipAnimation(BuildContext context) {
  final style = AnimationStyle(
    duration: context.duration((m) => m.fast),
    reverseDuration: context.duration((m) => m.exit),
  );
  return ChipAnimationStyle(
    enableAnimation: style,
    selectAnimation: style,
    avatarDrawerAnimation: style,
    deleteDrawerAnimation: style,
  );
}

/// A compact action ("Filtrar", "Adicionar etiqueta") with an optional leading icon. Squashes like
/// jelly while pressed and vibrates lightly on each tap.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => PressScale(
        enabled: onPressed != null,
        style: context.motion.buttonPress,
        child: ActionChip(
          label: Text(label),
          avatar: icon == null ? null : Icon(icon),
          onPressed: onPressed,
          chipAnimationStyle: _chipAnimation(context),
        ),
      );
}

/// A filter that is on or off. Turning it on slides a check in before the label; it squashes
/// while pressed and a light haptic tick confirms each change. Screen readers hear the selected state.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    return PressScale(
      enabled: onSelected != null,
      // The selection tick below is this chip's only haptic.
      haptic: false,
      style: context.motion.buttonPress,
      child: FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: true,
        chipAnimationStyle: _chipAnimation(context),
        onSelected: onSelected == null
            ? null
            : (value) {
                AppHaptic.selection.play();
                onSelected(value);
              },
      ),
    );
  }
}

/// A row with a switch at the end; tapping anywhere on the row toggles it.
///
/// The switch is the platform one (iOS style on iOS). Each change gives a light haptic tick.
/// Screen readers hear the row as one control with its on/off state.
class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    void change(bool next) {
      AppHaptic.selection.play();
      onChanged?.call(next);
    }

    return MergeSemantics(
      child: AppListTile(
        title: title,
        subtitle: subtitle,
        leading: leading,
        // The selection tick in change() is this row's only haptic.
        haptic: false,
        onTap: onChanged == null ? null : () => change(!value),
        trailing: Switch.adaptive(
          value: value,
          onChanged: onChanged == null ? null : change,
        ),
      ),
    );
  }
}

/// The platform check box: it shrinks while pressed, springs back and gives a light haptic tick on
/// each change.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// What the box confirms ("Aceito os termos"), when no text label sits beside it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return PressScale(
      enabled: onChanged != null,
      // The selection tick below is this box's only haptic.
      haptic: false,
      child: Checkbox.adaptive(
        value: value,
        semanticLabel: semanticLabel,
        onChanged: onChanged == null
            ? null
            : (next) {
                AppHaptic.selection.play();
                onChanged(next ?? false);
              },
      ),
    );
  }
}

/// Search field built on [AppTextField]: search icon, a clear button that swaps in while there
/// is text ([IconSwap]) and an optional [debounce] for searches that hit the network.
///
/// Clearing calls [onChanged] with '' at once (no debounce) and keeps the focus in the field.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText = 'Buscar',
    this.onChanged,
    this.onSubmitted,
    this.debounce,
    this.autofocus = false,
  });

  /// When null, the field creates and disposes its own.
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Waits this long after the last keystroke before calling [onChanged].
  final Duration? debounce;
  final bool autofocus;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  Timer? _debounce;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void dispose() {
    _debounce?.cancel();
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _changed(String? value) {
    final text = value ?? '';
    final delay = widget.debounce;
    _debounce?.cancel();
    if (delay == null) {
      widget.onChanged?.call(text);
      return;
    }
    _debounce = Timer(delay, () => widget.onChanged?.call(text));
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.isNotEmpty;
        return AppTextField(
          controller: controller,
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          showClearButton: false,
          textInputAction: TextInputAction.search,
          textCapitalization: TextCapitalization.none,
          onChanged: _changed,
          onSubmitted: widget.onSubmitted,
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: Icon(
              AppIcons.search.regular,
              color: context.colors.onSurfaceVariant,
            ),
            suffixIcon: IconSwap(
              child: hasText
                  ? IconButton(
                      key: const ValueKey(true),
                      tooltip: 'Limpar busca',
                      icon: Icon(AppIcons.close.regular),
                      onPressed: _clear,
                    )
                  : const SizedBox.shrink(key: ValueKey(false)),
            ),
          ),
        );
      },
    );
  }
}
