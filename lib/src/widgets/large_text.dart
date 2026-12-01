import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// True when the system font is large enough that side-by-side content should stack.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) >= AppSizes.largeTextScale;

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
      textScaler: MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: AppSizes.displayMaxTextScale),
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
class ChoicePicker<T> extends StatelessWidget {
  const ChoicePicker({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> options;
  final T selected;
  final String Function(T option) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    if (isLargeText(context)) {
      return SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(labelOf(option)),
                selected: option == selected,
                onSelected: (_) => onChanged(option),
              ),
          ],
        ),
      );
    }
    return SegmentedButton<T>(
      segments: [
        for (final option in options)
          ButtonSegment<T>(value: option, label: Text(labelOf(option))),
      ],
      selected: {selected},
      showSelectedIcon: false,
      onSelectionChanged: (values) => onChanged(values.single),
    );
  }
}
