import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

void main() {
  group('AppChartEntry', () {
    test('should compare by label and value', () {
      const a = AppChartEntry(label: 'ago', value: 2);
      expect(a, const AppChartEntry(label: 'ago', value: 2));
      expect(a.hashCode, const AppChartEntry(label: 'ago', value: 2).hashCode);
      expect(a, isNot(const AppChartEntry(label: 'ago', value: 3)));
      expect(a, isNot(const AppChartEntry(label: 'set', value: 2)));
      expect(a.toString(), contains('ago'));
    });

    test('should draw not finite values as zero', () {
      expect(const AppChartEntry(label: 'x', value: double.nan).safeValue, 0);
      expect(const AppChartEntry(label: 'x', value: double.infinity).safeValue, 0);
    });
  });

  group('REQ-1151 default format', () {
    test('should use the Brazilian number pattern', () {
      expect(formatNumber(1234.5), '1.234,5');
    });
  });

  group('REQ-1157 summary', () {
    test('should read the title, the count and the highest value', () {
      const texts = AppChartTexts();
      const entries = [AppChartEntry(label: 'jul', value: 10), AppChartEntry(label: 'ago', value: 4120)];
      expect(texts.summary('Gasto', entries, formatNumber), 'Gasto. 2 itens. Maior valor: ago, 4.120');
      expect(texts.summary(null, entries.take(1).toList(), formatNumber), '1 item. Maior valor: jul, 10');
      expect(texts.summary(null, const [], formatNumber), '0 itens');
    });
  });

  group('REQ-1150 AppChartTheme', () {
    const a = AppChartTheme(
      accent: Color(0xFF000000),
      mutedOpacity: 0.2,
      grid: Color(0xFF000000),
      series: [Color(0xFF000000), Color(0xFF000000)],
    );
    const b = AppChartTheme(
      accent: Color(0xFFFFFFFF),
      mutedOpacity: 0.6,
      grid: Color(0xFFFFFFFF),
      series: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    );

    test('should copy with new values and keep the others', () {
      final copy = a.copyWith(mutedOpacity: 0.5);
      expect(copy.mutedOpacity, 0.5);
      expect(copy.accent, a.accent);
      expect(copy.series, a.series);
    });

    test('should blend between light and dark', () {
      final mid = a.lerp(b, 0.5);
      expect(mid.mutedOpacity, closeTo(0.4, 1e-9));
      expect(mid.accent, Color.lerp(a.accent, b.accent, 0.5));
      expect(mid.series!.first, Color.lerp(a.series!.first, b.series!.first, 0.5));
      expect(a.lerp(null, 0.5), a);
    });

    test('should switch series halfway when the lists differ in length', () {
      const c = AppChartTheme(series: [Color(0xFFFFFFFF)]);
      expect(a.lerp(c, 0.4).series, a.series);
      expect(a.lerp(c, 0.6).series, c.series);
    });
  });
}
