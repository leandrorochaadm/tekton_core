import 'package:tekton_core_example/data/demo_brands.dart';
import 'package:tekton_core_example/data/mock_spending.dart';
import 'package:tekton_core_example/screens/sections/bar_chart_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/charts/app_bar_chart.dart' show BarChartPainter;
import 'package:tekton_core/tekton_core.dart';

Future<void> pumpSection(WidgetTester tester, {ThemeData? theme, double textScale = 1}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? DemoBrand.pine.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const Scaffold(body: SingleChildScrollView(child: BarChartSection())),
    ),
  );
  await tester.pumpAndSettle();
}

AppBarChart chartOf(WidgetTester tester) => tester.widget<AppBarChart>(find.byType(AppBarChart));

Future<void> tapBar(WidgetTester tester, int index) async {
  final paint = find.descendant(of: find.byType(AppBarChart), matching: find.byType(CustomPaint)).first;
  final painter = tester.widget<CustomPaint>(paint).painter! as BarChartPainter;
  await tester.ensureVisible(find.byType(AppBarChart));
  await tester.pumpAndSettle();
  final origin = tester.getTopLeft(find.byType(AppBarChart));
  await tester.tapAt(origin + Offset(painter.axes.xOf(index), painter.axes.plot.center.dy));
  await tester.pumpAndSettle();
}

Future<void> pickPeriod(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

String touchedText(int index) {
  final entry = MockSpending.lastSixMonths[index];
  return 'Você tocou em ${entry.label}: ${formatPrice(entry.value.round())}';
}

const String hint = 'Toque ou arraste o dedo no gráfico para ver os valores.';

void main() {
  test('should format the axis values in short reais', () {
    expect(MockSpending.compactPrice(0), keepTogether('R\$ 0'));
    expect(MockSpending.compactPrice(50000), keepTogether('R\$ 500'));
    expect(MockSpending.compactPrice(120000), keepTogether('R\$ 1,2 mil'));
  });

  testWidgets('should show the last six months with the current one highlighted', (tester) async {
    await pumpSection(tester);
    expect(find.text('Barras'), findsOneWidget);
    expect(chartOf(tester).entries, MockSpending.lastSixMonths);
    expect(chartOf(tester).highlightIndex, 5);
    expect(find.text(hint), findsOneWidget);
  });

  testWidgets('should swap the series when the period changes', (tester) async {
    await pumpSection(tester);
    await pickPeriod(tester, '12 meses');
    expect(chartOf(tester).entries, MockSpending.lastTwelveMonths);
    expect(chartOf(tester).highlightIndex, 11);
  });

  testWidgets('should tell what was touched and forget a month that is gone', (tester) async {
    await pumpSection(tester);
    await tapBar(tester, 1);
    expect(find.text(touchedText(1)), findsOneWidget);
    await tapBar(tester, 1);
    expect(find.text(hint), findsOneWidget);
    await pickPeriod(tester, '12 meses');
    await tapBar(tester, 10);
    await pickPeriod(tester, '6 meses');
    expect(find.text(hint), findsOneWidget);
  });

  testWidgets('should never name a month that was not touched after the period changes', (tester) async {
    await pumpSection(tester);
    await tapBar(tester, 1);
    await pickPeriod(tester, '12 meses');
    expect(find.text(hint), findsOneWidget);
    expect(find.textContaining('Você tocou em'), findsNothing);
    // The chart forgot the selection too: the same position selects again instead of clearing it.
    await tapBar(tester, 1);
    final entry = MockSpending.lastTwelveMonths[1];
    expect(find.text('Você tocou em ${entry.label}: ${formatPrice(entry.value.round())}'), findsOneWidget);
  });

  for (final (name, brand) in [('light', DemoBrand.pine.light), ('dark', DemoBrand.ember.dark)]) {
    testWidgets('should fit a large font in $name', (tester) async {
      await pumpSection(tester, theme: brand, textScale: 2);
      await pickPeriod(tester, '12 meses');
      await tapBar(tester, 11);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('should work in dark', (tester) async {
    await pumpSection(tester, theme: DemoBrand.ember.dark);
    expect(tester.takeException(), isNull);
  });
}
