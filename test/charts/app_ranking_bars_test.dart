import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/charts/app_ranking_bars.dart';
import 'package:tekton_core/tekton_core.dart';

import 'chart_test_utils.dart';

const _entries = [
  AppChartEntry(label: 'Transporte', value: 300),
  AppChartEntry(label: 'Alimentação fora de casa', value: 1200),
  AppChartEntry(label: 'Lazer', value: 100),
  AppChartEntry(label: 'Moradia e contas da casa', value: 900),
  AppChartEntry(label: 'Saúde', value: 200),
];

/// Painters of the rows, from top to bottom.
List<RankingBarPainter> painters(WidgetTester tester) => [
      for (final paint in tester.widgetList<CustomPaint>(
        find.descendant(of: find.byType(AppRankingBars), matching: find.byType(CustomPaint)),
      ))
        if (paint.painter case final RankingBarPainter painter) painter,
    ];

/// Whether the labels appear on screen from top to bottom in this order.
void expectOrder(WidgetTester tester, List<String> labels) {
  final tops = [for (final label in labels) tester.getTopLeft(find.text(label)).dy];
  expect(tops, [...tops]..sort(), reason: '$labels');
}

void main() {
  group('REQ-1161 ranking', () {
    testWidgets('should sort from the largest to the smallest by default', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries));
      await tester.pumpAndSettle();
      expectOrder(tester, ['Alimentação fora de casa', 'Moradia e contas da casa', 'Transporte', 'Saúde', 'Lazer']);
      expect(painters(tester).map((p) => p.share), [1, 0.75, 0.25, closeTo(1 / 6, 1e-9), closeTo(1 / 12, 1e-9)]);
    });

    testWidgets('should keep the order of the app with sort false', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries, sort: false));
      await tester.pumpAndSettle();
      expectOrder(tester, [for (final e in _entries) e.label]);
    });

    testWidgets('should group the rest into Outros with their sum', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries, maxItems: 3));
      await tester.pumpAndSettle();
      expectOrder(tester, ['Alimentação fora de casa', 'Moradia e contas da casa', 'Outros']);
      expect(find.text('600'), findsOneWidget);
      expect(find.text('Transporte'), findsNothing);
      expect(painters(tester), hasLength(3));
      expect(painters(tester).last.share, 0.5);
    });

    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final highlight in [null, 0, 2]) {
        testWidgets('should paint Outros neutral (palette ${palette == altPalette ? 2 : 1}, highlight $highlight)',
            (tester) async {
          final theme = AppTheme.lightOf(palette);
          await pumpChart(
            tester,
            AppRankingBars(entries: _entries, maxItems: 3, highlightIndex: highlight),
            theme: theme,
          );
          await tester.pumpAndSettle();
          final colors = theme.colorScheme;
          final fills = painters(tester).map((p) => p.fill).toList();
          expect(fills.last, colors.onSurfaceVariant.withValues(alpha: AppOpacity.chartMuted));
          final muted = painters(tester).first.fill.withValues(alpha: 1);
          expect(muted, colors.primary);
          expect(fills[0].a, highlight == null || highlight == 0 ? 1 : lessThan(1));
          expect(fills[1].a, highlight == null ? 1 : lessThan(1));
        });
      }
    }

    testWidgets('should keep the app order of the largest when grouping with sort false', (tester) async {
      await pumpChart(
        tester,
        const AppRankingBars(entries: _entries, sort: false, maxItems: 3, othersLabel: 'Demais'),
      );
      await tester.pumpAndSettle();
      expectOrder(tester, ['Alimentação fora de casa', 'Moradia e contas da casa', 'Demais']);
    });

    testWidgets('should not group when the entries fit', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries, maxItems: 5));
      await tester.pumpAndSettle();
      expect(find.text('Outros'), findsNothing);
      expect(painters(tester), hasLength(5));
    });

    testWidgets('should report the tapped entry and vibrate', (tester) async {
      final haptics = recordHaptics(tester);
      final tapped = <AppChartEntry>[];
      await pumpChart(tester, AppRankingBars(entries: _entries, maxItems: 3, onTap: tapped.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Moradia e contas da casa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Outros'));
      await tester.pumpAndSettle();
      expect(tapped, [_entries[3], const AppChartEntry(label: 'Outros', value: 600)]);
      expect(haptics, ['HapticFeedbackType.lightImpact', 'HapticFeedbackType.lightImpact']);
      expect(find.byType(PressScale), findsNWidgets(3));
      expect(tester.getSize(find.byType(PressScale).first).height, greaterThanOrEqualTo(AppSizes.touchTarget));
    });

    testWidgets('should not be pressable without onTap', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries));
      await tester.pumpAndSettle();
      expect(find.byType(PressScale), findsNothing);
    });
  });

  group('REQ-1152 entrance', () {
    testWidgets('should fill the bars and count the values with motion', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      expect(find.text('1.200'), findsNothing);
      await tester.pumpAndSettle();
      expect(painters(tester).first.share, 1);
      expect(find.text('1.200'), findsOneWidget);
    });

    testWidgets('should stagger the fills (the first one ahead of the last one)', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries));
      await tester.pump(const Duration(milliseconds: 100));
      final bars = painters(tester);
      expect(bars.first.share / 1, greaterThan(bars.last.share * 12));
    });

    testWidgets('should glide from the drawn share to a new one', (tester) async {
      const before = [AppChartEntry(label: 'a', value: 10), AppChartEntry(label: 'b', value: 2)];
      const after = [AppChartEntry(label: 'a', value: 10), AppChartEntry(label: 'b', value: 8)];
      await pumpChart(tester, const AppRankingBars(entries: before));
      await tester.pumpAndSettle();
      await pumpChart(tester, const AppRankingBars(entries: after));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(painters(tester).last.share, inExclusiveRange(0.2, 0.8));
      await tester.pumpAndSettle();
      expect(painters(tester).last.share, closeTo(0.8, 1e-9));
      expect(find.text('8'), findsOneWidget);
    });
  });

  group('REQ-1153 reduce motion', () {
    testWidgets('should stop the row counts when turned on mid animation', (tester) async {
      // The same theme in both pumps: a new one would run the theme transition of the app.
      final theme = AppTheme.lightOf(TektonPalette.financialSober);
      await pumpChart(tester, const AppRankingBars(entries: _entries), theme: theme);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await pumpChart(tester, const AppRankingBars(entries: _entries), theme: theme, reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('1.200'), findsOneWidget);
    });

    testWidgets('should show the final state at once', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(painters(tester).first.share, 1);
      expect(find.text('1.200'), findsOneWidget);
    });

    testWidgets('should still vibrate on tap', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpChart(tester, AppRankingBars(entries: _entries, onTap: (_) {}), reduceMotion: true);
      await tester.pump();
      await tester.tap(find.text('Lazer'));
      await tester.pump();
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('REQ-1150 theme of the app', () {
    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final brightness in Brightness.values) {
        testWidgets('should fill with the primary of the theme ($brightness)', (tester) async {
          await pumpChart(tester, const AppRankingBars(entries: _entries), palette: palette, brightness: brightness);
          await tester.pumpAndSettle();
          expect(painters(tester).map((p) => p.fill).toSet(), {primaryOf(palette, brightness)});
        });
      }
    }

    testWidgets('should follow an app theme that is not the kit one', (tester) async {
      final theme = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)));
      await pumpChart(tester, const AppRankingBars(entries: _entries), theme: theme);
      await tester.pumpAndSettle();
      expect(painters(tester).first.fill, theme.colorScheme.primary);
      expect(painters(tester).first.track, theme.colorScheme.surfaceContainerHighest);
    });

    testWidgets('should use the AppChartTheme accent and mute the other rows', (tester) async {
      const accent = Color(0xFF6A1B9A);
      final theme = ThemeData(extensions: const [AppChartTheme(accent: accent, mutedOpacity: 0.5)]);
      await pumpChart(tester, const AppRankingBars(entries: _entries, highlightIndex: 1), theme: theme);
      await tester.pumpAndSettle();
      expect(painters(tester)[1].fill, accent);
      expect(painters(tester)[0].fill, accent.withValues(alpha: 0.5));
    });

    testWidgets('should ignore a highlightIndex past the rows (REQ-1155)', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries, highlightIndex: 9));
      await tester.pumpAndSettle();
      final primary = primaryOf(TektonPalette.financialSober, Brightness.light);
      expect(painters(tester).map((p) => p.fill).toSet(), {primary});
    });
  });

  group('REQ-1151 value format', () {
    testWidgets('should format every row with the app function', (tester) async {
      await pumpChart(tester, AppRankingBars(entries: _entries, valueFormat: (v) => formatPrice(v.round())));
      await tester.pumpAndSettle();
      expect(find.text(formatPrice(1200)), findsOneWidget);
      expect(find.text(formatPrice(100)), findsOneWidget);
    });
  });

  group('REQ-1156 empty', () {
    testWidgets('should show the empty text for an empty list and all zeros', (tester) async {
      for (final entries in [
        <AppChartEntry>[],
        const [AppChartEntry(label: 'a', value: 0)],
      ]) {
        await pumpChart(tester, AppRankingBars(entries: entries));
        await tester.pump();
        expect(tester.getSize(find.byType(AppRankingBars)).height, AppSizes.illustration);
        await pumpChart(tester, AppRankingBars(entries: entries), textScale: 2);
        await tester.pump();
        expect(find.text('Sem dados para mostrar'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('REQ-1157 screen reader', () {
    testWidgets('should read the summary and each row', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpChart(
        tester,
        AppRankingBars(entries: _entries, semanticLabel: 'Gasto por categoria', onTap: (_) {}),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Gasto por categoria. 5 itens. Maior valor: Alimentação fora de casa, 1.200'),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Lazer, 100')),
        isSemantics(label: 'Lazer, 100', isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });
  });

  group('REQ-1159 large text', () {
    testWidgets('should draw everywhere without overflow with long labels', (tester) async {
      await expectChartEverywhere(tester, () => AppRankingBars(entries: _entries, onTap: (_) {}));
    });

    testWidgets('should stack the value under the label at 200%', (tester) async {
      await pumpChart(tester, const AppRankingBars(entries: _entries), textScale: 2);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('1.200')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text('Alimentação fora de casa')).dy),
      );
    });
  });
}
