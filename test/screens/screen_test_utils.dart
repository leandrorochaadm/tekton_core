import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

/// A brand far from [TektonPalette.financialSober] (burnt orange), to catch hard coded colors.
const TektonPalette altPalette = TektonPalette(
  light: TektonColors(
    primary: Color(0xFFB34700),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF14532D),
    onAccent: Color(0xFFFFFFFF),
    background: Color(0xFFFFF7F2),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF2B1300),
    textMuted: Color(0xFF7A5C4A),
    border: Color(0xFFA68371),
    error: Color(0xFFB3261E),
    success: Color(0xFF1E6B3A),
  ),
  dark: TektonColors(
    primary: Color(0xFFFF9E5E),
    onPrimary: Color(0xFF2B1300),
    accent: Color(0xFF2F8F5B),
    onAccent: Color(0xFF06140C),
    background: Color(0xFF1A0E07),
    surface: Color(0xFF2A1A10),
    text: Color(0xFFFFF1E8),
    textMuted: Color(0xFFC4A390),
    border: Color(0xFF8C6A56),
    error: Color(0xFFFF8A80),
    success: Color(0xFF5CC98A),
  ),
);

/// Pumps a ready-made [screen] (it brings its own `Scaffold`) in a phone-sized view.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  TektonPalette palette = TektonPalette.financialSober,
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightOf(palette),
      darkTheme: AppTheme.darkOf(palette),
      themeMode:
          brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: app!,
      ),
      home: screen,
    ),
  );
}

/// Renders [build] with both palettes, in light and dark, at text scale 1.0 and 2.0, and expects
/// no exception (overflow included) in any of them.
Future<void> expectScreenEverywhere(
  WidgetTester tester,
  Widget Function() build,
) async {
  for (final palette in [TektonPalette.financialSober, altPalette]) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        await pumpScreen(
          tester,
          build(),
          palette: palette,
          brightness: brightness,
          textScale: scale,
        );
        await tester.pump(const Duration(seconds: 1));
        final name = palette == altPalette ? 'altPalette' : 'financialSober';
        expect(
          tester.takeException(),
          isNull,
          reason: '$name, $brightness at text scale $scale',
        );
      }
    }
  }
}

/// Expects the first [AppButton] on screen to be painted with the `primary` of [palette].
///
/// Does not pump: mount the screen with [pumpScreen] using the same palette and brightness first.
void expectPrimaryFromTheme(
  WidgetTester tester,
  TektonPalette palette,
  Brightness brightness,
) {
  final button = tester.widget<TextButton>(
    find
        .descendant(
          of: find.byType(AppButton),
          matching: find.byType(TextButton),
        )
        .first,
  );
  final theme = brightness == Brightness.dark
      ? AppTheme.darkOf(palette)
      : AppTheme.lightOf(palette);
  expect(
    button.style!.backgroundColor!.resolve({}),
    theme.colorScheme.primary,
  );
}
