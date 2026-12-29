import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/charts/app_bar_chart.dart';
import 'package:tekton_core/src/charts/chart_tooltip.dart';
import 'package:tekton_core/tekton_core.dart';

import 'chart_test_utils.dart';

BarChartPainter painterOf(WidgetTester tester) => tester
    .widget<CustomPaint>(find.descendant(of: find.byType(AppBarChart), matching: find.byType(CustomPaint)).first)
    .painter! as BarChartPainter;

/// Global position of the center of bar [index].
Offset barCenter(WidgetTester tester, int index) {
  final painter = painterOf(tester);
  final origin = tester.getTopLeft(find.byType(AppBarChart));
  return origin + Offset(painter.axes.xOf(index), painter.axes.plot.center.dy);
}

void main() {
  group('REQ-1152 entrance', () {
    testWidgets('should grow the bars with motion and settle on the values', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      final early = painterOf(tester).valueAt(2);
      expect(early, lessThan(4120));
      await tester.pumpAndSettle();
      expect(painterOf(tester).valueAt(2), 4120);
    });

    testWidgets('should stagger the bars (the first one grows ahead of the last one)', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries));
      await tester.pump(const AppMotion().staggerInterval * 1.5);
      final painter = painterOf(tester);
      expect(painter.valueAt(0) / 820, greaterThan(painter.valueAt(5) / 3412));
    });

    testWidgets('should glide from the drawn values to new ones', (tester) async {
      const before = [AppChartEntry(label: 'a', value: 2), AppChartEntry(label: 'b', value: 4)];
      const after = [AppChartEntry(label: 'a', value: 6), AppChartEntry(label: 'b', value: 1)];
      await pumpChart(tester, const AppBarChart(entries: before));
      await tester.pumpAndSettle();
      await pumpChart(tester, const AppBarChart(entries: after));
      await tester.pump(const Duration(milliseconds: 200));
      final mid = painterOf(tester).valueAt(0);
      expect(mid, greaterThan(2));
      expect(mid, lessThan(6));
      await tester.pumpAndSettle();
      expect(painterOf(tester).valueAt(0), 6);
    });
  });

  group('REQ-1153 reduce motion', () {
    testWidgets('should end the bubble pop at once when turned on mid animation', (tester) async {
      // The same theme in both pumps: a new one would run the theme transition of the app.
      final theme = AppTheme.lightOf(TektonPalette.financialSober);
      await pumpChart(tester, const AppBarChart(entries: sampleEntries), theme: theme);
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(find.byType(AppBarChart)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.hasRunningAnimations, isTrue);
      await pumpChart(tester, const AppBarChart(entries: sampleEntries), theme: theme, reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should draw the final state at once', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(painterOf(tester).valueAt(2), 4120);
    });

    testWidgets('should still vibrate on touch', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpChart(tester, const AppBarChart(entries: sampleEntries), reduceMotion: true);
      await tester.pump();
      await tester.tapAt(barCenter(tester, 1));
      await tester.pump();
      expect(haptics, ['HapticFeedbackType.selectionClick']);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('REQ-1150 theme of the app', () {
    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final brightness in Brightness.values) {
        testWidgets('should paint with the primary of the theme ($brightness)', (tester) async {
          await pumpChart(tester, const AppBarChart(entries: sampleEntries), palette: palette, brightness: brightness);
          await tester.pumpAndSettle();
          expect(painterOf(tester).colorOf(0), primaryOf(palette, brightness));
        });
      }
    }

    testWidgets('should follow an app theme that is not the kit one', (tester) async {
      final theme = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)));
      await pumpChart(tester, const AppBarChart(entries: sampleEntries), theme: theme);
      await tester.pumpAndSettle();
      expect(painterOf(tester).colorOf(0), theme.colorScheme.primary);
      expect(painterOf(tester).style.grid, theme.colorScheme.outlineVariant);
    });

    testWidgets('should use the AppChartTheme of the app when set', (tester) async {
      const accent = Color(0xFF6A1B9A);
      final theme = ThemeData(extensions: const [AppChartTheme(accent: accent, mutedOpacity: 0.5)]);
      await pumpChart(tester, const AppBarChart(entries: sampleEntries, highlightIndex: 0), theme: theme);
      await tester.pumpAndSettle();
      expect(painterOf(tester).colorOf(0), accent);
      expect(painterOf(tester).colorOf(1), accent.withValues(alpha: 0.5));
    });
  });

  group('REQ-1155 one highlight', () {
    testWidgets('should mute the other bars while one is highlighted', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries, highlightIndex: 5));
      await tester.pumpAndSettle();
      final primary = primaryOf(TektonPalette.financialSober, Brightness.light);
      expect(painterOf(tester).colorOf(5), primary);
      expect(painterOf(tester).colorOf(0), primary.withValues(alpha: AppOpacity.chartMuted));
    });
  });

  group('REQ-1155 highlight out of range', () {
    testWidgets('should paint every bar in the accent when highlightIndex is past the list', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries, highlightIndex: 9));
      await tester.pumpAndSettle();
      final primary = primaryOf(TektonPalette.financialSober, Brightness.light);
      expect(painterOf(tester).colorOf(0), primary);
      expect(painterOf(tester).colorOf(5), primary);
    });
  });

  group('REQ-1154 touch', () {
    testWidgets('should show the tooltip, vibrate and report the touched bar', (tester) async {
      final haptics = recordHaptics(tester);
      final selected = <int?>[];
      await pumpChart(tester, AppBarChart(entries: sampleEntries, onSelected: selected.add));
      await tester.pumpAndSettle();
      await tester.tapAt(barCenter(tester, 2));
      await tester.pumpAndSettle();
      expect(find.text('ago'), findsWidgets);
      expect(find.text('4.120'), findsOneWidget);
      expect(haptics, hasLength(1));
      expect(selected, [2]);

      await tester.tapAt(barCenter(tester, 2));
      await tester.pumpAndSettle();
      expect(find.byType(ChartTooltip), findsNothing);
      expect(selected, [2, null]);
    });

    testWidgets('should walk the highlight while dragging, one vibration per bar', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpChart(tester, const AppBarChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(barCenter(tester, 0));
      for (var i = 1; i <= 3; i++) {
        await gesture.moveTo(barCenter(tester, i));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(haptics, hasLength(4));
      expect(painterOf(tester).selected, 3);
    });

    testWidgets('should keep the tooltip inside the chart at the edge', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      await tester.tapAt(barCenter(tester, 0));
      await tester.pumpAndSettle();
      final chart = tester.getRect(find.byType(AppBarChart));
      final bubble = tester.getRect(find.byType(DecoratedBox).last);
      expect(bubble.left, greaterThanOrEqualTo(chart.left));
      expect(bubble.top, greaterThanOrEqualTo(chart.top));
    });

    testWidgets('should pop the tooltip in with motion', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      await tester.tapAt(barCenter(tester, 3));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.hasRunningAnimations, isTrue);
    });
  });

  group('REQ-1154 tooltip', () {
    Finder bubble() => find.descendant(of: find.byType(ChartTooltip), matching: find.byType(DecoratedBox));
    double popScale(WidgetTester tester) => tester
        .widget<Transform>(find.descendant(of: find.byType(ChartTooltip), matching: find.byType(Transform)).first)
        .transform
        .entry(0, 0);

    testWidgets('should pop the bubble in with the spring by default', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      await tester.tapAt(barCenter(tester, 3));
      await tester.pump(const Duration(milliseconds: 16));
      expect(popScale(tester), lessThan(1));
      await tester.pumpAndSettle();
      expect(popScale(tester), 1);
    });

    testWidgets('should show the bubble at its size at once under reduce motion', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries), reduceMotion: true);
      await tester.pump();
      await tester.tapAt(barCenter(tester, 3));
      await tester.pump();
      expect(popScale(tester), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should keep the bubble inside the chart on the tallest and the last bar', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      final chart = tester.getRect(find.byType(AppBarChart));
      for (final index in [2, 5]) {
        await tester.tapAt(barCenter(tester, index));
        await tester.pumpAndSettle();
        final rect = tester.getRect(bubble());
        expect(rect.top, greaterThanOrEqualTo(chart.top), reason: 'bar $index');
        expect(rect.right, lessThanOrEqualTo(chart.right), reason: 'bar $index');
        expect(rect.bottom, lessThanOrEqualTo(chart.bottom), reason: 'bar $index');
        await tester.tapAt(barCenter(tester, index));
        await tester.pumpAndSettle();
      }
    });

    /// Global rect of bar [index] at rest, at its widest possible width.
    Rect barRect(WidgetTester tester, int index, num value) {
      final axes = painterOf(tester).axes;
      final x = axes.xOf(index);
      const half = AppSizes.chartBarMaxWidth / 2;
      return Rect.fromLTRB(x - half, axes.yOf(value.toDouble()), x + half, axes.plot.bottom)
          .shift(tester.getTopLeft(find.byType(AppBarChart)));
    }

    Future<Rect> tapBar(WidgetTester tester, List<AppChartEntry> entries, int index) async {
      await pumpChart(tester, AppBarChart(entries: entries));
      await tester.pumpAndSettle();
      await tester.tapAt(barCenter(tester, index));
      await tester.pumpAndSettle();
      return tester.getRect(bubble());
    }

    void expectInside(WidgetTester tester, Rect rect) {
      final chart = tester.getRect(find.byType(AppBarChart));
      expect(rect.left, greaterThanOrEqualTo(chart.left));
      expect(rect.top, greaterThanOrEqualTo(chart.top));
      expect(rect.right, lessThanOrEqualTo(chart.right));
      expect(rect.bottom, lessThanOrEqualTo(chart.bottom));
    }

    testWidgets('should put the bubble to the right of the tallest bar when there is no room above', (tester) async {
      final rect = await tapBar(tester, sampleEntries, 2);
      final bar = barRect(tester, 2, sampleEntries[2].value);
      expect(rect.overlaps(bar), isFalse);
      expect(rect.left, greaterThan(bar.right));
      expectInside(tester, rect);
    });

    testWidgets('should put the bubble to the left of a tall last bar', (tester) async {
      const entries = [
        AppChartEntry(label: 'jun', value: 820),
        AppChartEntry(label: 'jul', value: 1430),
        AppChartEntry(label: 'ago', value: 2210),
        AppChartEntry(label: 'set', value: 4120),
      ];
      final rect = await tapBar(tester, entries, 3);
      final bar = barRect(tester, 3, entries[3].value);
      expect(rect.overlaps(bar), isFalse);
      expect(rect.right, lessThan(bar.left));
      expectInside(tester, rect);
    });

    testWidgets('should clear on a tap outside the bars', (tester) async {
      final selected = <int?>[];
      await pumpChart(tester, AppBarChart(entries: sampleEntries, onSelected: selected.add));
      await tester.pumpAndSettle();
      await tester.tapAt(barCenter(tester, 2));
      await tester.pumpAndSettle();
      final origin = tester.getTopLeft(find.byType(AppBarChart));
      await tester.tapAt(origin + Offset(1, painterOf(tester).axes.plot.center.dy));
      await tester.pumpAndSettle();
      expect(selected, [2, null]);
      expect(find.byType(ChartTooltip), findsNothing);
    });

    testWidgets('should not measure the labels again on a touch', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: sampleEntries));
      await tester.pumpAndSettle();
      final before = painterOf(tester).axes;
      await tester.tapAt(barCenter(tester, 1));
      await tester.pumpAndSettle();
      expect(painterOf(tester).axes, same(before));
    });

    testWidgets('should find the touched bar in RTL', (tester) async {
      final selected = <int?>[];
      await pumpChart(
        tester,
        AppBarChart(entries: sampleEntries, onSelected: selected.add),
        textDirection: TextDirection.rtl,
      );
      await tester.pumpAndSettle();
      await tester.tapAt(barCenter(tester, 1));
      await tester.pumpAndSettle();
      expect(selected, [1]);
      expect(tester.takeException(), isNull);
    });
  });

  group('REQ-1151 value format', () {
    testWidgets('should format the tooltip with the app function', (tester) async {
      await pumpChart(
        tester,
        AppBarChart(entries: sampleEntries, valueFormat: (v) => formatPrice(v.round())),
      );
      await tester.pumpAndSettle();
      await tester.tapAt(barCenter(tester, 2));
      await tester.pumpAndSettle();
      expect(find.text(formatPrice(4120)), findsOneWidget);
    });
  });

  group('REQ-1156 empty', () {
    testWidgets('should show the empty text for an empty list and all zeros', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: []));
      await tester.pump();
      expect(find.text('Sem dados para mostrar'), findsOneWidget);
      await pumpChart(tester, const AppBarChart(entries: [AppChartEntry(label: 'a', value: 0)]));
      await tester.pump();
      expect(find.text('Sem dados para mostrar'), findsOneWidget);
      expect(tester.getSize(find.byType(AppBarChart)).height, AppSizes.chartHeight);
    });
  });

  group('REQ-1156 empty motion', () {
    testWidgets('should breathe the empty icon by default', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: []));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(Breathe), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('should keep the empty icon still under reduce motion', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: []), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should grow past the chart height for a very large font instead of overflowing', (tester) async {
      await pumpChart(tester, const AppBarChart(entries: [], height: 80), textScale: 3);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(AppBarChart)).height, greaterThanOrEqualTo(80));
    });
  });

  group('REQ-1157 screen reader', () {
    testWidgets('should read one summary', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpChart(tester, const AppBarChart(entries: sampleEntries, semanticLabel: 'Gasto por mês'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Gasto por mês. 6 itens. Maior valor: ago, 4.120'), findsOneWidget);
      handle.dispose();
    });
  });

  group('REQ-1159 labels', () {
    testWidgets('should draw everywhere without overflow, at 200% too', (tester) async {
      await expectChartEverywhere(tester, () => const AppBarChart(entries: sampleEntries));
    });

    testWidgets('should thin the labels that do not fit, evenly back from the last', (tester) async {
      final many = [for (var i = 0; i < 30; i++) AppChartEntry(label: 'dia ${i + 1}', value: i + 1)];
      await pumpChart(tester, AppBarChart(entries: many), textScale: 2);
      await tester.pumpAndSettle();
      final shown = painterOf(tester).axes.shownLabels;
      expect(shown.last, 29);
      expect(shown.length, lessThan(30));
      expect({for (var i = 1; i < shown.length; i++) shown[i] - shown[i - 1]}, hasLength(1));
    });
  });
}
