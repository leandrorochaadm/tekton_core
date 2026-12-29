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

/// Ranking of categories with long labels ("Alimentação fora de casa"): one row per item with its label, its
/// value and a thin bar proportional to the largest value shown.
///
/// Sorted from the largest to the smallest unless [sort] is false. With [maxItems], the smallest items are
/// summed into one last row labeled [othersLabel], with a neutral bar so it reads as a group.
///
/// Follows the theme of the app it runs in (tuned by `AppChartTheme`): bars in the primary color
/// and, with [highlightIndex], the others muted (the summed row is always neutral), on a surfaceContainerHighest track.
///
/// Playful by default: rows enter in cascade, each bar fills with the overshooting `AppMotion.pressRelease`
/// curve while its value counts up, new values glide from the drawn ones, and with [onTap] each row sinks under
/// the finger and vibrates ([AppHaptic.tap]). Under reduce motion everything is shown in its final state at
/// once; the vibration stays.
class AppRankingBars extends StatelessWidget {
  const AppRankingBars({
    super.key,
    required this.entries,
    this.valueFormat = formatNumber,
    this.sort = true,
    this.maxItems,
    this.othersLabel = 'Outros',
    this.highlightIndex,
    this.onTap,
    this.semanticLabel,
    this.texts = const AppChartTexts(),
  }) : assert(maxItems == null || maxItems >= 2);

  final List<AppChartEntry> entries;

  /// Formats the value of each row and of the screen reader summary.
  final AppChartFormat valueFormat;

  /// Largest first; false keeps the order of [entries].
  final bool sort;

  /// Most rows shown. With more [entries], the `maxItems - 1` largest stay and the rest become one row.
  final int? maxItems;

  /// Label of the row that sums the items left out by [maxItems].
  final String othersLabel;

  /// Index, in the rows as shown, of the bar drawn in the accent color; `null` paints every bar in it.
  /// The summed row keeps its neutral color either way.
  final int? highlightIndex;

  /// Called with the tapped item; for the summed row, an entry with [othersLabel] and the sum.
  final ValueChanged<AppChartEntry>? onTap;

  /// What the list shows, read first by screen readers ("Gasto por categoria").
  final String? semanticLabel;
  final AppChartTexts texts;

  /// The rows to draw and whether the last one is the summed one.
  (List<AppChartEntry>, bool) _rows() {
    int largestFirst(AppChartEntry a, AppChartEntry b) => b.safeValue.compareTo(a.safeValue);
    // Positions, not entries: equal entries stay apart and ties keep the order of the app.
    final order = List.generate(entries.length, (i) => i);
    final byValue = [...order]..sort((a, b) {
        final result = largestFirst(entries[a], entries[b]);
        return result != 0 ? result : a.compareTo(b);
      });
    final max = maxItems;
    if (max == null || entries.length <= max) {
      return ([for (final i in sort ? byValue : order) entries[i]], false);
    }
    final kept = byValue.take(max - 1).toSet();
    final rest = byValue.skip(max - 1).fold<double>(0, (sum, i) => sum + entries[i].safeValue);
    return (
      [
        for (final i in sort ? byValue : order)
          if (kept.contains(i)) entries[i],
        AppChartEntry(label: othersLabel, value: rest),
      ],
      true,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (entries.every((e) => e.safeValue == 0)) {
      return ChartEmpty(icon: AppIcons.chartBar, text: texts.empty, height: AppSizes.illustration);
    }
    final (rows, hasOthers) = _rows();
    final largest = rows.fold<double>(0, (top, e) => math.max(top, e.safeValue));
    final style = ChartStyle.of(context);
    final tap = onTap;
    // The summed row is a group, not a category: it never takes the accent.
    final grouped = context.colors.onSurfaceVariant.withValues(alpha: AppOpacity.chartMuted);
    final highlighted = validChartIndex(highlightIndex, rows.length);
    // Rows are keyed by label (plus occurrence), so a reorder moves each bar instead of morphing it.
    final seen = <String, int>{};
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: texts.summary(semanticLabel, entries, valueFormat),
      child: ChartMotionReset(
        child: StaggerScope(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s12,
            children: [
              for (var i = 0; i < rows.length; i++)
                StaggeredEntrance(
                  key: hasOthers && i == rows.length - 1
                      ? const ValueKey('others')
                      : ValueKey((rows[i].label, seen.update(rows[i].label, (n) => n + 1, ifAbsent: () => 0))),
                  index: i,
                  child: _RankingRow(
                    index: i,
                    entry: rows[i],
                    share: largest > 0 ? (rows[i].safeValue / largest).clamp(0.0, 1.0) : 0,
                    color: hasOthers && i == rows.length - 1 ? grouped : style.itemColor(i, highlighted),
                    valueFormat: valueFormat,
                    onTap: tap == null ? null : () => tap(rows[i]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label and value over the bar, read as one element ("Mercado, 1.200").
class _RankingRow extends StatelessWidget {
  const _RankingRow({
    required this.index,
    required this.entry,
    required this.share,
    required this.color,
    required this.valueFormat,
    required this.onTap,
  });

  final int index;
  final AppChartEntry entry;
  final double share;
  final Color color;
  final AppChartFormat valueFormat;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final onSurface = context.colors.onSurface;
    final value = entry.safeValue;
    // Whole numbers count in whole steps, with no flickering decimals on the way.
    final num counted = value == value.roundToDouble() ? value.toInt() : value;
    final tap = onTap;
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s4,
      children: [
        StackOnLargeText(
          spacing: AppSpacing.s8,
          main: Text(entry.label, style: context.text.bodyMedium?.copyWith(color: onSurface)),
          side: AnimatedCount(
            value: counted,
            from: 0,
            format: valueFormat,
            style: context.text.labelLarge?.copyWith(color: onSurface).tabular,
          ),
        ),
        _RankingBar(index: index, share: share, color: color),
      ],
    );
    if (tap != null) {
      content = PressScale(
        onTap: tap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: content,
        ),
      );
    }
    return Semantics(
      container: true,
      label: '${entry.label}, ${valueFormat(value)}',
      button: tap != null ? true : null,
      // The descendants are excluded, so the tap of a screen reader is declared here.
      onTap: tap == null
          ? null
          : () {
              AppHaptic.tap.play();
              tap();
            },
      excludeSemantics: true,
      child: content,
    );
  }
}

/// The thin bar of a row: fills from zero on first show (later rows start later) and glides to new shares.
class _RankingBar extends StatefulWidget {
  const _RankingBar({required this.index, required this.share, required this.color});

  final int index;
  final double share;
  final Color color;

  @override
  State<_RankingBar> createState() => _RankingBarState();
}

class _RankingBarState extends State<_RankingBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  Curve _curve = Curves.linear;
  double _from = 0;
  late double _to = widget.share;
  bool _started = false;

  /// Share drawn at the current frame (can pass the target during the spring).
  double get _current => _from + (_to - _from) * _curve.transform(_controller.value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _started = true;
      _controller.value = 1;
      return;
    }
    if (_started) return;
    _started = true;
    final motion = context.motion;
    final delay = motion.staggerInterval * math.max(math.min(widget.index, motion.staggerLimit - 1), 0);
    final total = delay + motion.slow;
    _play(total, Interval(delay.inMicroseconds / total.inMicroseconds, 1, curve: motion.pressRelease));
  }

  @override
  void didUpdateWidget(_RankingBar old) {
    super.didUpdateWidget(old);
    if (widget.share == _to) return;
    _from = _current;
    _to = widget.share;
    if (context.reduceMotion) {
      _controller.value = 1;
    } else {
      _play(context.motion.slow, context.motion.move);
    }
  }

  void _play(Duration duration, Curve curve) {
    _curve = curve;
    _controller
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: AppSizes.chartRankingBar,
        width: double.infinity,
        child: CustomPaint(
          painter: RankingBarPainter(
            shareAt: () => _current,
            fill: widget.color,
            track: context.colors.surfaceContainerHighest,
            textDirection: Directionality.of(context),
            repaint: _controller,
          ),
        ),
      );
}

/// Paints the track and the fill of one row of an [AppRankingBars].
@visibleForTesting
class RankingBarPainter extends CustomPainter {
  RankingBarPainter({
    required this.shareAt,
    required this.fill,
    required this.track,
    required this.textDirection,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final double Function() shareAt;
  final Color fill, track;
  final TextDirection textDirection;

  /// Share of the track filled at the current frame (read by the tests).
  double get share => shareAt();

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(AppRadius.pill);
    final paint = Paint()..color = track;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, radius), paint);
    // The spring passes the target; the fill never leaves the track.
    final width = size.width * share.clamp(0.0, 1.0);
    if (width <= 0) return;
    final left = textDirection == TextDirection.rtl ? size.width - width : 0.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(left, 0, width, size.height), radius),
      paint..color = fill,
    );
  }

  @override
  bool shouldRepaint(RankingBarPainter old) => true;
}
