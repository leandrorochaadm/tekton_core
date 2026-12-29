import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../formatters/text_format.dart';
import '../icons/app_icons.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'app_chart_entry.dart';
import 'chart_axes.dart';
import 'chart_empty.dart';
import 'chart_style.dart';
import 'chart_tooltip.dart';
import 'chart_touch.dart';

/// Scale the point marker starts its pop from (nothing on screen grows from zero).
const double _markerFrom = 0.6;

/// How far the pulse ring grows past the marker, as a multiple of the marker radius.
const double _ringGrowth = 1.5;

/// A line to show a trend over 2 or more periods ("saldo nos últimos meses").
///
/// Follows the theme of the app it runs in (tuned by [AppChartTheme]): line in the primary color,
/// grid in outlineVariant, labels in labelSmall with tabular figures. The curve is a monotone cubic one, so it
/// is smooth but never goes above or below the values it joins. Only one point carries a marker: the touched
/// one, else [highlightIndex], else the last one.
///
/// Playful by default:
/// - on first show the line draws itself from left to right; then the marker pops in with the spring of
///   [AppMotion.pressRelease] and a soft ring pulses [AppMotion.ambientCycles] times and stops;
/// - new values glide from the drawn ones ([AppMotion.move]); a list with another length is drawn again;
/// - a tap (or dragging the finger) shows a guide line, the marker and a tooltip on the nearest point, with
///   [AppHaptic.selection] on each new one;
/// - an empty list (or all zeros) shows [AppChartTexts.empty] with a breathing icon.
///
/// Under reduce motion everything is drawn in its final state at once; the vibration stays. Screen readers
/// get one summary ([AppChartTexts.summary]).
class AppLineChart extends StatefulWidget {
  const AppLineChart({
    super.key,
    required this.entries,
    this.valueFormat = formatNumber,
    this.axisFormat,
    this.height = AppSizes.chartHeight,
    this.highlightIndex,
    this.onSelected,
    this.semanticLabel,
    this.texts = const AppChartTexts(),
    this.showArea = true,
    this.startAtZero = true,
  });

  final List<AppChartEntry> entries;

  /// Formats the values in the tooltip and the screen reader summary.
  final AppChartFormat valueFormat;

  /// Formats the axis labels; defaults to [valueFormat] (pass a short one, like "1,2 mil", when values are long).
  final AppChartFormat? axisFormat;
  final double height;

  /// Point marked while nothing is touched; `null` marks the last one.
  final int? highlightIndex;

  /// Called with the touched point, or `null` when the highlight is cleared.
  final ValueChanged<int?>? onSelected;

  /// What the chart shows, read first by screen readers ("Saldo por mês").
  final String? semanticLabel;
  final AppChartTexts texts;

  /// Soft gradient fill between the line and the zero line (or the base of the plot).
  final bool showArea;

  /// False makes the value axis span only the values, for data far from zero (a body weight around 80 kg
  /// would look flat from zero). The chart then says so under it ([AppChartTexts.axisNotFromZero]).
  final bool startAtZero;

  @override
  State<AppLineChart> createState() => _AppLineChartState();
}

class _AppLineChartState extends State<AppLineChart> with TickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(vsync: this);
  late final AnimationController _glide = AnimationController(vsync: this, value: 1);
  late final AnimationController _lift = AnimationController(vsync: this);
  late final AnimationController _pulse = AnimationController(vsync: this);
  List<double> _from = const [];
  List<double> _to = const [];
  int? _selected;
  ChartAxes? _axes;

  @override
  void initState() {
    super.initState();
    _from = _to = _values(widget.entries);
    // Created up front: creating them lazily in dispose would look up the context after it is gone.
    _glide;
    _lift;
    _pulse;
    _reveal.addStatusListener(_onReveal);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _reveal.value = 1;
      _glide.value = 1;
      _lift.value = 1;
      _pulse
        ..stop()
        ..value = 0;
    } else if (_reveal.value == 0 && !_reveal.isAnimating) {
      _play();
    }
  }

  @override
  void didUpdateWidget(AppLineChart old) {
    super.didUpdateWidget(old);
    final next = _values(widget.entries);
    if (_selected != null && _selected! >= next.length) _selected = null;
    if (!_same(next, _to)) {
      if (next.length != _to.length || _blank(_to)) {
        _from = _to = next;
        _glide.value = 1;
        _play();
      } else {
        _from = [for (var i = 0; i < next.length; i++) _valueAt(i)];
        _to = next;
        _animate(_glide, context.motion.slow);
      }
    }
    if (widget.highlightIndex != old.highlightIndex && _reveal.isCompleted) _jump();
  }

  @override
  void dispose() {
    _reveal.dispose();
    _glide.dispose();
    _lift.dispose();
    _pulse.dispose();
    _axes?.dispose();
    super.dispose();
  }

  static List<double> _values(List<AppChartEntry> entries) => [for (final e in entries) e.safeValue];

  static bool _blank(List<double> values) => values.every((v) => v == 0);

  static bool _same(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Runs [controller] from the start over [duration]; under reduce motion it jumps to the end.
  void _animate(AnimationController controller, Duration duration) {
    if (context.reduceMotion) {
      controller.value = 1;
      return;
    }
    controller
      ..duration = duration
      ..forward(from: 0);
  }

  /// The entrance: the line draws itself, then [_onReveal] pops the marker.
  void _play() {
    _lift.value = 0;
    _pulse
      ..stop()
      ..value = 0;
    if (_blank(_to)) {
      _reveal.value = 0;
      return;
    }
    // The one hero entrance of the chart: twice the slow duration.
    _animate(_reveal, context.motion.slow * 2);
  }

  void _onReveal(AnimationStatus status) {
    if (status != AnimationStatus.completed || context.reduceMotion) return;
    final motion = context.motion;
    _jump();
    _animate(_pulse, motion.ambient * motion.ambientCycles);
  }

  /// Pops the marker on the point it moved to.
  void _jump() => _animate(_lift, context.motion.pressBack);

  double _valueAt(int i) => _from[i] + (_to[i] - _from[i]) * context.motion.move.transform(_glide.value);

  void _select(int? index) {
    setState(() => _selected = index);
    _jump();
    widget.onSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    if (entries.every((e) => e.safeValue == 0)) {
      return ChartEmpty(icon: AppIcons.chartLine, text: widget.texts.empty, height: widget.height);
    }
    final style = ChartStyle.of(context);
    final motion = context.motion;
    final selected = _selected;
    final resting = validChartIndex(widget.highlightIndex, entries.length) ?? entries.length - 1;
    final summary = widget.texts.summary(widget.semanticLabel, entries, widget.valueFormat);
    return LayoutBuilder(
      builder: (context, constraints) {
        final axes = _axes = ChartAxes.reuse(
          _axes,
          size: Size(constraints.maxWidth, widget.height),
          entries: entries,
          format: widget.axisFormat ?? widget.valueFormat,
          style: style,
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
          slots: ChartSlots.edges,
          includeZero: widget.startAtZero,
        );
        // Asked to the axis, not to the values: rounding out to whole steps may bring zero back in.
        final truncated = !widget.startAtZero && (axes.scale.min > 0 || axes.scale.max < 0);
        final drawing = ChartTouch(
          selected: selected,
          hitTest: (p) => axes.indexAt(p.dx),
          onChanged: _select,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: LineChartPainter(
                    axes: axes,
                    style: style,
                    surface: context.colors.surface,
                    showArea: widget.showArea,
                    selected: selected,
                    resting: resting,
                    valueAt: _valueAt,
                    reveal: _reveal,
                    revealCurve: motion.enter,
                    lift: _lift,
                    liftCurve: motion.pressRelease,
                    pulse: _pulse,
                    pulseCycles: motion.ambientCycles,
                    repaint: Listenable.merge([_reveal, _glide, _lift, _pulse]),
                  ),
                ),
              ),
              if (selected != null)
                Positioned.fill(
                  child: ChartTooltip(
                    index: selected,
                    anchor: Offset(axes.xOf(selected), axes.yOf(_to[selected]) - AppSizes.chartPoint / 2),
                    label: entries[selected].label,
                    value: widget.valueFormat(entries[selected].safeValue),
                  ),
                ),
            ],
          ),
        );
        return Semantics(
          container: true,
          label: truncated ? '$summary. ${widget.texts.axisNotFromZero}' : summary,
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: constraints.maxWidth, height: widget.height, child: drawing),
                if (truncated) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    widget.texts.axisNotFromZero,
                    style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Paints the grid, the labels, the area, the line and the marker of an [AppLineChart].
@visibleForTesting
class LineChartPainter extends CustomPainter {
  LineChartPainter({
    required this.axes,
    required this.style,
    required this.surface,
    required this.showArea,
    required this.selected,
    required this.resting,
    required this.valueAt,
    required this.reveal,
    required this.revealCurve,
    required this.lift,
    required this.liftCurve,
    required this.pulse,
    required this.pulseCycles,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final ChartAxes axes;
  final ChartStyle style;

  /// Ring around the marker, so it stands out over the line.
  final Color surface;
  final bool showArea;

  /// Touched point, if any.
  final int? selected;

  /// Point marked while nothing is touched.
  final int resting;
  final double Function(int index) valueAt;
  final Animation<double> reveal, lift, pulse;
  final Curve revealCurve, liftCurve;
  final int pulseCycles;

  /// Color of the line (read by the tests).
  Color get lineColor => style.accent;

  /// Share of the plot width already drawn by the entrance.
  double get revealed => revealCurve.transform(reveal.value);

  /// The marked point, or `null` while the line is still being drawn and nothing is touched.
  int? get markerIndex => selected ?? (reveal.value == 1 ? resting : null);

  double get markerScale => _markerFrom + (1 - _markerFrom) * liftCurve.transform(lift.value);

  /// Whether the ring around the resting marker is moving.
  bool get pulsing => selected == null && pulse.value > 0 && pulse.value < 1;

  /// Where each point is drawn at the current frame.
  List<Offset> get points => [for (var i = 0; i < axes.count; i++) Offset(axes.xOf(i), axes.yOf(valueAt(i)))];

  /// Smooth curve through [points] (increasing x) by monotone cubic interpolation (Fritsch–Carlson): between
  /// two points it never leaves the range of their values.
  static Path linePath(List<Offset> points) {
    final path = Path();
    if (points.isEmpty) return path;
    path.moveTo(points.first.dx, points.first.dy);
    final n = points.length;
    if (n < 2) return path;
    final slopes = [
      for (var i = 0; i < n - 1; i++)
        points[i + 1].dx == points[i].dx ? 0.0 : (points[i + 1].dy - points[i].dy) / (points[i + 1].dx - points[i].dx),
    ];
    // Tangents: the mean of the neighbor slopes, flat on peaks, valleys and level stretches.
    final tangents = [
      slopes.first,
      for (var i = 1; i < n - 1; i++) slopes[i - 1] * slopes[i] <= 0 ? 0.0 : (slopes[i - 1] + slopes[i]) / 2,
      slopes.last,
    ];
    for (var i = 0; i < n - 1; i++) {
      if (slopes[i] == 0) {
        tangents[i] = tangents[i + 1] = 0;
        continue;
      }
      final a = tangents[i] / slopes[i], b = tangents[i + 1] / slopes[i];
      final length = math.sqrt(a * a + b * b);
      // Fritsch–Carlson limit: keeping (a, b) inside a circle of radius 3 keeps the segment monotone.
      if (length > 3) {
        tangents[i] = 3 / length * a * slopes[i];
        tangents[i + 1] = 3 / length * b * slopes[i];
      }
    }
    for (var i = 0; i < n - 1; i++) {
      final p = points[i], q = points[i + 1];
      final third = (q.dx - p.dx) / 3;
      path.cubicTo(
        p.dx + third,
        p.dy + tangents[i] * third,
        q.dx - third,
        q.dy - tangents[i + 1] * third,
        q.dx,
        q.dy,
      );
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    axes.paint(canvas);
    final plot = axes.plot;
    final drawn = points;
    final marked = markerIndex;
    if (selected != null) {
      final x = drawn[selected!].dx;
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, plot.bottom),
        Paint()
          ..color = style.grid
          ..strokeWidth = AppSizes.borderThin,
      );
    }
    final t = revealed;
    if (drawn.length > 1 && t > 0) {
      final line = linePath(drawn);
      canvas.save();
      // Room for the round caps at both ends once fully revealed. Vertically it keeps the old values of a glide
      // (off the new axis) inside the plot.
      canvas.clipRect(
        Rect.fromLTRB(
          plot.left - AppSizes.chartStroke,
          plot.top - AppSizes.chartStroke,
          plot.left + (plot.width + AppSizes.chartStroke) * t,
          plot.bottom + AppSizes.chartStroke,
        ),
      );
      if (showArea) _paintArea(canvas, line, drawn);
      canvas.drawPath(
        line,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.chartStroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }
    // A single point has no line: its marker is the whole drawing.
    if (marked != null) _paintMarker(canvas, drawn[marked]);
  }

  /// Fill from the line to the zero line, fading out towards it (from both sides when there are negatives).
  void _paintArea(Canvas canvas, Path line, List<Offset> drawn) {
    final plot = axes.plot;
    if (plot.height <= 0) return;
    // The zero line, or the edge of the plot nearest to it when the axis leaves zero out.
    final base = axes.yOf(0).clamp(plot.top, plot.bottom).toDouble();
    final area = Path.from(line)
      ..lineTo(drawn.last.dx, base)
      ..lineTo(drawn.first.dx, base)
      ..close();
    final strong = lineColor.withValues(alpha: AppOpacity.chartArea);
    final clear = lineColor.withValues(alpha: 0);
    final zero = ((base - plot.top) / plot.height).clamp(0.0, 1.0);
    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          plot.topCenter,
          plot.bottomCenter,
          [strong, clear, if (zero < 1) strong],
          [0, zero, if (zero < 1) 1],
        ),
    );
  }

  void _paintMarker(Canvas canvas, Offset center) {
    const radius = AppSizes.chartPoint / 2;
    if (pulsing) {
      final t = Curves.easeOut.transform((pulse.value * pulseCycles) % 1);
      canvas.drawCircle(
        center,
        radius * (1 + _ringGrowth * t),
        Paint()..color = lineColor.withValues(alpha: AppOpacity.chartMuted * (1 - t)),
      );
    }
    final scale = markerScale;
    canvas.drawCircle(center, (radius + AppSizes.borderFocus) * scale, Paint()..color = surface);
    canvas.drawCircle(center, radius * scale, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(LineChartPainter old) => true;
}
