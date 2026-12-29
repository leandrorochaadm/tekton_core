import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';
import 'package:tekton_core_example/data/demo_brands.dart';
import 'package:tekton_core_example/data/mock_budget.dart';
import 'package:tekton_core_example/screens/sections/demo_section.dart';
import 'package:tekton_core_example/screens/sections/donut_chart_section.dart';

Future<void> _pump(WidgetTester tester, {ThemeData? theme, double textScale = 1}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? DemoBrand.pine.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const Scaffold(body: SingleChildScrollView(child: DonutChartSection())),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The legend row of a category: the last match, as the donut center names the highlighted slice above it.
Finder _legend(String label) => find.text(label).last;

String? _touchedText(WidgetTester tester) => tester.widget<TouchedLabel>(find.byType(TouchedLabel)).text;

void main() {
  test('should keep coherent mock data', () {
    for (final (month, total) in [(BudgetMonth.october, 500000), (BudgetMonth.november, 550000)]) {
      final entries = MockBudget.of(month);
      expect(entries.fold(0.0, (sum, e) => sum + e.value), total);
      final percents = [for (var i = 0; i < entries.length; i++) MockBudget.percentOf(entries, i)];
      expect(percents.fold(0, (sum, p) => sum + p), 100);
    }
  });

  testWidgets('should render the chart with the mock data', (tester) async {
    await _pump(tester);
    expect(tester.widget<AppDonutChart>(find.byType(AppDonutChart)).entries, MockBudget.october);
    expect(find.text(formatPrice(500000)), findsOneWidget);
    expect(find.text('Moradia'), findsOneWidget);
    expect(_touchedText(tester), isNull);
  });

  testWidgets('should update the label when a legend item is tapped, and follow the month', (tester) async {
    await _pump(tester);
    await _tap(tester, _legend('Mercado'));
    expect(_touchedText(tester), 'Mercado: ${formatPrice(125000)} (25%)');

    await _tap(tester, find.text('Novembro'));
    expect(tester.widget<AppDonutChart>(find.byType(AppDonutChart)).entries, MockBudget.november);
    expect(_touchedText(tester), 'Mercado: ${formatPrice(154000)} (28%)');

    await _tap(tester, _legend('Mercado'));
    expect(_touchedText(tester), isNull);
  });

  for (final (name, theme, scale) in [
    ('large text', DemoBrand.pine.light, 2.0),
    ('dark', DemoBrand.ember.dark, 1.0),
  ]) {
    testWidgets('should work without exceptions in $name', (tester) async {
      await _pump(tester, theme: theme, textScale: scale);
      await _tap(tester, _legend('Outros'));
      await _tap(tester, find.text('Novembro'));
      expect(_touchedText(tester), 'Outros: ${formatPrice(126500)} (23%)');
      expect(tester.takeException(), isNull);
    });
  }
}
