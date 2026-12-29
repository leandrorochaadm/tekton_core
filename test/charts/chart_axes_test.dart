import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/charts/chart_axes.dart';
import 'package:tekton_core/src/charts/chart_style.dart';
import 'package:tekton_core/tekton_core.dart';

const _style = ChartStyle(
  accent: Color(0xFF000000),
  muted: Color(0x59000000),
  grid: Color(0xFFCCCCCC),
  label: TextStyle(fontSize: 11),
  series: [Color(0xFF000000)],
);

ChartAxes _layout(
  List<AppChartEntry> entries, {
  double width = 300,
  double scale = 1,
  ChartSlots slots = ChartSlots.centered,
  TextDirection direction = TextDirection.ltr,
}) =>
    ChartAxes.layout(
      size: Size(width, 200),
      entries: entries,
      format: formatNumber,
      style: _style,
      textScaler: TextScaler.linear(scale),
      textDirection: direction,
      slots: slots,
    );

/// The shown indexes are a constant distance apart.
void expectEven(ChartAxes axes) {
  final shown = axes.shownLabels;
  final gaps = {for (var i = 1; i < shown.length; i++) shown[i] - shown[i - 1]};
  expect(gaps.length, lessThanOrEqualTo(1), reason: 'uneven labels $shown');
}

/// Every drawn label starts past the end of the previous one.
void expectApart(ChartAxes axes) {
  final spans = axes.labelSpans;
  for (var i = 1; i < spans.length; i++) {
    expect(spans[i].$1, greaterThanOrEqualTo(spans[i - 1].$2), reason: 'labels ${i - 1} and $i touch');
  }
}

void main() {
  final days = [for (var i = 0; i < 30; i++) AppChartEntry(label: 'dia ${i + 1}', value: i + 1)];

  group('REQ-1159 labels', () {
    for (final slots in ChartSlots.values) {
      testWidgets('should space the labels evenly back from the last at 200% ($slots)', (tester) async {
        final axes = _layout(days, scale: 2, slots: slots);
        expect(axes.shownLabels.length, greaterThan(1));
        expect(axes.shownLabels.last, 29);
        expectEven(axes);
        expectApart(axes);
        axes.dispose();
      });

      testWidgets('should not skip unevenly near the last month ($slots)', (tester) async {
        const names = ['nov', 'dez', 'jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out'];
        final months = [for (final name in names) AppChartEntry(label: name, value: 1)];
        for (var width = 100.0; width <= 500; width += 10) {
          final axes = _layout(months, width: width, slots: slots);
          expect(axes.shownLabels.last, 11, reason: 'width $width');
          expectEven(axes);
          expectApart(axes);
          axes.dispose();
        }
        final narrow = _layout(months, width: 200, slots: slots);
        expect(narrow.shownLabels.length, inExclusiveRange(1, 12));
        narrow.dispose();
      });
    }

    testWidgets('should show the first label when it falls on the stride', (tester) async {
      final axes = _layout(days.take(5).toList(), width: 500);
      expect(axes.shownLabels, [0, 1, 2, 3, 4]);
      axes.dispose();
    });

    testWidgets('should show only the last when two wide labels do not fit', (tester) async {
      final axes = _layout(
        const [
          AppChartEntry(label: 'primeiro trimestre', value: 1),
          AppChartEntry(label: 'segundo trimestre', value: 2),
        ],
        width: 160,
      );
      expect(axes.shownLabels, [1]);
      axes.dispose();
    });

    testWidgets('should show the only label of a single item', (tester) async {
      final axes = _layout(const [AppChartEntry(label: 'nov', value: 3)]);
      expect(axes.shownLabels, [0]);
      axes.dispose();
    });
  });

  group('RTL', () {
    testWidgets('should put the value labels on the right', (tester) async {
      final axes = _layout(days.take(5).toList(), direction: TextDirection.rtl);
      expect(axes.plot.left, 0);
      expect(axes.plot.right, lessThan(300));
      expect(axes.indexAt(axes.xOf(1)), 1);
      axes.dispose();
    });
  });

  group('reuse', () {
    testWidgets('should keep the layout while nothing it measured changed', (tester) async {
      final first = _layout(days);
      ChartAxes again({Size size = const Size(300, 200)}) => ChartAxes.reuse(
            first,
            size: size,
            entries: [...days],
            format: formatNumber,
            style: _style,
            textScaler: TextScaler.noScaling,
            textDirection: TextDirection.ltr,
            slots: ChartSlots.centered,
          );
      expect(again(), same(first));
      final other = again(size: const Size(200, 200));
      expect(other, isNot(same(first)));
      other.dispose();
    });
  });
}
