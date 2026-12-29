import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// The value axis of a bar or line chart: from [min] to [max] in steps of [step].
///
/// Steps are 1, 2 or 5 times a power of ten (the pattern of `fl_chart`'s `getEfficientInterval`), so the grid
/// reads at a glance. The axis always holds zero.
@immutable
class ChartScale {
  const ChartScale._(this.min, this.max, this.step);

  /// Picks the scale for values in [low]..[high] drawn over [pixels], keeping at least [minSpacing] between
  /// grid lines. With [includeZero] false the axis only spans the values (rounded out to whole steps).
  factory ChartScale.nice({
    required double low,
    required double high,
    required double pixels,
    required double minSpacing,
    bool includeZero = true,
  }) {
    final lo = includeZero ? math.min(0.0, low) : low;
    final hi = includeZero ? math.max(0.0, high) : high;
    final range = hi - lo;
    if (range <= 0) {
      if (includeZero || lo == 0) return const ChartScale._(0, 1, 1);
      // A single repeated value away from zero: one step around it.
      final step = niceStep(lo.abs() / 10);
      return ChartScale._((lo / step).floor() * step - step, (hi / step).ceil() * step + step, step);
    }
    // Values on both sides of zero need at least two steps (one below, one above): with one the loop below
    // would grow the step forever.
    final maxLines = math.max(lo < 0 && hi > 0 ? 2 : 1, pixels ~/ minSpacing);
    var step = niceStep(range / maxLines);
    // Rounding the ends out can add one more line than fits: take the next step then.
    while (((hi / step).ceil() - (lo / step).floor()) > maxLines) {
      step = niceStep(step * 1.01);
    }
    return ChartScale._((lo / step).floor() * step, (hi / step).ceil() * step, step);
  }

  final double min, max, step;

  /// Values of the grid lines, from [min] up to [max].
  List<double> get ticks {
    final count = ((max - min) / step).round();
    // Multiplying (instead of adding) keeps 0.1 * 3 from drifting to 0.30000000000000004 more than once.
    return [for (var i = 0; i <= count; i++) _clean(min + step * i)];
  }

  /// Share (0 at [min], 1 at [max]) of [value] along the axis.
  double fraction(double value) => (value - min) / (max - min);

  /// Smallest of 1, 2 or 5 times a power of ten that is at least [raw].
  @visibleForTesting
  static double niceStep(double raw) {
    if (raw <= 0 || !raw.isFinite) return 1;
    final power = math.pow(10.0, (math.log(raw) / math.ln10).floor()).toDouble();
    final unit = raw / power;
    final nice = unit <= 1 ? 1 : (unit <= 2 ? 2 : (unit <= 5 ? 5 : 10));
    return _clean(nice * power);
  }

  /// Drops float noise (0.30000000000000004 -> 0.3).
  static double _clean(double v) => double.parse(v.toStringAsPrecision(12));
}
