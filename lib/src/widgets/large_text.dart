import 'package:flutter/material.dart';

import '../motion/app_haptic.dart';
import '../motion/press_scale.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// True when the system font is large enough that side-by-side content should stack.
bool isLargeText(BuildContext context) => MediaQuery.textScalerOf(context).scale(1) >= AppSizes.largeTextScale;

/// Large screen title (displaySmall by default) whose font scale is capped at [AppSizes.displayMaxTextScale],
/// so long words do not break in the middle with the system font at 200%. Only for display/headline styles.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: style ?? Theme.of(context).textTheme.displaySmall,
      textAlign: textAlign,
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: AppSizes.displayMaxTextScale),
    );
  }
}

/// [main] and [side] in a row at normal font; stacked and start-aligned at large font, so [main] gets the
/// full width (avatar + e-mail, name + price, items + total).
class StackOnLargeText extends StatelessWidget {
  const StackOnLargeText({
    super.key,
    required this.main,
    required this.side,
    this.sideFirst = false,
    this.spacing = AppSpacing.s12,
  });

  /// Takes the remaining width in the row.
  final Widget main;
  final Widget side;

  /// Puts [side] before [main] (an avatar on the left, or on top when stacked).
  final bool sideFirst;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (isLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: spacing,
        children: sideFirst ? [side, main] : [main, side],
      );
    }
    final expanded = Expanded(child: main);
    return Row(
      spacing: spacing,
      children: sideFirst ? [side, expanded] : [expanded, side],
    );
  }
}

/// Single choice among a few options: SegmentedButton at normal font, start-aligned chips that wrap at large
/// font (segment labels would break in the middle of the word).
///
/// Picking another option gives a light selection haptic ([AppHaptic.selection]) in both modes. A null
/// [selected] shows no option marked; tapping one marks it through [onChanged].
class ChoicePicker<T> extends StatelessWidget {
  const ChoicePicker({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.keyOf,
  });

  final List<T> options;

  /// The marked option; null marks none.
  final T? selected;
  final String Function(T option) labelOf;
  final ValueChanged<T> onChanged;

  /// Optional key for each option (on the segment label at normal font, on the chip at large font), so
  /// tests and screens can find an option.
  final Key Function(T option)? keyOf;

  void _pick(T option) {
    if (option != selected) AppHaptic.selection.play();
    onChanged(option);
  }

  @override
  Widget build(BuildContext context) {
    // Under reduce motion the Material selection fades are skipped: the new option shows marked at once.
    final still = context.reduceMotion;
    if (isLargeText(context)) {
      const none = AnimationStyle.noAnimation;
      final chipMotion = still
          ? ChipAnimationStyle(
              enableAnimation: none,
              selectAnimation: none,
              avatarDrawerAnimation: none,
              deleteDrawerAnimation: none,
            )
          : null;
      return SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final option in options)
              // _pick already vibrates, so the squash is visual only.
              PressScale(
                haptic: false,
                child: ChoiceChip(
                  key: keyOf?.call(option),
                  label: Text(labelOf(option)),
                  selected: option == selected,
                  onSelected: (_) => _pick(option),
                  chipAnimationStyle: chipMotion,
                ),
              ),
          ],
        ),
      );
    }
    final current = selected;
    return SegmentedButton<T>(
      segments: [
        for (final option in options)
          ButtonSegment<T>(
            value: option,
            label: Text(labelOf(option), key: keyOf?.call(option)),
          ),
      ],
      selected: {if (current != null) current},
      emptySelectionAllowed: current == null,
      showSelectedIcon: false,
      style: still ? const ButtonStyle(animationDuration: Duration.zero) : null,
      onSelectionChanged: (values) {
        if (values.isNotEmpty) _pick(values.single);
      },
    );
  }
}
