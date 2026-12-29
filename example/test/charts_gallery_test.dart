import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';
import 'package:tekton_core_example/app/demo_app.dart';
import 'package:tekton_core_example/app/demo_settings.dart';
import 'package:tekton_core_example/data/demo_brands.dart';
import 'package:tekton_core_example/screens/charts_gallery_screen.dart';

Future<DemoSettings> pumpDemo(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final settings = DemoSettings();
  addTearDown(settings.dispose);
  await tester.pumpWidget(DemoApp(settings: settings));
  await tester.pumpAndSettle();
  return settings;
}

/// The primary color the charts are reading right now.
Color chartPrimary(WidgetTester tester) => Theme.of(tester.element(find.byType(AppBarChart))).colorScheme.primary;

void main() {
  testWidgets('should show the four charts with the mocked data', (tester) async {
    await pumpDemo(tester);
    expect(find.text('Gráficos'), findsOneWidget);
    for (final type in [AppBarChart, AppLineChart, AppDonutChart, AppRankingBars]) {
      await tester.scrollUntilVisible(find.byType(type), 300);
      await tester.pumpAndSettle();
      expect(find.byType(type), findsOneWidget, reason: '$type');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('should repaint the charts with the brand picked', (tester) async {
    final settings = await pumpDemo(tester);
    await tester.scrollUntilVisible(find.byType(AppBarChart), 300);
    expect(chartPrimary(tester), DemoBrand.pine.light.colorScheme.primary);
    settings.brand = DemoBrand.indigo;
    await tester.pumpAndSettle();
    expect(chartPrimary(tester), DemoBrand.indigo.light.colorScheme.primary);
    settings.themeMode = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(chartPrimary(tester), DemoBrand.indigo.dark.colorScheme.primary);
  });

  testWidgets('should change the brand from the picker on screen', (tester) async {
    final settings = await pumpDemo(tester);
    await tester.tap(find.text('Brasa'));
    await tester.pumpAndSettle();
    expect(settings.brand, DemoBrand.ember);
  });

  testWidgets('should draw the charts at once with reduce motion on', (tester) async {
    final settings = await pumpDemo(tester);
    settings.reduceMotion = true;
    await tester.pump();
    expect(MediaQuery.disableAnimationsOf(tester.element(find.byType(AppBarChart))), isTrue);
    // Flipping the option runs Material animations of its own (the switch thumb), so let them end before
    // looking at the charts.
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );

    // New values on a chart already on screen: no glide to them.
    final picker =
        tester.widget(find.byWidgetPredicate((w) => w is ChoicePicker && w is! ChoicePicker<DemoBrand>).first);
    // The period enum is private to its section, hence the dynamic call.
    final dynamic period = picker;
    period.onChanged(period.options.last);
    await tester.pump();
    expect(tester.widget<AppBarChart>(find.byType(AppBarChart)).entries, hasLength(12));
    expect(tester.hasRunningAnimations, isFalse, reason: 'AppBarChart');
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );

    // Charts built from now on: no entrance and no pulse.
    for (final type in [AppLineChart, AppDonutChart, AppRankingBars]) {
      await tester.scrollUntilVisible(find.byType(type), 300);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse, reason: '$type');
    }
  });

  testWidgets('should name the app in Portuguese', (tester) async {
    await pumpDemo(tester);
    expect(tester.widget<Title>(find.byType(Title)).title, 'Galeria de gráficos');
  });

  testWidgets('should tell the screens the 480 px column width on a wide view', (tester) async {
    tester.view.physicalSize = const Size(1280, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = DemoSettings();
    addTearDown(settings.dispose);
    await tester.pumpWidget(DemoApp(settings: settings, frameEnabled: true));
    await tester.pumpAndSettle();

    Size size() => MediaQuery.sizeOf(tester.element(find.byType(ChartsGalleryScreen)));
    expect(size().width, AppSizes.appMaxWidth);
    expect(AppSizes.appMaxWidth, 480);
    settings.reduceMotion = true;
    await tester.pumpAndSettle();
    expect(size().width, 480);
    expect(MediaQuery.disableAnimationsOf(tester.element(find.byType(ChartsGalleryScreen))), isTrue);
  });

  test('should build each brand theme only once', () {
    for (final brand in DemoBrand.values) {
      expect(identical(brand.light, brand.light), isTrue);
      expect(identical(brand.dark, brand.dark), isTrue);
    }
  });

  testWidgets('should line the options up with the titles of the settings card', (tester) async {
    await pumpDemo(tester);
    final left = tester.getTopLeft(find.text('Marca')).dx;
    expect(tester.getTopLeft(find.text('Reduzir movimento')).dx, left);
    final option = find.descendant(of: find.byKey(const ValueKey(ThemeMode.light)), matching: find.byType(AppIconView));
    expect(tester.getTopLeft(option).dx, left);
  });

  testWidgets('should not overflow with a large font, in every brand', (tester) async {
    final settings = await pumpDemo(tester, textScale: 2);
    for (final brand in DemoBrand.values) {
      settings.brand = brand;
      await tester.pumpAndSettle();
      for (final type in [AppLineChart, AppRankingBars]) {
        await tester.scrollUntilVisible(find.byType(type), 300);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: brand.label);
      await tester.scrollUntilVisible(find.text('Marca'), -300);
      await tester.pumpAndSettle();
    }
  });
}
