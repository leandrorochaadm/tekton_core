import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Divider and separator color taken from the text color at low opacity.
///
/// A gray hex border looks right on one background only. The text color at 6–10%
/// follows the mode and any tinted surface, so separators stay quiet and in key.
/// Use it for dividers, table rules and layout borders; for depth on cards, prefer
/// `AppShadows`.
abstract final class Hairline {
  /// Lightest opacity that still reads as a line.
  static const minOpacity = 0.06;

  /// Default opacity.
  static const defaultOpacity = 0.08;

  /// Strongest opacity: past this the line competes with content.
  static const maxOpacity = 0.10;

  /// [textColor] at [opacity], clamped to the 6–10% range.
  static Color from(Color textColor, {double opacity = defaultOpacity}) =>
      textColor.withValues(alpha: opacity.clamp(minOpacity, maxOpacity));

  /// The hairline color from the theme text color (`colorScheme.onSurface`).
  static Color of(BuildContext context, {double opacity = defaultOpacity}) =>
      from(Theme.of(context).colorScheme.onSurface, opacity: opacity);

  /// A thin border side in the hairline color.
  static BorderSide side(
    BuildContext context, {
    double opacity = defaultOpacity,
  }) =>
      BorderSide(
        color: of(context, opacity: opacity),
        width: AppSizes.borderThin,
      );
}

/// A horizontal 1 px divider in the [Hairline] color.
class HairlineDivider extends StatelessWidget {
  const HairlineDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.opacity = Hairline.defaultOpacity,
  });

  final double indent;
  final double endIndent;
  final double opacity;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
        child: SizedBox(
          height: AppSizes.borderThin,
          width: double.infinity,
          child: ColoredBox(color: Hairline.of(context, opacity: opacity)),
        ),
      );
}
