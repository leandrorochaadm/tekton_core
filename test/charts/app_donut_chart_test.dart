import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/charts/app_donut_chart.dart';
import 'package:tekton_core/tekton_core.dart';

import 'chart_test_utils.dart';

const _entries = [
  AppChartEntry(label: 'Mercado', value: 500),
  AppChartEntry(label: 'Lazer', value: 300),
  AppChartEntry(label: 'Casa', value: 200),
];

final _ring = find.byWidgetPredicate((w) => w is CustomPaint && w.painter is DonutChartPainter);

DonutChartPainter painterOf(WidgetTester tester) => tester.widget<CustomPaint>(_ring).painter! as DonutChartPainter;

/// Global position of the middle of slice [index].
Offset sliceCenter(WidgetTester tester, int index) =>
    tester.getTopLeft(_ring) + painterOf(tester).pointOf(index, tester.getSize(_ring));

void main() {
  group('REQ-1152 entrance', () {
    testWidgets('should sweep the slices in and settle', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: _entries));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      final early = painterOf(tester);
      expect(early.sweepOf(2), lessThan(early.shareAt(2) * 6));
      expect(early.rotation(), isNot(0));
      expect(early.progressAt(0), greaterThan(early.progressAt(2)));
      await tester.pumpAndSettle();
      expect(painterOf(tester).progressAt(2), 1);
      expect(painterOf(tester).rotation(), closeTo(0, 0.0001));
    });

    testWidgets('should glide from the drawn shares to new ones', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: _entries));
      await tester.pumpAndSettle();
      const after = [AppChartEntry(label: 'Mercado', value: 100), AppChartEntry(label: 'Lazer', value: 900)];
      await pumpChart(tester, const AppDonutChart(entries: after));
      await tester.pump(const Duration(milliseconds: 200));
      final mid = painterOf(tester).shareAt(0);
      expect(mid, greaterThan(0.1));
      expect(mid, lessThan(0.5));
      await tester.pumpAndSettle();
      expect(painterOf(tester).shareAt(0), closeTo(0.1, 0.0001));
      expect(painterOf(tester).sweepOf(2), 0);
    });
  });

  group('REQ-1153 reduce motion', () {
    testWidgets('should stop the center count when turned on mid animation', (tester) async {
      // The same theme in both pumps: a new one would run the theme transition of the app.
      final theme = AppTheme.lightOf(TektonPalette.financialSober);
      await pumpChart(tester, const AppDonutChart(entries: _entries), theme: theme);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await pumpChart(tester, const AppDonutChart(entries: _entries), theme: theme, reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('1.000'), findsOneWidget);
    });

    testWidgets('should end the selection at once when turned on mid animation', (tester) async {
      // The same theme in both pumps: a new one would run the theme transition of the app.
      final theme = AppTheme.lightOf(TektonPalette.financialSober);
      await pumpChart(tester, const AppDonutChart(entries: _entries), theme: theme);
      await tester.pumpAndSettle();
      await tester.tapAt(sliceCenter(tester, 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.hasRunningAnimations, isTrue);
      await pumpChart(tester, const AppDonutChart(entries: _entries), theme: theme, reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('300'), findsNWidgets(2));
    });

    testWidgets('should draw the final state at once', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: _entries), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(painterOf(tester).progressAt(2), 1);
      expect(painterOf(tester).rotation(), 0);
      expect(find.text('1.000'), findsOneWidget);
    });

    testWidgets('should select without animation and still vibrate', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpChart(tester, const AppDonutChart(entries: _entries), reduceMotion: true);
      await tester.pump();
      await tester.tapAt(sliceCenter(tester, 1));
      await tester.pump();
      expect(haptics, ['HapticFeedbackType.selectionClick']);
      expect(tester.hasRunningAnimations, isFalse);
      expect(painterOf(tester).liftAt(1), 1);
      expect(find.text('300'), findsNWidgets(2));
    });
  });

  group('REQ-1150 theme of the app', () {
    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final brightness in Brightness.values) {
        testWidgets('should color the slices by order ($brightness)', (tester) async {
          await pumpChart(tester, const AppDonutChart(entries: _entries), palette: palette, brightness: brightness);
          await tester.pumpAndSettle();
          final theme = brightness == Brightness.dark ? AppTheme.darkOf(palette) : AppTheme.lightOf(palette);
          final colors = theme.colorScheme;
          expect(
            [for (var i = 0; i < 3; i++) painterOf(tester).colorOf(i)],
            [colors.primary, colors.secondary, colors.tertiary],
          );
        });
      }
    }

    testWidgets('should follow an app theme that is not the kit one', (tester) async {
      final theme = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)));
      await pumpChart(tester, const AppDonutChart(entries: _entries), theme: theme);
      await tester.pumpAndSettle();
      expect(painterOf(tester).colorOf(0), theme.colorScheme.primary);
    });

    testWidgets('should repeat the series of the AppChartTheme', (tester) async {
      const a = Color(0xFF6A1B9A), b = Color(0xFF2E7D32);
      final theme = ThemeData(
        extensions: const [
          AppChartTheme(series: [a, b]),
        ],
      );
      await pumpChart(tester, const AppDonutChart(entries: _entries), theme: theme);
      await tester.pumpAndSettle();
      expect([for (var i = 0; i < 3; i++) painterOf(tester).colorOf(i)], [a, b, a]);
    });

    testWidgets('should fall back to the scheme colors when the series list is empty', (tester) async {
      final theme = ThemeData(extensions: const [AppChartTheme(series: [])]);
      await pumpChart(tester, const AppDonutChart(entries: _entries), theme: theme);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(painterOf(tester).colorOf(0), theme.colorScheme.primary);
    });
  });

  group('REQ-1160 center and slices', () {
    testWidgets('should show the total by default, ignoring negative values', (tester) async {
      const entries = [..._entries, AppChartEntry(label: 'Estorno', value: -50)];
      await pumpChart(tester, const AppDonutChart(entries: entries));
      await tester.pumpAndSettle();
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('1.000'), findsOneWidget);
      expect(find.textContaining('Estorno'), findsNothing);
    });

    testWidgets('should pull the tapped slice out and show its value', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: _entries));
      await tester.pumpAndSettle();
      await tester.tapAt(sliceCenter(tester, 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.hasRunningAnimations, isTrue);
      expect(painterOf(tester).liftAt(1), greaterThan(0));
      await tester.pumpAndSettle();
      expect(painterOf(tester).liftAt(1), 1);
      // In the center and in the legend.
      expect(find.text('Lazer'), findsNWidgets(2));
      expect(find.text('300'), findsNWidgets(2));
      expect(find.text('Total'), findsNothing);
      final muted = painterOf(tester).colorOf(0);
      expect(muted.a, closeTo(AppOpacity.chartMuted, 0.01));
      expect(painterOf(tester).colorOf(1).a, 1);
    });

    testWidgets('should clear on a tap outside the ring', (tester) async {
      final selected = <int?>[];
      await pumpChart(tester, AppDonutChart(entries: _entries, onSelected: selected.add));
      await tester.pumpAndSettle();
      await tester.tapAt(sliceCenter(tester, 2));
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getTopLeft(_ring) + const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(selected, [2, null]);
      expect(find.text('Total'), findsOneWidget);
      expect(painterOf(tester).liftAt(2), closeTo(0, 0.0001));
    });

    testWidgets('should highlight the slice the app asks for', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: _entries, highlightIndex: 0));
      await tester.pumpAndSettle();
      expect(find.text('Mercado'), findsNWidgets(2));
      expect(painterOf(tester).liftAt(0), 1);
    });

    testWidgets('should replace the center with the app widget', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: _entries, center: Text('meu centro')));
      await tester.pumpAndSettle();
      expect(find.text('meu centro'), findsOneWidget);
      expect(find.text('Total'), findsNothing);
    });
  });

  group('REQ-1160 legend', () {
    TextStyle styleOf(WidgetTester tester, String text) => tester.widget<Text>(find.text(text).last).style!;

    testWidgets('should align the rows in columns, each a touch target', (tester) async {
      const entries = [AppChartEntry(label: 'Mercado', value: 950), AppChartEntry(label: 'Lazer', value: 50)];
      await pumpChart(tester, const AppDonutChart(entries: entries));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Mercado')).dx, tester.getTopLeft(find.text('Lazer')).dx);
      expect(tester.getTopRight(find.text('950')).dx, tester.getTopRight(find.text('50')).dx);
      expect(tester.getTopRight(find.text('95%').last).dx, tester.getTopRight(find.text('5%').last).dx);
      expect(tester.getTopLeft(find.text('Lazer')).dy, greaterThan(tester.getBottomLeft(find.text('Mercado')).dy));
      expect(tester.getSize(find.byType(PressScale).first).height, greaterThanOrEqualTo(AppSizes.touchTarget));
    });

    for (final palette in [TektonPalette.financialSober, altPalette]) {
      testWidgets(
          'should strengthen the highlighted row and mute the others (palette ${palette == altPalette ? 2 : 1})',
          (tester) async {
        final theme = AppTheme.lightOf(palette);
        await pumpChart(tester, const AppDonutChart(entries: _entries), theme: theme);
        await tester.pumpAndSettle();
        expect(styleOf(tester, 'Mercado').color, theme.colorScheme.onSurface);
        final rest = styleOf(tester, 'Mercado').fontWeight;
        await tester.tap(find.text('Lazer'));
        await tester.pumpAndSettle();
        expect(styleOf(tester, 'Lazer').color, theme.colorScheme.onSurface);
        final titles = Theme.of(tester.element(find.byType(AppDonutChart))).textTheme;
        expect(styleOf(tester, 'Lazer').fontWeight, titles.titleSmall!.fontWeight);
        expect(styleOf(tester, 'Lazer').fontWeight, isNot(rest));
        expect(styleOf(tester, 'Mercado').color, theme.colorScheme.onSurfaceVariant);
        expect(styleOf(tester, 'Mercado').fontWeight, rest);
      });
    }

    testWidgets('should put value and percentage under the label at large font', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: _entries), textScale: 2);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('500')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text('Mercado')).dy),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('REQ-1154 touch', () {
    testWidgets('should let the screen scroll when a vertical swipe starts on the ring', (tester) async {
      await pumpChart(
        tester,
        const Column(children: [AppDonutChart(entries: _entries), SizedBox(height: 2000)]),
      );
      await tester.pumpAndSettle();
      final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
      await tester.dragFrom(sliceCenter(tester, 0), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(scroll.position.pixels, greaterThan(0));
    });

    testWidgets('should vibrate once per new slice and report it', (tester) async {
      final haptics = recordHaptics(tester);
      final selected = <int?>[];
      await pumpChart(tester, AppDonutChart(entries: _entries, onSelected: selected.add));
      await tester.pumpAndSettle();
      await tester.tapAt(sliceCenter(tester, 0));
      await tester.pumpAndSettle();
      await tester.tapAt(sliceCenter(tester, 0));
      await tester.pumpAndSettle();
      expect(haptics, hasLength(1));
      expect(selected, [0, null]);
    });

    testWidgets('should follow the finger around the ring', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpChart(tester, const AppDonutChart(entries: _entries));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(sliceCenter(tester, 0));
      final next = [sliceCenter(tester, 1), sliceCenter(tester, 2)];
      for (final point in next) {
        await gesture.moveTo(point);
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(painterOf(tester).highlighted, 2);
      expect(haptics.length, greaterThanOrEqualTo(2));
    });

    testWidgets('should select from the legend, and clear on a second tap', (tester) async {
      final haptics = recordHaptics(tester);
      final selected = <int?>[];
      await pumpChart(tester, AppDonutChart(entries: _entries, onSelected: selected.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Casa'));
      await tester.pumpAndSettle();
      expect(painterOf(tester).highlighted, 2);
      // The center now shows the label too: the legend row is the last one.
      await tester.tap(find.text('Casa').last);
      await tester.pumpAndSettle();
      expect(selected, [2, null]);
      expect(haptics, ['HapticFeedbackType.selectionClick']);
    });

    testWidgets('should hide the legend when asked', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: _entries, showLegend: false));
      await tester.pumpAndSettle();
      expect(find.textContaining('%'), findsNothing);
    });
  });

  group('REQ-1151 value format', () {
    testWidgets('should format the center and the legend with the app function', (tester) async {
      await pumpChart(tester, AppDonutChart(entries: _entries, valueFormat: (v) => formatPrice(v.round())));
      await tester.pumpAndSettle();
      expect(find.text(formatPrice(1000)), findsOneWidget);
      expect(find.textContaining(formatPrice(500)), findsOneWidget);
    });
  });

  group('REQ-1156 empty', () {
    testWidgets('should show the empty text for an empty list and no positive value', (tester) async {
      for (final entries in [
        <AppChartEntry>[],
        const [AppChartEntry(label: 'a', value: -1)],
      ]) {
        await pumpChart(tester, AppDonutChart(entries: entries));
        await tester.pump();
        expect(find.text('Sem dados para mostrar'), findsOneWidget);
        expect(tester.getSize(find.byType(AppDonutChart)).height, AppSizes.chartDonut);
      }
    });

    testWidgets('should play the entrance when data arrives', (tester) async {
      await pumpChart(tester, const AppDonutChart(entries: []));
      await tester.pump();
      await pumpChart(tester, const AppDonutChart(entries: _entries));
      await tester.pump(const Duration(milliseconds: 100));
      expect(painterOf(tester).progressAt(0), lessThan(1));
      await tester.pumpAndSettle();
      expect(painterOf(tester).progressAt(0), 1);
    });
  });

  group('REQ-1157 screen reader', () {
    testWidgets('should read one summary', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpChart(tester, const AppDonutChart(entries: _entries, semanticLabel: 'Gastos'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Gastos. 3 itens. Maior valor: Mercado, 500'), findsOneWidget);
      handle.dispose();
    });
  });

  group('REQ-1159 large font', () {
    testWidgets('should draw everywhere without overflow, at 200% too', (tester) async {
      await expectChartEverywhere(tester, () => const AppDonutChart(entries: _entries, highlightIndex: 0));
    });
  });
}
