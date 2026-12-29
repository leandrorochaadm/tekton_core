import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screens/screen_test_utils.dart' show altPalette;

export '../motion/motion_test_utils.dart' show recordHaptics;
export '../screens/screen_test_utils.dart' show altPalette;

/// Six months of spending, the sample most tests draw.
const List<AppChartEntry> sampleEntries = [
  AppChartEntry(label: 'jun', value: 820),
  AppChartEntry(label: 'jul', value: 1430),
  AppChartEntry(label: 'ago', value: 4120),
  AppChartEntry(label: 'set', value: 2210),
  AppChartEntry(label: 'out', value: 1980),
  AppChartEntry(label: 'nov', value: 3412),
];

/// Pumps [chart] in a phone-sized screen, inside a padded column.
///
/// [theme] replaces the kit theme (an app with its own `ThemeData`); otherwise the kit theme of [palette].
Future<void> pumpChart(
  WidgetTester tester,
  Widget chart, {
  TektonPalette palette = TektonPalette.financialSober,
  Brightness brightness = Brightness.light,
  ThemeData? theme,
  double textScale = 1,
  bool reduceMotion = false,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.lightOf(palette),
      darkTheme: theme ?? AppTheme.darkOf(palette),
      themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: Directionality(textDirection: textDirection, child: app!),
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: chart,
        ),
      ),
    ),
  );
}

/// The primary color the chart should use under [palette] / [brightness].
Color primaryOf(TektonPalette palette, Brightness brightness) =>
    (brightness == Brightness.dark ? AppTheme.darkOf(palette) : AppTheme.lightOf(palette)).colorScheme.primary;

/// Draws [build] with both palettes, light and dark, at text scale 1 and 2, and expects no exception.
Future<void> expectChartEverywhere(WidgetTester tester, Widget Function() build) async {
  for (final palette in [TektonPalette.financialSober, altPalette]) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        await pumpChart(tester, build(), palette: palette, brightness: brightness, textScale: scale);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$brightness at text scale $scale');
      }
    }
  }
}
