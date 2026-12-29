import 'package:tekton_core_example/data/demo_brands.dart';
import 'package:tekton_core_example/data/mock_weight.dart';
import 'package:tekton_core_example/screens/sections/line_chart_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

Future<void> pumpSection(WidgetTester tester, {ThemeData? theme, double textScale = 1}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? DemoBrand.pine.light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: const Scaffold(body: SingleChildScrollView(child: LineChartSection())),
    ),
  );
  await tester.pumpAndSettle();
}

AppLineChart chartOf(WidgetTester tester) => tester.widget(find.byType(AppLineChart));

/// Touches the newest point, at the right edge of the chart.
Future<void> touchLast(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(AppLineChart));
  await tester.pumpAndSettle();
  await tester.tapAt(tester.getRect(find.byType(AppLineChart)).centerRight - const Offset(1, 0));
  await tester.pumpAndSettle();
}

void main() {
  group('MockWeight', () {
    test('should run from 82,4 to 79,8 kg, the week being the end of the month', () {
      final month = MockWeight.entries(WeightRange.month);
      expect(month, hasLength(30));
      expect([month.first.label, month.last.label], ['1/11', '30/11']);
      expect([month.first.value, month.last.value], [82.4, 79.8]);
      expect(MockWeight.entries(WeightRange.week), month.sublist(23));
      expect(MockWeight.format(month.first.value), keepTogether('82,4 kg'));
    });

    test('should label the axis with exactly one decimal', () {
      expect(MockWeight.formatAxis(80), keepTogether('80,0 kg'));
      expect(MockWeight.formatAxis(80.4), keepTogether('80,4 kg'));
    });
  });

  group('LineChartSection', () {
    testWidgets('should draw the 30 days and swap to the last 7', (tester) async {
      await pumpSection(tester);
      expect(find.text('Linha'), findsOneWidget);
      expect(chartOf(tester).entries, MockWeight.entries(WeightRange.month));
      expect(chartOf(tester).startAtZero, isFalse);
      expect(chartOf(tester).axisFormat!(80), keepTogether('80,0 kg'));
      expect(find.text('Peso por dia'), findsOneWidget);
      expect(find.text('O eixo não começa no zero.'), findsOneWidget);
      await tester.ensureVisible(find.text('7 dias'));
      await tester.tap(find.text('7 dias'));
      await tester.pumpAndSettle();
      expect(chartOf(tester).entries, MockWeight.entries(WeightRange.week));
    });

    testWidgets('should tell the touched day and forget it when the period changes', (tester) async {
      await pumpSection(tester);
      await touchLast(tester);
      final label = 'Dia 30/11: ${MockWeight.format(79.8)}';
      expect(find.text(label), findsOneWidget);
      await tester.ensureVisible(find.text('7 dias'));
      await tester.tap(find.text('7 dias'));
      await tester.pumpAndSettle();
      expect(find.text(label), findsNothing);
    });

    testWidgets('should fit at 200% and in dark', (tester) async {
      await pumpSection(tester, theme: DemoBrand.ember.dark, textScale: 2);
      await touchLast(tester);
      expect(find.text('Dia 30/11: ${MockWeight.format(79.8)}'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
