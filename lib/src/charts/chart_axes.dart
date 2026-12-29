import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';
import 'app_chart_entry.dart';
import 'chart_scale.dart';
import 'chart_style.dart';

/// Where the items of a chart sit along the X axis.
enum ChartSlots {
  /// Each item owns an equal slot and sits at its center (bars).
  centered,

  /// The first item on the left edge, the last on the right one (line).
  edges,
}

/// Layout of a bar or line chart: the value scale, the plot area and the axis labels.
///
/// Measured once per build (never per animation frame), then painted under the data by [paint]. Grid lines
/// are 1 px in [ChartStyle.grid], with no vertical lines; the value labels sit on the left (right in RTL)
/// and the item labels under the plot, thinned to one every N, counted back from the last, when they do not fit
/// side by side.
class ChartAxes {
  ChartAxes._({
    required this.size,
    required this.plot,
    required this.scale,
    required this.slots,
    required this.count,
    required this.rtl,
    required this.includeZero,
    required List<AppChartEntry> entries,
    required AppChartFormat format,
    required TextStyle label,
    required TextScaler textScaler,
    required List<(double, TextPainter)> yLabels,
    required List<(int, TextPainter)> xLabels,
    required this.grid,
  })  : _entries = entries,
        _format = format,
        _label = label,
        _textScaler = textScaler,
        _yLabels = yLabels,
        _xLabels = xLabels;

  /// The layout of [previous] when nothing it was measured from changed (a touch only changes the highlight),
  /// or a new one, freeing [previous]. Measuring every label again on each touch costs frames on long lines.
  static ChartAxes reuse(
    ChartAxes? previous, {
    required Size size,
    required List<AppChartEntry> entries,
    required AppChartFormat format,
    required ChartStyle style,
    required TextScaler textScaler,
    required TextDirection textDirection,
    required ChartSlots slots,
    bool includeZero = true,
  }) {
    if (previous != null &&
        previous.size == size &&
        listEquals(previous._entries, entries) &&
        previous._format == format &&
        previous._label == style.label &&
        previous.grid == style.grid &&
        previous._textScaler == textScaler &&
        previous.rtl == (textDirection == TextDirection.rtl) &&
        previous.slots == slots &&
        previous.includeZero == includeZero) {
      return previous;
    }
    previous?.dispose();
    return ChartAxes.layout(
      size: size,
      entries: entries,
      format: format,
      style: style,
      textScaler: textScaler,
      textDirection: textDirection,
      slots: slots,
      includeZero: includeZero,
    );
  }

  factory ChartAxes.layout({
    required Size size,
    required List<AppChartEntry> entries,
    required AppChartFormat format,
    required ChartStyle style,
    required TextScaler textScaler,
    required TextDirection textDirection,
    required ChartSlots slots,
    bool includeZero = true,
  }) {
    TextPainter measure(String text) => TextPainter(
          text: TextSpan(text: text, style: style.label),
          textDirection: textDirection,
          textScaler: textScaler,
          maxLines: 1,
        )..layout();

    final xPainters = [for (final e in entries) measure(e.label)];
    final xHeight = xPainters.fold(0.0, (h, p) => math.max(h, p.height));
    final zero = measure('0');
    final top = zero.height / 2;
    zero.dispose();
    final bottom = size.height - xHeight - AppSpacing.s8;
    final values = entries.map((e) => e.safeValue);
    final scale = ChartScale.nice(
      low: values.isEmpty ? 0 : values.reduce(math.min),
      high: values.isEmpty ? 0 : values.reduce(math.max),
      pixels: math.max(bottom - top, 0),
      minSpacing: AppSizes.chartTickSpacing * textScaler.scale(1).clamp(1.0, 2.0),
      includeZero: includeZero,
    );
    final yPainters = [for (final t in scale.ticks) (t, measure(format(t)))];
    final yWidth = yPainters.fold(0.0, (w, p) => math.max(w, p.$2.width));
    final rtl = textDirection == TextDirection.rtl;
    final gap = AppSpacing.s8;
    final plot = rtl
        ? Rect.fromLTRB(0, top, size.width - yWidth - gap, bottom)
        : Rect.fromLTRB(yWidth + gap, top, size.width, bottom);

    final count = entries.length;
    final step = _step(plot.width, count, slots);
    final widest = xPainters.fold(0.0, (w, p) => math.max(w, p.width)) + gap;
    final every = step <= 0 ? 1 : math.max(1, (widest / step).ceil());
    final shown = _shownLabels(xPainters, (i) => _xOf(plot, step, count, slots, i), size.width, every, gap);
    for (var i = 0; i < count; i++) {
      if (!shown.contains(i)) xPainters[i].dispose();
    }
    return ChartAxes._(
      size: size,
      plot: plot,
      scale: scale,
      slots: slots,
      count: count,
      rtl: rtl,
      includeZero: includeZero,
      entries: entries,
      format: format,
      label: style.label,
      textScaler: textScaler,
      yLabels: yPainters,
      xLabels: [for (final i in shown) (i, xPainters[i])],
      grid: style.grid,
    );
  }

  final Size size;

  /// Area the data is drawn in.
  final Rect plot;
  final ChartScale scale;
  final ChartSlots slots;
  final int count;
  final bool rtl;

  /// Whether the value axis was made to hold zero.
  final bool includeZero;
  final Color grid;
  final List<AppChartEntry> _entries;
  final AppChartFormat _format;
  final TextStyle _label;
  final TextScaler _textScaler;
  final List<(double, TextPainter)> _yLabels;
  final List<(int, TextPainter)> _xLabels;

  static double _step(double width, int count, ChartSlots slots) => switch (slots) {
        ChartSlots.centered => count == 0 ? width : width / count,
        ChartSlots.edges => count <= 1 ? width : width / (count - 1),
      };

  /// Room each item gets along the X axis.
  double get step => _step(plot.width, count, slots);

  /// Indexes of the item labels drawn under the plot.
  List<int> get shownLabels => [for (final l in _xLabels) l.$1];

  /// Left and right edges of each drawn item label, in order.
  @visibleForTesting
  List<(double, double)> get labelSpans => [
        for (final (i, p) in _xLabels)
          (_labelLeft(xOf(i), p.width, size.width), _labelLeft(xOf(i), p.width, size.width) + p.width),
      ];

  static double _xOf(Rect plot, double step, int count, ChartSlots slots, int index) => switch (slots) {
        ChartSlots.centered => plot.left + step * (index + 0.5),
        ChartSlots.edges => count <= 1 ? plot.center.dx : plot.left + step * index,
      };

  /// Left edge of a label of [width] centered on [x], pushed back inside a chart of [chartWidth].
  static double _labelLeft(double x, double width, double chartWidth) =>
      (x - width / 2).clamp(0.0, math.max(chartWidth - width, 0.0)).toDouble();

  /// Item labels to draw: evenly spaced and anchored on the last one (the current period), which always shows.
  /// Starts at one every [every] and widens the stride until each label starts past the end of the previous one
  /// plus [gap], measured where they are really drawn (the ones at the edges are pushed inside). The first label
  /// shows only when it falls on the stride.
  static List<int> _shownLabels(
    List<TextPainter> labels,
    double Function(int index) xOf,
    double chartWidth,
    int every,
    double gap,
  ) {
    final count = labels.length;
    if (count == 0) return const [];
    double left(int i) => _labelLeft(xOf(i), labels[i].width, chartWidth);
    bool apart(int a, int b) => left(b) >= left(a) + labels[a].width + gap;
    // A stride of `count` keeps only the last label, so the search always ends.
    for (var stride = every; stride < count; stride++) {
      final shown = [for (var i = (count - 1) % stride; i < count; i += stride) i];
      var fits = true;
      for (var k = shown.length - 1; k > 0 && fits; k--) {
        fits = apart(shown[k - 1], shown[k]);
      }
      if (fits) return shown;
    }
    return [count - 1];
  }

  /// Center of item [index] along the X axis.
  double xOf(int index) => _xOf(plot, step, count, slots, index);

  /// Vertical position of [value].
  double yOf(double value) => plot.bottom - scale.fraction(value) * plot.height;

  /// The item whose slot holds [x] (nearest point for [ChartSlots.edges]), or `null` outside the plot.
  int? indexAt(double x) {
    if (count == 0 || x < plot.left - step / 2 || x > plot.right + step / 2) return null;
    final raw = switch (slots) {
      ChartSlots.centered => ((x - plot.left) / step).floor(),
      ChartSlots.edges => count <= 1 ? 0 : ((x - plot.left) / step).round(),
    };
    return raw.clamp(0, count - 1);
  }

  /// Paints the grid lines and every label.
  void paint(Canvas canvas) {
    final line = Paint()
      ..color = grid
      ..strokeWidth = AppSizes.borderThin;
    for (final (tick, painter) in _yLabels) {
      final y = yOf(tick);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), line);
      final x = rtl ? size.width - painter.width : plot.left - AppSpacing.s8 - painter.width;
      painter.paint(canvas, Offset(x, y - painter.height / 2));
    }
    for (final (index, painter) in _xLabels) {
      painter.paint(canvas, Offset(_labelLeft(xOf(index), painter.width, size.width), plot.bottom + AppSpacing.s8));
    }
  }

  /// Frees the text layouts.
  void dispose() {
    for (final (_, p) in _yLabels) {
      p.dispose();
    }
    for (final (_, p) in _xLabels) {
      p.dispose();
    }
  }
}
