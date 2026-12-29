import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/charts/app_line_chart.dart';
import 'package:tekton_core/src/charts/chart_tooltip.dart';
import 'package:tekton_core/tekton_core.dart';

import 'chart_test_utils.dart';

LineChartPainter painterOf(WidgetTester tester) => tester
    .widget<CustomPaint>(find.descendant(of: find.byType(AppLineChart), matching: find.byType(CustomPaint)).first)
    .painter! as LineChartPainter;

/// Global position of point [index] (at half the plot height).
Offset pointAt(WidgetTester tester, int index) {
  final painter = painterOf(tester);
  final origin = tester.getTopLeft(find.byType(AppLineChart));
  return origin + Offset(painter.axes.xOf(index), painter.axes.plot.center.dy);
}

void main() {
  group('REQ-1152 entrance', () {
    testWidgets('should draw the line, then pop the marker and pulse, then stop', (tester) async {
      const motion = AppMotion();
      await pumpChart(tester, const AppLineChart(entries: sampleEntries));
      await tester.pump(motion.slow * 0.25);
      expect(painterOf(tester).revealed, inExclusiveRange(0, 1));
      expect(painterOf(tester).markerIndex, isNull);
      // The line takes twice the slow duration; then the marker pops while the pulse starts.
      await tester.pump(motion.slow * 2);
      await tester.pump(motion.pressBack);
      expect(painterOf(tester).revealed, 1);
      expect(painterOf(tester).markerIndex, 5);
      expect(painterOf(tester).pulsing, isTrue);
      await tester.pumpAndSettle();
      expect(painterOf(tester).pulsing, isFalse);
      expect(painterOf(tester).markerScale, 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should mark the highlighted point instead of the last one', (tester) async {
      await pumpChart(tester, const AppLineChart(entries: sampleEntries, highlightIndex: 2));
      await tester.pumpAndSettle();
      expect(painterOf(tester).markerIndex, 2);
    });

    testWidgets('should glide from the drawn values to new ones without drawing again', (tester) async {
      const before = [AppChartEntry(label: 'a', value: 2), AppChartEntry(label: 'b', value: 4)];
      const after = [AppChartEntry(label: 'a', value: 6), AppChartEntry(label: 'b', value: 1)];
      await pumpChart(tester, const AppLineChart(entries: before));
      await tester.pumpAndSettle();
      await pumpChart(tester, const AppLineChart(entries: after));
      await tester.pump(const Duration(milliseconds: 200));
      expect(painterOf(tester).revealed, 1);
      expect(painterOf(tester).valueAt(0), inExclusiveRange(2, 6));
      await tester.pumpAndSettle();
      expect(painterOf(tester).valueAt(0), 6);
    });

    testWidgets('should draw again when the number of points changes', (tester) async {
      await pumpChart(tester, const AppLineChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      await pumpChart(tester, AppLineChart(entries: sampleEntries.sublist(0, 3)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(painterOf(tester).revealed, lessThan(1));
      await tester.pumpAndSettle();
      expect(painterOf(tester).markerIndex, 2);
    });

    testWidgets('should draw only the marker for a single point', (tester) async {
      await pumpChart(tester, const AppLineChart(entries: [AppChartEntry(label: 'a', value: 3)]));
      await tester.pumpAndSettle();
      expect(painterOf(tester).markerIndex, 0);
      expect(tester.takeException(), isNull);
    });
  });

  group('REQ-1152 monotone curve', () {
    test('should never leave the range of the two points it joins', () {
      const points = [
        Offset(0, 100),
        Offset(10, 90),
        Offset(20, 0),
        Offset(30, 2),
        Offset(40, 2),
        Offset(50, 100),
        Offset(60, 98),
      ];
      final PathMetric metric = LineChartPainter.linePath(points).computeMetrics().single;
      for (var d = 0.0; d <= metric.length; d += 0.5) {
        final p = metric.getTangentForOffset(d)!.position;
        final i = (p.dx ~/ 10).clamp(0, points.length - 2);
        final a = points[i].dy, b = points[i + 1].dy;
        expect(p.dy, inInclusiveRange((a < b ? a : b) - 0.01, (a < b ? b : a) + 0.01), reason: 'x = ${p.dx}');
      }
    });
  });

  group('REQ-1153 reduce motion', () {
    testWidgets('should end the bubble pop at once when turned on mid animation', (tester) async {
      // The same theme in both pumps: a new one would run the theme transition of the app.
      final theme = AppTheme.lightOf(TektonPalette.financialSober);
      await pumpChart(tester, const AppLineChart(entries: sampleEntries), theme: theme);
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(find.byType(AppLineChart)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.hasRunningAnimations, isTrue);
      await pumpChart(tester, const AppLineChart(entries: sampleEntries), theme: theme, reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should draw the final state at once, with no pulse', (tester) async {
      await pumpChart(tester, const AppLineChart(entries: sampleEntries), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(painterOf(tester).revealed, 1);
      expect(painterOf(tester).markerIndex, 5);
      expect(painterOf(tester).markerScale, 1);
      expect(painterOf(tester).pulsing, isFalse);
    });

    testWidgets('should still vibrate on touch, without animating', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpChart(tester, const AppLineChart(entries: sampleEntries), reduceMotion: true);
      await tester.pump();
      await tester.tapAt(pointAt(tester, 1));
      await tester.pump();
      expect(haptics, ['HapticFeedbackType.selectionClick']);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('REQ-1150 theme of the app', () {
    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final brightness in Brightness.values) {
        testWidgets('should paint with the primary of the theme ($brightness)', (tester) async {
          await pumpChart(tester, const AppLineChart(entries: sampleEntries), palette: palette, brightness: brightness);
          await tester.pumpAndSettle();
          expect(painterOf(tester).lineColor, primaryOf(palette, brightness));
        });
      }
    }

    testWidgets('should follow an app theme that is not the kit one', (tester) async {
      final theme = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)));
      await pumpChart(tester, const AppLineChart(entries: sampleEntries), theme: theme);
      await tester.pumpAndSettle();
      expect(painterOf(tester).lineColor, theme.colorScheme.primary);
      expect(painterOf(tester).style.grid, theme.colorScheme.outlineVariant);
      expect(painterOf(tester).surface, theme.colorScheme.surface);
    });

    testWidgets('should use the AppChartTheme of the app when set', (tester) async {
      const accent = Color(0xFF6A1B9A);
      final theme = ThemeData(extensions: const [AppChartTheme(accent: accent)]);
      await pumpChart(tester, const AppLineChart(entries: sampleEntries), theme: theme);
      await tester.pumpAndSettle();
      expect(painterOf(tester).lineColor, accent);
    });
  });

  group('REQ-1154 touch', () {
    testWidgets('should show the tooltip, vibrate and report the touched point', (tester) async {
      final haptics = recordHaptics(tester);
      final selected = <int?>[];
      await pumpChart(tester, AppLineChart(entries: sampleEntries, onSelected: selected.add));
      await tester.pumpAndSettle();
      await tester.tapAt(pointAt(tester, 2));
      await tester.pumpAndSettle();
      expect(find.text('ago'), findsOneWidget);
      expect(find.text('4.120'), findsOneWidget);
      expect(painterOf(tester).markerIndex, 2);
      expect(haptics, hasLength(1));
      expect(selected, [2]);

      await tester.tapAt(pointAt(tester, 2));
      await tester.pumpAndSettle();
      expect(find.byType(ChartTooltip), findsNothing);
      expect(painterOf(tester).markerIndex, 5);
      expect(selected, [2, null]);
    });

    testWidgets('should walk the points while dragging, one vibration per point', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpChart(tester, const AppLineChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(pointAt(tester, 0));
      for (var i = 1; i <= 3; i++) {
        await gesture.moveTo(pointAt(tester, i));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(haptics, hasLength(4));
      expect(painterOf(tester).selected, 3);
    });

    testWidgets('should keep the tooltip inside the chart at the first point', (tester) async {
      await pumpChart(tester, const AppLineChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      await tester.tapAt(pointAt(tester, 0));
      await tester.pumpAndSettle();
      final chart = tester.getRect(find.byType(AppLineChart));
      final bubble = tester.getRect(
        find.descendant(of: find.byType(ChartTooltip), matching: find.byType(DecoratedBox)),
      );
      expect(bubble.left, greaterThanOrEqualTo(chart.left));
      expect(bubble.top, greaterThanOrEqualTo(chart.top));
      expect(bubble.right, lessThanOrEqualTo(chart.right));
    });
  });

  group('REQ-1156 empty', () {
    testWidgets('should show the empty text for an empty list and all zeros', (tester) async {
      await pumpChart(tester, const AppLineChart(entries: []));
      await tester.pump();
      expect(find.text('Sem dados para mostrar'), findsOneWidget);
      await pumpChart(tester, const AppLineChart(entries: [AppChartEntry(label: 'a', value: 0)]));
      await tester.pump();
      expect(find.text('Sem dados para mostrar'), findsOneWidget);
      expect(tester.getSize(find.byType(AppLineChart)).height, AppSizes.chartHeight);
    });

    testWidgets('should draw the line in when data arrives after the empty state', (tester) async {
      await pumpChart(tester, const AppLineChart(entries: []));
      await tester.pumpAndSettle();
      await pumpChart(tester, const AppLineChart(entries: sampleEntries));
      await tester.pump(const Duration(milliseconds: 100));
      expect(painterOf(tester).revealed, lessThan(1));
      await tester.pumpAndSettle();
      expect(painterOf(tester).revealed, 1);
    });
  });

  group('REQ-1158 axis away from zero', () {
    const weights = [
      AppChartEntry(label: '1/11', value: 82.4),
      AppChartEntry(label: '2/11', value: 81.1),
      AppChartEntry(label: '3/11', value: 79.8),
    ];

    testWidgets('should start at zero by default', (tester) async {
      await pumpChart(tester, const AppLineChart(entries: weights));
      await tester.pumpAndSettle();
      expect(painterOf(tester).axes.scale.min, 0);
      expect(find.text('O eixo não começa no zero.'), findsNothing);
    });

    testWidgets('should span only the values and say so with startAtZero false', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpChart(tester, const AppLineChart(entries: weights, startAtZero: false, semanticLabel: 'Peso'));
      await tester.pumpAndSettle();
      final axes = painterOf(tester).axes;
      expect(axes.scale.min, greaterThan(0));
      expect(axes.scale.min, lessThanOrEqualTo(79.8));
      expect(find.text('O eixo não começa no zero.'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('O eixo não começa no zero')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('should not show the notice when the values cross zero', (tester) async {
      await pumpChart(
        tester,
        const AppLineChart(
          entries: [AppChartEntry(label: 'a', value: -2), AppChartEntry(label: 'b', value: 3)],
          startAtZero: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('O eixo não começa no zero.'), findsNothing);
    });
  });

  group('REQ-1158 notice follows the computed axis', () {
    for (final values in [
      [0.5, 10.0],
      [1.0, 100.0],
      [-100.0, -1.0],
    ]) {
      testWidgets('should not show the notice when rounding brings zero into the axis ($values)', (tester) async {
        final handle = tester.ensureSemantics();
        final entries = [for (final v in values) AppChartEntry(label: '$v', value: v)];
        await pumpChart(tester, AppLineChart(entries: entries, startAtZero: false));
        await tester.pumpAndSettle();
        final scale = painterOf(tester).axes.scale;
        expect(scale.min <= 0 && scale.max >= 0, isTrue);
        expect(find.text('O eixo não começa no zero.'), findsNothing);
        expect(find.bySemanticsLabel(RegExp('O eixo não começa no zero')), findsNothing);
        handle.dispose();
      });
    }

    testWidgets('should keep the drawing at the given height, with the notice below it', (tester) async {
      const entries = [AppChartEntry(label: 'a', value: 82), AppChartEntry(label: 'b', value: 79)];
      await pumpChart(tester, const AppLineChart(entries: entries, startAtZero: false));
      await tester.pumpAndSettle();
      final drawing = tester.getRect(
        find.descendant(of: find.byType(AppLineChart), matching: find.byType(CustomPaint)).first,
      );
      expect(drawing.height, AppSizes.chartHeight);
      expect(tester.getTopLeft(find.text('O eixo não começa no zero.')).dy, greaterThan(drawing.bottom));
    });
  });

  group('REQ-1158 glide between value sets', () {
    testWidgets('should not paint the line above the plot while old values glide out', (tester) async {
      const before = [AppChartEntry(label: 'a', value: 82), AppChartEntry(label: 'b', value: 79)];
      const after = [AppChartEntry(label: 'a', value: 12), AppChartEntry(label: 'b', value: 9)];
      await pumpChart(tester, const AppLineChart(entries: before, startAtZero: false));
      await tester.pumpAndSettle();
      await pumpChart(tester, const AppLineChart(entries: after, startAtZero: false));
      await tester.pump(const Duration(milliseconds: 20));
      final painter = painterOf(tester);
      final plot = painter.axes.plot;
      // The old values are still far above the new axis.
      expect(painter.points.first.dy, lessThan(plot.top - AppSizes.chartStroke));

      final canvas = TestRecordingCanvas();
      painter.paint(canvas, Size(tester.getSize(find.byType(AppLineChart)).width, AppSizes.chartHeight));
      final clip = canvas.invocations
          .singleWhere((call) => call.invocation.memberName == #clipRect)
          .invocation
          .positionalArguments
          .first as Rect;
      expect(clip.top, plot.top - AppSizes.chartStroke);
      expect(clip.bottom, plot.bottom + AppSizes.chartStroke);
      await tester.pumpAndSettle();
    });
  });

  group('REQ-1157 screen reader', () {
    testWidgets('should read one summary', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpChart(tester, const AppLineChart(entries: sampleEntries, semanticLabel: 'Saldo por mês'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Saldo por mês. 6 itens. Maior valor: ago, 4.120'), findsOneWidget);
      handle.dispose();
    });
  });

  group('REQ-1159 labels', () {
    testWidgets('should draw everywhere without overflow, at 200% too', (tester) async {
      await expectChartEverywhere(tester, () => const AppLineChart(entries: sampleEntries));
    });

    testWidgets('should draw negative values and no area without errors', (tester) async {
      const entries = [AppChartEntry(label: 'a', value: -5), AppChartEntry(label: 'b', value: 8)];
      for (final showArea in [true, false]) {
        await pumpChart(tester, AppLineChart(entries: entries, showArea: showArea));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
