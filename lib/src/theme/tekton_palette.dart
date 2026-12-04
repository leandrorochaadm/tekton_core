import 'package:flutter/painting.dart';

/// The colors of one mode (light or dark) of a palette.
final class TektonColors {
  const TektonColors({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.text,
    required this.textMuted,
    required this.border,
    required this.error,
    required this.success,
    this.warning,
  });

  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color onAccent;
  final Color background;
  final Color surface;
  final Color text;
  final Color textMuted;
  final Color border;
  final Color error;
  final Color success;

  /// Amber-like "attention" color (due soon, low balance). Optional so older palettes keep
  /// compiling; when null the theme uses a neutral amber that passes 4.5:1 on its surface.
  final Color? warning;
}

/// A full palette: one set of colors for each mode.
final class TektonPalette {
  const TektonPalette({required this.light, required this.dark});

  final TektonColors light;
  final TektonColors dark;

  /// "Financeiro sóbrio": pine green with gold accent. The only place with hex colors.
  static const TektonPalette financialSober = TektonPalette(
    light: TektonColors(
      primary: Color(0xFF1B5E3B),
      onPrimary: Color(0xFFFFFFFF),
      accent: Color(0xFFB8923A),
      onAccent: Color(0xFF0F1F17),
      background: Color(0xFFF3F6F4),
      surface: Color(0xFFFFFFFF),
      text: Color(0xFF0F1F17),
      textMuted: Color(0xFF5A7265),
      border: Color(0xFF779485),
      error: Color(0xFFD02A1E),
      success: Color(0xFF247B48),
      warning: Color(0xFF9A6700),
    ),
    dark: TektonColors(
      primary: Color(0xFF2EA065),
      onPrimary: Color(0xFF0C1712),
      accent: Color(0xFFB8923A),
      onAccent: Color(0xFF0C1712),
      background: Color(0xFF0C1712),
      surface: Color(0xFF16251D),
      text: Color(0xFFF2F8F5),
      textMuted: Color(0xFF769384),
      border: Color(0xFF5D7769),
      error: Color(0xFFF1594E),
      success: Color(0xFF2EA05E),
      warning: Color(0xFFE0A93B),
    ),
  );
}
