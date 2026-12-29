import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';
import 'package:tekton_core_example/data/demo_brands.dart';
import 'package:tekton_core_example/data/mock_sales.dart';
import 'package:tekton_core_example/screens/sections/ranking_section.dart';

final _cafe = 'Café torrado em grãos ${keepTogether('1 kg')}';
final _bread = 'Pão de queijo congelado ${keepTogether('400 g')}';
final _milk = 'Leite integral longa vida ${keepTogether('1 L')}';

Future<void> _pump(WidgetTester tester, {ThemeData? theme, double textScale = 1}) async {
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
      home: const Scaffold(body: SingleChildScrollView(child: RankingSection())),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

String _units(num value) => MockSales.formatUnits(value);

double _top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

void main() {
  test('should keep the week inside the month for the same products', () {
    expect(MockSales.week.map((e) => e.label), MockSales.month.map((e) => e.label));
    for (var i = 0; i < MockSales.week.length; i++) {
      expect(MockSales.week[i].value, lessThanOrEqualTo(MockSales.month[i].value));
    }
  });

  test('should never break a product name between the number and the unit', () {
    for (final entry in [...MockSales.week, ...MockSales.month]) {
      expect(entry.label, matches(RegExp('\\d$nbsp(kg|g|L|ml)\$')), reason: entry.label);
    }
  });

  testWidgets('should line the switch up with the section title', (tester) async {
    await _pump(tester);
    expect(
      tester.getTopLeft(find.text('Manter a ordem da lista')).dx,
      tester.getTopLeft(find.text('Ranking')).dx,
    );
  });

  testWidgets('should show the four best sellers and group the rest into Outros', (tester) async {
    await _pump(tester);

    expect(find.text('Mais vendidos do mês'), findsOneWidget);
    expect(find.text(_units(1240)), findsOneWidget);
    expect(find.text('Outros'), findsOneWidget);
    expect(find.text(_units(305 + 198 + 407 + 96)), findsOneWidget);
    expect(find.text('Mel de flores silvestres ${keepTogether('280 g')}'), findsNothing);
    expect(_top(tester, _milk), lessThan(_top(tester, _cafe)));
    expect(find.text('Toque num item da lista.'), findsOneWidget);
  });

  testWidgets('should tell which row was tapped', (tester) async {
    await _pump(tester);

    await _tap(tester, _bread);
    expect(find.text('Você escolheu $_bread: ${_units(968)}'), findsOneWidget);

    await _tap(tester, 'Outros');
    expect(find.text('Você escolheu Outros: ${_units(1006)}'), findsOneWidget);
  });

  testWidgets('should change the values with the period and forget the touched row', (tester) async {
    await _pump(tester);
    await _tap(tester, _bread);

    await _tap(tester, 'Esta semana');

    expect(find.text('Mais vendidos da semana'), findsOneWidget);
    expect(find.text(_units(318)), findsOneWidget);
    expect(find.text(_units(968)), findsNothing);
    expect(find.text(_units(131 + 64 + 42 + 23)), findsOneWidget);
    expect(find.text('Toque num item da lista.'), findsOneWidget);
  });

  testWidgets('should keep the catalog order when asked', (tester) async {
    await _pump(tester);

    await _tap(tester, 'Manter a ordem da lista');

    expect(_top(tester, _cafe), lessThan(_top(tester, _bread)));
    expect(_top(tester, _bread), lessThan(_top(tester, _milk)));
  });

  testWidgets('should draw in dark and with large text', (tester) async {
    for (final theme in [DemoBrand.pine.light, DemoBrand.ember.dark]) {
      for (final scale in [1.0, 2.0]) {
        await _pump(tester, theme: theme, textScale: scale);
        expect(find.byType(AppRankingBars), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '${theme.brightness} at text scale $scale');
      }
    }
  });
}
