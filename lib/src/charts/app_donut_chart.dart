import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../craft/tabular_text.dart';
import '../formatters/text_format.dart';
import '../icons/app_icons.dart';
import '../motion/animated_count.dart';
import '../motion/app_haptic.dart';
import '../motion/press_scale.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import '../widgets/large_text.dart';
import '../widgets/staggered_entrance.dart';
import 'app_chart_entry.dart';
import 'chart_empty.dart';
import 'chart_motion_reset.dart';
import 'chart_style.dart';
import 'chart_touch.dart';

/// Ring thickness, as a share of its diameter.
const double _strokeShare = 0.16;

/// Gap between two slices, as a share of the full circle.
const double _gapShare = 0.006;

/// Side of the box of the center content, as a share of the inner diameter.
const double _centerShare = 0.8;

/// How far back the ring starts its entrance rotation (30 degrees).
const double _entranceTurn = -math.pi / 6;

/// Latest moment of the entrance a slice may start to sweep in (share of the whole entrance).
const double _maxDelayShare = 0.5;

/// Where the center content starts growing from when it is swapped.
const double _swapFrom = 0.95;

const double _fullCircle = 2 * math.pi;
const double _top = -math.pi / 2;

/// A ring showing the parts of a whole ("gastos por categoria"), with the total at its center.
///
/// Follows the theme of the app it runs in (tuned by [AppChartTheme]): slices clockwise from the
/// top in the series colors, center and legend in the text theme.
///
/// Playful by default:
/// - on first show the slices sweep in one after the other while the ring turns into place with a spring;
/// - a new list glides from the drawn shares to the new ones;
/// - a tap (or a finger going around the ring) springs the slice out of the ring, mutes the others, counts
///   the center up or down to its value and vibrates ([AppHaptic.selection]);
/// - the legend enters in cascade and selects a slice on tap;
/// - an empty list (or all zeros) shows [AppChartTexts.empty] with a breathing icon.
///
/// Zero and negative values have no slice. Under reduce motion everything is drawn in its final state at
/// once; the vibration stays. Screen readers get one summary ([AppChartTexts.summary]).
class AppDonutChart extends StatefulWidget {
  const AppDonutChart({
    super.key,
    required this.entries,
    this.valueFormat = formatNumber,
    this.size = AppSizes.chartDonut,
    this.highlightIndex,
    this.onSelected,
    this.semanticLabel,
    this.texts = const AppChartTexts(),
    this.center,
    this.showLegend = true,
  });

  final List<AppChartEntry> entries;

  /// Formats the values at the center, in the legend and in the screen reader summary.
  final AppChartFormat valueFormat;

  /// Diameter of the chart (shrinks when there is less width).
  final double size;

  /// Slice highlighted while nothing is touched; `null` for none.
  final int? highlightIndex;

  /// Called with the touched slice, or `null` when the selection is cleared.
  final ValueChanged<int?>? onSelected;

  /// What the chart shows, read first by screen readers ("Gastos por categoria").
  final String? semanticLabel;
  final AppChartTexts texts;

  /// Replaces the whole default content of the center (total and highlighted value).
  final Widget? center;

  /// Whether the list of slices (color, label, value and percentage) is shown under the ring.
  final bool showLegend;

  @override
  State<AppDonutChart> createState() => _AppDonutChartState();
}

class _AppDonutChartState extends State<AppDonutChart> with TickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this);
  late final AnimationController _lift = AnimationController(vsync: this, value: 1);
  List<double> _from = const [];
  List<double> _to = const [];
  bool _entering = true;
  int? _selected;

  /// Slice currently pulled out, and the one going back into the ring.
  int? _lifted, _lowered;

  /// Where the center counter starts from: the number it showed before.
  num? _countFrom = 0;

  @override
  void initState() {
    super.initState();
    _to = _shares(widget.entries);
    _from = List.filled(_to.length, 0);
    _lifted = _highlightedIn(widget.entries);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _grow.value = 1;
      _lift.value = 1;
    } else if (_entering && !_grow.isAnimating && _grow.value == 0 && _hasSlices(_to)) {
      _play();
    }
  }

  @override
  void didUpdateWidget(AppDonutChart old) {
    super.didUpdateWidget(old);
    final next = _shares(widget.entries);
    if (_selected != null && !_isSlice(widget.entries, _selected!)) _selected = null;
    _syncHighlight(old.entries);
    final length = math.max(next.length, _to.length);
    final target = [...next, for (var i = next.length; i < length; i++) 0.0];
    if (_same(target, _to)) return;
    // Coming back from the empty state plays the whole entrance again.
    _entering = !_hasSlices(_to);
    _from = [for (var i = 0; i < length; i++) !_entering && i < _to.length ? _drawnAt(i) : 0.0];
    _to = target;
    _play();
  }

  @override
  void dispose() {
    _grow.dispose();
    _lift.dispose();
    super.dispose();
  }

  static double _valueOf(AppChartEntry entry) => math.max(entry.safeValue, 0);

  static double _totalOf(List<AppChartEntry> entries) => entries.fold(0, (sum, e) => sum + _valueOf(e));

  static List<double> _shares(List<AppChartEntry> entries) {
    final total = _totalOf(entries);
    return [for (final e in entries) total > 0 ? _valueOf(e) / total : 0];
  }

  static bool _hasSlices(List<double> shares) => shares.any((s) => s > 0);

  static bool _isSlice(List<AppChartEntry> entries, int index) =>
      index >= 0 && index < entries.length && entries[index].safeValue > 0;

  static bool _same(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// The touched slice, or else [AppDonutChart.highlightIndex] when it has a slice.
  int? _highlightedIn(List<AppChartEntry> entries) {
    final index = _selected ?? widget.highlightIndex;
    return index != null && _isSlice(entries, index) ? index : null;
  }

  /// Whole numbers stay whole while counting ([AnimatedCount] rounds integers).
  static num _countable(double value) => value == value.roundToDouble() ? value.round() : value;

  static num _centerValue(List<AppChartEntry> entries, int? index) =>
      _countable(index != null && index < entries.length ? _valueOf(entries[index]) : _totalOf(entries));

  /// Moves the spring to the newly highlighted slice; [shown] are the entries on screen until now.
  void _syncHighlight(List<AppChartEntry> shown) {
    final next = _highlightedIn(widget.entries);
    if (next == _lifted) return;
    _countFrom = _centerValue(shown, _lifted);
    _lowered = _lifted;
    _lifted = next;
    if (context.reduceMotion) {
      _lift.value = 1;
    } else {
      _lift
        ..duration = context.motion.pressBack
        ..forward(from: 0);
    }
  }

  void _play() {
    if (context.reduceMotion) {
      _grow.value = 1;
      return;
    }
    final motion = context.motion;
    _grow.duration = _entering ? motion.slow * 2 : motion.slow;
    _grow.forward(from: 0);
  }

  /// Share of the circle slice [i] takes at the current frame, without the entrance.
  double _shareAt(int i) {
    if (i >= _to.length) return 0;
    if (_entering) return _to[i];
    return _from[i] + (_to[i] - _from[i]) * context.motion.move.transform(_grow.value);
  }

  /// How much of slice [i] the entrance has swept in (0 to 1), each slice a little after the previous one.
  double _progressAt(int i) {
    if (!_entering) return 1;
    final motion = context.motion;
    final total = _grow.duration?.inMicroseconds ?? 0;
    if (total == 0) return _grow.value;
    final delay = math.min(
      motion.staggerInterval.inMicroseconds * math.min(i, motion.staggerLimit - 1) / total,
      _maxDelayShare,
    );
    return motion.enter.transform(((_grow.value - delay) / (1 - delay)).clamp(0.0, 1.0));
  }

  double _drawnAt(int i) => _shareAt(i) * _progressAt(i);

  double _rotation() => _entering ? _entranceTurn * (1 - context.motion.pressRelease.transform(_grow.value)) : 0;

  /// How far out slice [i] is pulled (0 to 1, past 1 during the spring).
  double _liftAt(int i) {
    if (i == _lifted) return context.motion.pressRelease.transform(_lift.value);
    if (i == _lowered) return 1 - context.motion.move.transform(_lift.value);
    return 0;
  }

  void _select(int? index) {
    setState(() {
      _selected = index;
      _syncHighlight(widget.entries);
    });
    widget.onSelected?.call(index);
  }

  void _tapLegend(int index) {
    if (index != _selected) {
      AppHaptic.selection.play();
      _select(index);
    } else {
      _select(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    if (!entries.any((e) => e.safeValue > 0)) {
      return ChartEmpty(icon: AppIcons.chartDonut, text: widget.texts.empty, height: widget.size);
    }
    final style = ChartStyle.of(context);
    final highlighted = _highlightedIn(entries);
    return Semantics(
      container: true,
      label: widget.texts.summary(widget.semanticLabel, entries, widget.valueFormat),
      child: ExcludeSemantics(
        child: ChartMotionReset(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final diameter = math.min(widget.size, constraints.maxWidth);
                  final painter = DonutChartPainter(
                    style: style,
                    // Removed entries stay in the ring while they shrink away.
                    count: _to.length,
                    shareAt: _shareAt,
                    progressAt: _progressAt,
                    liftAt: _liftAt,
                    rotation: _rotation,
                    highlighted: highlighted,
                    repaint: Listenable.merge([_grow, _lift]),
                  );
                  final inner =
                      math.max(DonutChartPainter.outerOf(diameter) - DonutChartPainter.strokeOf(diameter), 0.0) * 2;
                  return ChartTouch(
                    selected: _selected,
                    hitTest: (p) => painter.sliceAt(p, Size.square(diameter)),
                    onChanged: _select,
                    child: SizedBox.square(
                      dimension: diameter,
                      child: CustomPaint(
                        painter: painter,
                        child: Center(
                          child: SizedBox.square(
                            dimension: inner * _centerShare,
                            child: Center(
                              child: widget.center ??
                                  _DonutCenter(
                                    highlighted: highlighted,
                                    value: _centerValue(entries, highlighted),
                                    from: _countFrom,
                                    label: highlighted == null ? widget.texts.total : entries[highlighted].label,
                                    valueFormat: widget.valueFormat,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (widget.showLegend) ...[
                const SizedBox(height: AppSpacing.s8),
                _DonutLegend(
                  entries: entries,
                  style: style,
                  highlighted: highlighted,
                  valueFormat: widget.valueFormat,
                  onTap: _tapLegend,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Center of the donut: the total, or the highlighted slice, counting up; swapped with a fade and a small scale.
class _DonutCenter extends StatelessWidget {
  const _DonutCenter({
    required this.highlighted,
    required this.value,
    required this.from,
    required this.label,
    required this.valueFormat,
  });

  final int? highlighted;
  final num value;
  final num? from;
  final String label;
  final AppChartFormat valueFormat;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return AnimatedSwitcher(
      duration: context.duration((m) => m.fast),
      switchInCurve: motion.enter,
      switchOutCurve: motion.exitCurve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: Tween(begin: _swapFrom, end: 1.0).animate(animation), child: child),
      ),
      child: FittedBox(
        key: ValueKey(highlighted),
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedCount(value: value, from: from, format: valueFormat, style: context.text.headlineSmall),
            Text(
              label,
              style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Legend under the donut, one row per slice with its values aligned in columns: color dot, label, value and
/// percentage. A tap highlights the slice; while one is highlighted its label is stronger and the others are muted.
class _DonutLegend extends StatelessWidget {
  const _DonutLegend({
    required this.entries,
    required this.style,
    required this.highlighted,
    required this.valueFormat,
    required this.onTap,
  });

  final List<AppChartEntry> entries;
  final ChartStyle style;
  final int? highlighted;
  final AppChartFormat valueFormat;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final total = entries.fold(0.0, (sum, e) => sum + math.max(e.safeValue, 0));
    final slices = [
      for (var i = 0; i < entries.length; i++)
        if (entries[i].safeValue > 0) i,
    ];
    final percents = [for (final i in slices) '${(entries[i].safeValue / total * 100).round()}%'];
    // Every row reserves the room of the longest percentage, so the value column lines up.
    final widest = percents.fold('', (top, p) => p.length > top.length ? p : top);
    return StaggerScope(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (position, i) in slices.indexed)
            StaggeredEntrance(
              key: ValueKey(i),
              index: position,
              child: _LegendItem(
                color: style.seriesAt(i),
                mutedAlpha: style.muted.a,
                highlighted: highlighted == null ? null : highlighted == i,
                label: entries[i].label,
                value: valueFormat(entries[i].safeValue),
                percent: percents[position],
                widestPercent: widest,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.mutedAlpha,
    required this.highlighted,
    required this.label,
    required this.value,
    required this.percent,
    required this.widestPercent,
    required this.onTap,
  });

  final Color color;
  final double mutedAlpha;

  /// Whether this is the highlighted slice; `null` while no slice is.
  final bool? highlighted;
  final String label, value, percent, widestPercent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final muted = highlighted == false;
    final textColor = muted ? colors.onSurfaceVariant : colors.onSurface;
    return PressScale(
      onTap: onTap,
      // The selection vibration is played by the chart, the same as on the ring.
      haptic: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Row(
          spacing: AppSpacing.s8,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: muted ? color.withValues(alpha: mutedAlpha) : color,
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: AppSizes.statusDot),
            ),
            Expanded(
              child: StackOnLargeText(
                spacing: AppSpacing.s8,
                main: Text(
                  label,
                  style: context.text.bodySmall?.copyWith(
                    color: textColor,
                    fontWeight: highlighted == true ? context.text.titleSmall?.fontWeight : null,
                  ),
                ),
                side: Wrap(
                  spacing: AppSpacing.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(value, style: context.text.bodySmall?.copyWith(color: textColor).tabular),
                    _LegendPercent(text: percent, widest: widestPercent),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Percentage of a legend row, end-aligned in a column as wide as [widest]; at large font it just follows the value.
class _LegendPercent extends StatelessWidget {
  const _LegendPercent({required this.text, required this.widest});

  final String text, widest;

  @override
  Widget build(BuildContext context) {
    final style = context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant).tabular;
    final percent = Text(text, style: style);
    if (isLargeText(context)) return percent;
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Text(widest, style: style),
        ),
        percent,
      ],
    );
  }
}

/// Paints the ring of an [AppDonutChart] and knows where each slice is.
@visibleForTesting
class DonutChartPainter extends CustomPainter {
  DonutChartPainter({
    required this.style,
    required this.count,
    required this.shareAt,
    required this.progressAt,
    required this.liftAt,
    required this.rotation,
    required this.highlighted,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final ChartStyle style;
  final int count;
  final int? highlighted;

  /// Share of the circle (0 to 1), entrance sweep (0 to 1) and pull out (0 to 1) of a slice.
  final double Function(int index) shareAt, progressAt, liftAt;

  /// Turn of the whole ring, in radians.
  final double Function() rotation;

  /// Ring thickness for a chart of [diameter].
  static double strokeOf(double diameter) => diameter * _strokeShare;

  /// Outer radius at rest: leaves room for a slice to move out and thicken.
  static double outerOf(double diameter) => math.max(diameter / 2 - AppSpacing.s8 - AppSpacing.s4, 0);

  /// Fill of slice [index]: its series color, muted while another slice is highlighted.
  Color colorOf(int index) {
    final color = style.seriesAt(index);
    return highlighted == null || highlighted == index ? color : color.withValues(alpha: style.muted.a);
  }

  /// Angle where slice [index] starts, clockwise from the top.
  double startOf(int index) {
    var before = 0.0;
    for (var i = 0; i < index; i++) {
      before += shareAt(i);
    }
    return _top + rotation() + before * _fullCircle;
  }

  /// Angle slice [index] covers at the current frame (the gap included).
  double sweepOf(int index) => shareAt(index) * progressAt(index) * _fullCircle;

  /// Middle of slice [index] on the ring at rest, in the coordinates of a chart of [size].
  Offset pointOf(int index, Size size) {
    final angle = startOf(index) + shareAt(index) * _fullCircle / 2;
    final radius = outerOf(size.shortestSide) - strokeOf(size.shortestSide) / 2;
    return size.center(Offset.zero) + Offset.fromDirection(angle, radius);
  }

  /// The slice under [position], or `null` at the center or away from the ring.
  int? sliceAt(Offset position, Size size) {
    final fromCenter = position - size.center(Offset.zero);
    final outer = outerOf(size.shortestSide);
    final radius = fromCenter.distance;
    if (radius < outer - strokeOf(size.shortestSide) || radius > outer + AppSizes.touchTarget / 2) return null;
    final turn = (fromCenter.direction - _top - rotation()) % _fullCircle;
    var end = 0.0;
    for (var i = 0; i < count; i++) {
      end += shareAt(i) * _fullCircle;
      if (shareAt(i) > 0 && turn <= end) return i;
    }
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final diameter = size.shortestSide;
    final stroke = strokeOf(diameter);
    final outer = outerOf(diameter);
    final center = size.center(Offset.zero);
    var slices = 0;
    for (var i = 0; i < count; i++) {
      if (shareAt(i) > 0) slices++;
    }
    const gap = _gapShare * _fullCircle;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt;
    for (var i = 0; i < count; i++) {
      final sweep = sweepOf(i);
      if (sweep <= 0) continue;
      final lift = liftAt(i);
      // A lone slice is a whole ring: it only thickens, moving it would push the ring off center.
      final lone = slices == 1;
      final trim = lone ? 0.0 : math.min(gap, sweep / 2);
      final start = startOf(i) + trim / 2;
      final thickness = stroke + AppSpacing.s4 * lift;
      final shift = lone ? Offset.zero : Offset.fromDirection(startOf(i) + sweep / 2, AppSpacing.s8 * lift);
      final radius = outer - stroke / 2 + AppSpacing.s4 * lift / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center + shift, radius: radius),
        start,
        sweep - trim,
        false,
        paint
          ..strokeWidth = thickness
          ..color = colorOf(i),
      );
    }
  }

  @override
  bool shouldRepaint(DonutChartPainter old) => true;
}
