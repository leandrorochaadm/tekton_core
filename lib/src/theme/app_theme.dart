// Flutter 3.44 moved CupertinoPageTransitionsBuilder out of material.dart; before 3.44 material.dart
// still exports it and this import is unused. Keep it so the package builds on both.
// ignore: unused_import, undefined_shown_name
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import '../typography/app_font_family.dart';
import '../typography/app_font_pairing.dart';
import '../typography/app_typography.dart';
import 'app_motion.dart';
import 'app_status_colors.dart';
import 'tekton_palette.dart';
import 'tokens.dart';

/// Builds the app [ThemeData] from a [TektonPalette]. `light` and `dark` are "Financeiro sóbrio".
///
/// Pass [AppFontPairing] as `fontPairing` to pick the app's fonts in one place; without it the theme keeps
/// Manrope on the Material 3 default scale with tabular figures everywhere.
abstract final class AppTheme {
  static ThemeData lightOf(
    TektonPalette palette, {
    AppFontPairing? fontPairing,
  }) =>
      _build(palette.light, Brightness.light, fontPairing);

  static ThemeData darkOf(
    TektonPalette palette, {
    AppFontPairing? fontPairing,
  }) =>
      _build(palette.dark, Brightness.dark, fontPairing);

  static final ThemeData light = lightOf(TektonPalette.financialSober);
  static final ThemeData dark = darkOf(TektonPalette.financialSober);

  static ThemeData _build(TektonColors c, Brightness b, AppFontPairing? fonts) {
    final scheme =
        ColorScheme.fromSeed(seedColor: c.primary, brightness: b).copyWith(
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.accent,
      onSecondary: c.onAccent,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      outline: c.border,
      error: c.error,
    );
    const shape = RoundedRectangleBorder(borderRadius: AppRadius.all);
    final outline = OutlineInputBorder(
      borderRadius: AppRadius.all,
      borderSide: BorderSide(color: c.border),
    );
    final base = ThemeData(
      colorScheme: scheme,
      brightness: b,
      fontFamily: fonts?.body.family ?? 'Manrope',
      package: AppFontFamily.package,
      scaffoldBackgroundColor: c.background,
      extensions: [
        const AppMotion(),
        AppStatusColors(
          success: c.success,
          warning: c.warning ??
              (b == Brightness.light
                  ? AppStatusColors.fallbackWarningLight
                  : AppStatusColors.fallbackWarningDark),
        ),
        if (fonts != null) AppFontTheme(pairing: fonts),
      ],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(padding: AppInsets.button, shape: shape),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(padding: AppInsets.button, shape: shape),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(padding: AppInsets.button, shape: shape),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(padding: AppInsets.button, shape: shape),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: outline,
        enabledBorder: outline,
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.all,
          borderSide: BorderSide(color: c.primary, width: AppSizes.borderFocus),
        ),
      ),
      cardTheme: CardThemeData(elevation: 1, color: c.surface, shape: shape),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(backgroundColor: c.surface, shape: shape),
      bottomSheetTheme:
          BottomSheetThemeData(backgroundColor: c.surface, shape: shape),
      snackBarTheme: const SnackBarThemeData(shape: shape),
      chipTheme: const ChipThemeData(shape: StadiumBorder()),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
    );
    if (fonts != null) {
      final text = AppTypography.textTheme(pairing: fonts, colors: scheme);
      return base.copyWith(
        textTheme: text,
        primaryTextTheme: text.apply(
          bodyColor: scheme.onPrimary,
          displayColor: scheme.onPrimary,
        ),
      );
    }
    return base.copyWith(
      textTheme: _tabular(base.textTheme),
      primaryTextTheme: _tabular(base.primaryTextTheme),
    );
  }

  static TextTheme _tabular(TextTheme t) {
    TextStyle? f(TextStyle? s) =>
        s?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return t.copyWith(
      displayLarge: f(t.displayLarge),
      displayMedium: f(t.displayMedium),
      displaySmall: f(t.displaySmall),
      headlineLarge: f(t.headlineLarge),
      headlineMedium: f(t.headlineMedium),
      headlineSmall: f(t.headlineSmall),
      titleLarge: f(t.titleLarge),
      titleMedium: f(t.titleMedium),
      titleSmall: f(t.titleSmall),
      bodyLarge: f(t.bodyLarge),
      bodyMedium: f(t.bodyMedium),
      bodySmall: f(t.bodySmall),
      labelLarge: f(t.labelLarge),
      labelMedium: f(t.labelMedium),
      labelSmall: f(t.labelSmall),
    );
  }
}
