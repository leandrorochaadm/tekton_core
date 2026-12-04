import 'package:flutter/material.dart';

import '../craft/tabular_text.dart';
import 'app_font_family.dart';
import 'app_font_pairing.dart';

/// Builds a Material 3 [TextTheme] from an [AppFontPairing].
///
/// Hierarchy comes from size and color, so weights stay at 400, 500 and 600. Tracking is zero on
/// everything except display sizes, which get a slight negative value; small text never gets positive
/// tracking. Serif body text gets a taller line height than sans. Figures are proportional by default:
/// use `.tabular` or [figures] for numbers that change on screen.
abstract final class AppTypography {
  /// The heaviest weight the scale uses.
  static const FontWeight maxWeight = FontWeight.w600;

  /// Line height multiplier for sans body text.
  static const double sansBodyHeight = 1.5;

  /// Line height multiplier for serif body text (taller, for comfortable reading).
  static const double serifBodyHeight = 1.6;

  static const double _displayTracking = -0.02;

  /// The text theme for [pairing], colored with [colors].
  static TextTheme textTheme({
    required AppFontPairing pairing,
    required ColorScheme colors,
  }) {
    final heading = pairing.heading;
    final body = pairing.body;
    final displayWeight = heading.isSerif ? FontWeight.w400 : FontWeight.w500;
    final bodyHeight = body.isSerif ? serifBodyHeight : sansBodyHeight;
    final text = colors.onSurface;
    final muted = colors.onSurfaceVariant;

    TextStyle display(double size, double height) => _style(
          heading,
          size,
          height,
          displayWeight,
          text,
          letterSpacing: size * _displayTracking,
        );

    return TextTheme(
      displayLarge: display(56, 1.08),
      displayMedium: display(44, 1.1),
      displaySmall: display(36, 1.15),
      headlineLarge: _style(heading, 32, 1.2, FontWeight.w500, text),
      headlineMedium: _style(heading, 28, 1.22, FontWeight.w500, text),
      headlineSmall: _style(heading, 24, 1.25, FontWeight.w500, text),
      titleLarge: _style(heading, 22, 1.3, FontWeight.w500, text),
      titleMedium: _style(body, 16, 1.4, FontWeight.w600, text),
      titleSmall: _style(body, 14, 1.4, FontWeight.w600, text),
      bodyLarge: _style(body, 16, bodyHeight, FontWeight.w400, text),
      bodyMedium: _style(body, 14, bodyHeight, FontWeight.w400, text),
      bodySmall: _style(body, 12, bodyHeight - 0.05, FontWeight.w400, muted),
      labelLarge: _style(body, 14, 1.35, FontWeight.w500, text),
      labelMedium: _style(body, 12, 1.35, FontWeight.w500, text),
      labelSmall: _style(body, 11, 1.35, FontWeight.w500, text),
    );
  }

  /// [style] in the pairing's figures face with tabular figures, for amounts, timers and counters.
  static TextStyle figures(TextStyle style, AppFontPairing pairing) => style
      .copyWith(
        fontFamily: pairing.figures.family,
        package: AppFontFamily.package,
      )
      .tabular;

  static TextStyle _style(
    AppFontFamily family,
    double size,
    double height,
    FontWeight weight,
    Color color, {
    double letterSpacing = 0,
  }) =>
      TextStyle(
        fontFamily: family.family,
        package: AppFontFamily.package,
        fontSize: size,
        height: height,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color,
        leadingDistribution: TextLeadingDistribution.even,
      );
}

/// Carries the [AppFontPairing] chosen in `AppTheme`, so widgets can reach the figures face.
@immutable
class AppFontTheme extends ThemeExtension<AppFontTheme> {
  const AppFontTheme({required this.pairing});

  final AppFontPairing pairing;

  @override
  AppFontTheme copyWith({AppFontPairing? pairing}) =>
      AppFontTheme(pairing: pairing ?? this.pairing);

  @override
  AppFontTheme lerp(covariant ThemeExtension<AppFontTheme>? other, double t) {
    if (other is! AppFontTheme) return this;
    return t < 0.5 ? this : other;
  }
}

/// Short access to the font pairing from any widget.
extension AppFontContext on BuildContext {
  /// The theme's pairing; [AppFontPairing.technical] (Manrope) when the theme has no [AppFontTheme].
  AppFontPairing get fontPairing =>
      Theme.of(this).extension<AppFontTheme>()?.pairing ??
      AppFontPairing.technical;

  /// [style] in the figures face of the theme's pairing, with tabular figures.
  TextStyle figures(TextStyle style) =>
      AppTypography.figures(style, fontPairing);
}
