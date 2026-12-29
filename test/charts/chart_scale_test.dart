import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/charts/chart_scale.dart';

void main() {
  group('REQ-1158 round axis', () {
    test('should step by 20 up to 100 for a max of 87 in 200 px', () {
      final scale = ChartScale.nice(low: 0, high: 87, pixels: 200, minSpacing: 40);
      expect(scale.ticks, [0, 20, 40, 60, 80, 100]);
    });

    test('should step by 0.2 up to 0.8 for a max of 0.7', () {
      final scale = ChartScale.nice(low: 0, high: 0.7, pixels: 200, minSpacing: 40);
      expect(scale.ticks, [0, 0.2, 0.4, 0.6, 0.8]);
    });

    test('should go below zero for negative values, in round steps', () {
      final scale = ChartScale.nice(low: -30, high: 50, pixels: 200, minSpacing: 40);
      expect(scale.ticks, [-40, -20, 0, 20, 40, 60]);
    });

    test('should take the next step when rounding the ends adds a line', () {
      final scale = ChartScale.nice(low: -1, high: 99, pixels: 80, minSpacing: 40);
      expect(scale.ticks, [-100, 0, 100]);
    });

    test('should end with values on both sides of zero when only one line fits', () {
      final scale = ChartScale.nice(low: -5, high: 5, pixels: 30, minSpacing: 24);
      expect(scale.ticks, [-5, 0, 5]);
      expect(scale.fraction(0), 0.5);
    });

    test('should never draw more lines than fit', () {
      for (final (low, high, pixels) in [
        (0.0, 87.0, 200.0),
        (-30.0, 50.0, 200.0),
        (0.0, 0.7, 120.0),
        (-1.0, 99.0, 80.0),
      ]) {
        final scale = ChartScale.nice(low: low, high: high, pixels: pixels, minSpacing: 40);
        expect(scale.ticks.length - 1, lessThanOrEqualTo((pixels ~/ 40).clamp(1, 99)), reason: '$low..$high');
      }
    });

    test('should span only the values when zero is left out', () {
      final scale = ChartScale.nice(low: 79.8, high: 82.5, pixels: 200, minSpacing: 40, includeZero: false);
      expect(scale.min, greaterThan(0));
      expect(scale.min, lessThanOrEqualTo(79.8));
      expect(scale.max, greaterThanOrEqualTo(82.5));
      expect(scale.max - scale.min, lessThan(10));
    });

    test('should put one step around a single repeated value away from zero', () {
      final scale = ChartScale.nice(low: 80, high: 80, pixels: 200, minSpacing: 40, includeZero: false);
      expect(scale.min, lessThan(80));
      expect(scale.max, greaterThan(80));
    });

    test('should keep positive steps for huge values', () {
      final scale = ChartScale.nice(low: 0, high: 3e20, pixels: 200, minSpacing: 40);
      expect(scale.step, greaterThan(0));
      expect(scale.max, greaterThanOrEqualTo(3e20));
    });

    test('should fall back to 0..1 when every value is zero', () {
      final scale = ChartScale.nice(low: 0, high: 0, pixels: 200, minSpacing: 40);
      expect(scale.ticks, [0, 1]);
    });

    test('should pick 1, 2 or 5 times a power of ten', () {
      expect(ChartScale.niceStep(17.4), 20);
      expect(ChartScale.niceStep(3), 5);
      expect(ChartScale.niceStep(0.14), 0.2);
      expect(ChartScale.niceStep(800), 1000);
    });
  });
}
