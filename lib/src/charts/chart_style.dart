import 'package:flutter/material.dart';

import '../craft/tabular_text.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'app_chart_theme.dart';

/// Colors and text styles every chart takes from the theme of the app it runs in (nothing hard coded: white
/// label): the app's [AppChartTheme] when it sets one, its [ColorScheme] and [TextTheme] otherwise.
@immutable
class ChartStyle {
  const ChartStyle({
    required this.accent,
    required this.muted,
    required this.grid,
    required this.label,
    required this.series,
  });

  factory ChartStyle.of(BuildContext context) {
    final c = context.colors;
    final custom = Theme.of(context).extension<AppChartTheme>();
    final small = context.text.labelSmall ?? const TextStyle();
    final accent = custom?.accent ?? c.primary;
    final series = custom?.series;
    return ChartStyle(
      accent: accent,
      muted: accent.withValues(alpha: custom?.mutedOpacity ?? AppOpacity.chartMuted),
      grid: custom?.grid ?? c.outlineVariant,
      label: small.copyWith(color: c.onSurfaceVariant).tabular,
      series: series != null && series.isNotEmpty
          ? series
          : [c.primary, c.secondary, c.tertiary, c.onSurfaceVariant, c.outlineVariant],
    );
  }

  /// The one highlighted item (or every item when none is).
  final Color accent;

  /// Items that are not highlighted while another one is.
  final Color muted;

  /// Grid lines.
  final Color grid;

  /// Axis labels, with tabular figures.
  final TextStyle label;

  /// Colors of a chart that must tell items apart (donut slices), in order; the first one leads.
  final List<Color> series;

  /// Color of slice [index] (repeats after the last one).
  Color seriesAt(int index) => series[index % series.length];

  /// Fill of item [index] given the [highlighted] one (none: every item in [accent]).
  Color itemColor(int index, int? highlighted) => highlighted == null || highlighted == index ? accent : muted;
}

/// [index] when it points at one of [length] items, `null` otherwise: a highlight the app passes past the end of
/// the list (an old index after the data shrank) is ignored instead of muting every item.
int? validChartIndex(int? index, int length) => index != null && index >= 0 && index < length ? index : null;
