import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart';

/// The fictional brands the demo switches between, to show the same charts in a white label app.
///
/// The only place of the demo with hex colors: brand colors are data, never written inside a screen.
enum DemoBrand {
  /// The kit palette: pine green with gold accent.
  pine('Pinho', TektonPalette.financialSober),

  /// A health brand: burnt orange with deep green accent.
  ember('Brasa', _ember),

  /// A retail brand: indigo with pink accent.
  indigo('Anil', _indigo);

  const DemoBrand(this.label, this.palette);

  /// Name shown in the brand picker.
  final String label;
  final TektonPalette palette;

  // Built once per brand: a new ThemeData on each rebuild would make MaterialApp animate a theme transition.
  static final Map<DemoBrand, ThemeData> _lightThemes = {};
  static final Map<DemoBrand, ThemeData> _darkThemes = {};

  ThemeData get light => _lightThemes[this] ??= AppTheme.lightOf(palette);
  ThemeData get dark => _darkThemes[this] ??= AppTheme.darkOf(palette);
}

const TektonPalette _ember = TektonPalette(
  light: TektonColors(
    primary: Color(0xFFB34700),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF14532D),
    onAccent: Color(0xFFFFFFFF),
    background: Color(0xFFFFF7F2),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF2B1300),
    textMuted: Color(0xFF7A5C4A),
    border: Color(0xFFA68371),
    error: Color(0xFFB3261E),
    success: Color(0xFF1E6B3A),
  ),
  dark: TektonColors(
    primary: Color(0xFFFF9E5E),
    onPrimary: Color(0xFF2B1300),
    accent: Color(0xFF2F8F5B),
    onAccent: Color(0xFF06140C),
    background: Color(0xFF1A0E07),
    surface: Color(0xFF2A1A10),
    text: Color(0xFFFFF1E8),
    textMuted: Color(0xFFC4A390),
    border: Color(0xFF8C6A56),
    error: Color(0xFFFF8A80),
    success: Color(0xFF5CC98A),
  ),
);

const TektonPalette _indigo = TektonPalette(
  light: TektonColors(
    primary: Color(0xFF3F3DB8),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFC2185B),
    onAccent: Color(0xFFFFFFFF),
    background: Color(0xFFF5F5FC),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF17163A),
    textMuted: Color(0xFF5E5D80),
    border: Color(0xFF8584A8),
    error: Color(0xFFB3261E),
    success: Color(0xFF1E6B3A),
  ),
  dark: TektonColors(
    primary: Color(0xFFA9A8FF),
    onPrimary: Color(0xFF17163A),
    accent: Color(0xFFFF7DAF),
    onAccent: Color(0xFF3A0A1E),
    background: Color(0xFF0E0E22),
    surface: Color(0xFF1A1A36),
    text: Color(0xFFF0F0FF),
    textMuted: Color(0xFF9E9DC4),
    border: Color(0xFF6E6D96),
    error: Color(0xFFFF8A80),
    success: Color(0xFF5CC98A),
  ),
);
