import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../formatters/text_format.dart';
import '../icons/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'app_chart_entry.dart';
import 'chart_axes.dart';
import 'chart_empty.dart';
import 'chart_style.dart';
import 'chart_tooltip.dart';
import 'chart_touch.dart';

/// Share of its slot a bar takes (the rest is the gap), up to [AppSizes.chartBarMaxWidth].
const double _barShare = 0.6;

/// How much wider the touched bar gets at the peak of its jump.
const double _liftWidth = 0.18;

/// Vertical bars to compare 2 to 7 categories or periods ("gasto por mês").
///
/// Follows the theme of the app it runs in (tuned by [AppChartTheme]): bars in the primary color
/// and, while one is highlighted ([highlightIndex] or touched), the others muted; grid in outlineVariant,
/// labels in labelSmall with tabular figures.
///
/// Playful by default:
/// - on first show the bars grow from zero one after the other ([AppMotion.staggerInterval]) with the
///   overshooting [AppMotion.pressRelease] curve: they pass their value a little and settle, like a spring;
/// - a new list glides from the drawn values to the new ones ([AppMotion.move]);
/// - a tap jumps the bar (wider and taller, with the spring) and pops a tooltip with its label and
///   [valueFormat]ted value; dragging the finger walks the highlight across the bars, with
///   [AppHaptic.selection] on each new one;
/// - an empty list (or all zeros) shows [AppChartTexts.empty] with a breathing icon.
///
/// Under reduce motion everything is drawn in its final state at once; the vibration stays. Screen readers
/// get one summary ([AppChartTexts.summary]).
class AppBarChart extends StatefulWidget {
  const AppBarChart({
    super.key,
    required this.entries,
    this.valueFormat = formatNumber,
    this.axisFormat,
    this.height = AppSizes.chartHeight,
    this.highlightIndex,
    this.onSelected,
    this.semanticLabel,
    this.texts = const AppChartTexts(),
  });

  final List<AppChartEntry> entries;

  /// Formats the values in the tooltip and the screen reader summary.
  final AppChartFormat valueFormat;

  /// Formats the axis labels; defaults to [valueFormat] (pass a short one, like "1,2 mil", when values are long).
  final AppChartFormat? axisFormat;
  final double height;

  /// Bar drawn in the accent color while nothing is touched (the current month); `null` paints every bar in it.
  final int? highlightIndex;

  /// Called with the touched bar, or `null` when the highlight is cleared.
  final ValueChanged<int?>? onSelected;

  /// What the chart shows, read first by screen readers ("Gasto por mês").
  final String? semanticLabel;
  final AppChartTexts texts;

  @override
  State<AppBarChart> createState() => _AppBarChartState();
}

class _AppBarChartState extends State<AppBarChart> with TickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this);
  late final AnimationController _lift = AnimationController(vsync: this, value: 1);
  List<double> _from = const [];
  List<double> _to = const [];
  bool _entering = true;
  int? _selected;
  ChartAxes? _axes;

  @override
  void initState() {
    super.initState();
    _to = _values(widget.entries);
    _from = List.filled(_to.length, 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _grow.value = 1;
      _lift.value = 1;
    } else if (_entering && !_grow.isAnimating && _grow.value == 0) {
      _play();
    }
  }

  @override
  void didUpdateWidget(AppBarChart old) {
    super.didUpdateWidget(old);
    final next = _values(widget.entries);
    if (_selected != null && _selected! >= next.length) _selected = null;
    if (_same(next, _to)) return;
    _from = [for (var i = 0; i < next.length; i++) i < _to.length ? _valueAt(i) : 0];
    _to = next;
    _entering = false;
    _play();
  }

  @override
  void dispose() {
    _grow.dispose();
    _lift.dispose();
    _axes?.dispose();
    super.dispose();
  }

  static List<double> _values(List<AppChartEntry> entries) => [for (final e in entries) e.safeValue];

  static bool _same(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _play() {
    if (context.reduceMotion) {
      _grow.value = 1;
      return;
    }
    final motion = context.motion;
    final staggered = math.min(_to.length, motion.staggerLimit);
    _grow.duration = _entering ? motion.slow + motion.staggerInterval * math.max(staggered - 1, 0) : motion.slow;
    _grow.forward(from: 0);
  }

  /// Value drawn for bar [i] at the current frame (can pass the target during the spring).
  double _valueAt(int i) {
    final t = _grow.value;
    final motion = context.motion;
    if (!_entering) return _from[i] + (_to[i] - _from[i]) * motion.move.transform(t);
    final total = _grow.duration?.inMicroseconds ?? 0;
    if (total == 0) return _to[i];
    final delay = motion.staggerInterval.inMicroseconds * math.min(i, motion.staggerLimit - 1) / total;
    final local = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
    return _to[i] * motion.pressRelease.transform(local);
  }

  void _select(int? index) {
    setState(() => _selected = index);
    if (index != null) {
      if (context.reduceMotion) {
        _lift.value = 1;
      } else {
        _lift
          ..duration = context.motion.pressBack
          ..forward(from: 0);
      }
    }
    widget.onSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    if (entries.every((e) => e.safeValue == 0)) {
      return ChartEmpty(icon: AppIcons.chartBar, text: widget.texts.empty, height: widget.height);
    }
    final style = ChartStyle.of(context);
    final highlighted = _selected ?? validChartIndex(widget.highlightIndex, entries.length);
    return Semantics(
      container: true,
      label: widget.texts.summary(widget.semanticLabel, entries, widget.valueFormat),
      child: ExcludeSemantics(
        child: SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final axes = _axes = ChartAxes.reuse(
                _axes,
                size: Size(constraints.maxWidth, widget.height),
                entries: entries,
                format: widget.axisFormat ?? widget.valueFormat,
                style: style,
                textScaler: MediaQuery.textScalerOf(context),
                textDirection: Directionality.of(context),
                slots: ChartSlots.centered,
              );
              final selected = _selected;
              return ChartTouch(
                selected: selected,
                hitTest: (p) => axes.indexAt(p.dx),
                onChanged: _select,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: BarChartPainter(
                          axes: axes,
                          style: style,
                          highlighted: highlighted,
                          selected: selected,
                          valueAt: _valueAt,
                          lift: _lift,
                          repaint: Listenable.merge([_grow, _lift]),
                        ),
                      ),
                    ),
                    if (selected != null)
                      Positioned.fill(
                        child: ChartTooltip(
                          index: selected,
                          anchor: Offset(
                            axes.xOf(selected),
                            axes.yOf(math.max(_to[selected], 0)) - AppSpacing.s4,
                          ),
                          label: entries[selected].label,
                          value: widget.valueFormat(entries[selected].safeValue),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Paints the grid, the labels and the bars of an [AppBarChart].
@visibleForTesting
class BarChartPainter extends CustomPainter {
  BarChartPainter({
    required this.axes,
    required this.style,
    required this.highlighted,
    required this.selected,
    required this.valueAt,
    required this.lift,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final ChartAxes axes;
  final ChartStyle style;
  final int? highlighted, selected;
  final double Function(int index) valueAt;
  final Animation<double> lift;

  /// Fill of bar [index] (read by the tests).
  Color colorOf(int index) => style.itemColor(index, highlighted);

  @override
  void paint(Canvas canvas, Size size) {
    axes.paint(canvas);
    final plot = axes.plot;
    final base = axes.yOf(0);
    final width = math.min(AppSizes.chartBarMaxWidth, axes.step * _barShare);
    final paint = Paint();
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, size.width, plot.bottom));
    for (var i = 0; i < axes.count; i++) {
      final value = valueAt(i);
      var top = axes.yOf(value);
      var w = width;
      if (i == selected) {
        final jump = lift.value;
        // The spring curve passes 1 and settles: the bar jumps a bit wider and taller, then rests lifted.
        w *= 1 + _liftWidth * jump;
        top += (value >= 0 ? -1 : 1) * AppSpacing.s4 * jump;
      }
      final x = axes.xOf(i);
      final rect = Rect.fromLTRB(x - w / 2, math.min(top, base), x + w / 2, math.max(top, base));
      if (rect.height <= 0) continue;
      const r = Radius.circular(AppSizes.chartBarRadius);
      final rrect = value >= 0
          ? RRect.fromRectAndCorners(rect, topLeft: r, topRight: r)
          : RRect.fromRectAndCorners(rect, bottomLeft: r, bottomRight: r);
      canvas.drawRRect(rrect, paint..color = colorOf(i));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BarChartPainter old) => true;
}
