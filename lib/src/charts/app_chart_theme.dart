import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Optional chart colors set by the app in its own theme (`ThemeData.extensions`).
///
/// Every field left `null` falls back to the [ColorScheme] color named on it, so a chart already
/// follows the theme of the project it is used in, with no setup. A white label app sets this only to tune
/// the charts per brand, in light and dark:
///
/// ```dart
/// ThemeData(extensions: [AppChartTheme(series: [brand, accent, scheme.tertiary])])
/// ```
@immutable
class AppChartTheme extends ThemeExtension<AppChartTheme> {
  const AppChartTheme({this.accent, this.mutedOpacity, this.grid, this.series});

  /// The highlighted item (every item when none is). Default: [ColorScheme.primary].
  final Color? accent;

  /// Opacity of [accent] on the items that are not highlighted. Default: `AppOpacity.chartMuted`.
  final double? mutedOpacity;

  /// Grid lines. Default: [ColorScheme.outlineVariant].
  final Color? grid;

  /// Colors of the donut slices, in order (the first one leads). Default: primary, secondary, tertiary,
  /// onSurfaceVariant and outlineVariant of the [ColorScheme].
  final List<Color>? series;

  @override
  AppChartTheme copyWith({Color? accent, double? mutedOpacity, Color? grid, List<Color>? series}) => AppChartTheme(
        accent: accent ?? this.accent,
        mutedOpacity: mutedOpacity ?? this.mutedOpacity,
        grid: grid ?? this.grid,
        series: series ?? this.series,
      );

  @override
  AppChartTheme lerp(ThemeExtension<AppChartTheme>? other, double t) {
    if (other is! AppChartTheme) return this;
    final a = series, b = other.series;
    return AppChartTheme(
      accent: Color.lerp(accent, other.accent, t),
      mutedOpacity: lerpDouble(mutedOpacity, other.mutedOpacity, t),
      grid: Color.lerp(grid, other.grid, t),
      series: a != null && b != null && a.length == b.length
          ? [for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!]
          : (t < 0.5 ? a : b),
    );
  }
}
