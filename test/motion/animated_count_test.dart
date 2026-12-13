import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../components/component_test_utils.dart';
import '../screens/screen_test_utils.dart' show altPalette;
import 'motion_test_utils.dart';

void main() {
  String format(num n) => n is int ? 'R\$ $n' : 'd:$n';

  Widget count(num value) => AnimatedCount(value: value, format: format);

  int shownNumber(WidgetTester tester) {
    final text = tester.widget<Text>(find.byType(Text)).data!;
    return int.parse(text.replaceAll('R\$ ', ''));
  }

  testWidgets('should show the first value without animating', (
    tester,
  ) async {
    await pumpMotion(tester, count(10));
    expect(find.text('R\$ 10'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should tween from the previous value, staying an integer', (
    tester,
  ) async {
    await pumpMotion(tester, count(0));
    await pumpMotion(tester, count(100));
    await tester.pump(const Duration(milliseconds: 60));
    final mid = shownNumber(tester);
    expect(mid, greaterThan(0));
    expect(mid, lessThan(100));
    await tester.pumpAndSettle();
    expect(find.text('R\$ 100'), findsOneWidget);
  });

  testWidgets('should pass doubles to format for double values', (
    tester,
  ) async {
    await pumpMotion(tester, count(1.5));
    expect(find.text('d:1.5'), findsOneWidget);
  });

  testWidgets('should use tabular figures and keep the caller style', (
    tester,
  ) async {
    await pumpMotion(
      tester,
      AnimatedCount(
        value: 7,
        format: format,
        style: const TextStyle(fontSize: 30),
      ),
    );
    final style = tester.widget<Text>(find.byType(Text)).style!;
    expect(style.fontSize, 30);
    expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  testWidgets('should announce only the final value', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(tester, count(0));
    await pumpMotion(tester, count(50));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.bySemanticsLabel('R\$ 50'), findsOneWidget);
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('should jump to the final value under reduce motion', (
    tester,
  ) async {
    await pumpMotion(tester, count(0), reduceMotion: true);
    await pumpMotion(tester, count(100), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(find.text('R\$ 100'), findsOneWidget);
  });

  testWidgets('should follow the system font scale by default', (
    tester,
  ) async {
    await pumpMotion(tester, count(7));
    expect(tester.widget<Text>(find.byType(Text)).textScaler, isNull);
  });

  testWidgets('should pass the given textScaler to the text', (tester) async {
    const scaler = TextScaler.linear(1.5);
    await pumpMotion(
      tester,
      AnimatedCount(value: 7, format: format, textScaler: scaler),
    );
    expect(tester.widget<Text>(find.byType(Text)).textScaler, scaler);
  });

  group('from and onDone', () {
    Widget counter({num? from, num value = 30, VoidCallback? onDone}) =>
        AnimatedCount(
          value: value,
          from: from,
          onDone: onDone,
          format: format,
        );

    testWidgets('should count from the given start on first build', (
      tester,
    ) async {
      await pumpMotion(tester, counter(from: 0));
      expect(find.text('R\$ 0'), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 80));
      final mid = shownNumber(tester);
      expect(mid, greaterThan(0));
      expect(mid, lessThan(30));
      await tester.pumpAndSettle();
      expect(find.text('R\$ 30'), findsOneWidget);
    });

    testWidgets('should ignore from after the first build', (tester) async {
      await pumpMotion(tester, counter(from: 0));
      await tester.pumpAndSettle();
      await pumpMotion(tester, counter(from: 0, value: 40));
      await tester.pump(const Duration(milliseconds: 20));
      expect(shownNumber(tester), greaterThanOrEqualTo(30));
      await tester.pumpAndSettle();
      expect(find.text('R\$ 40'), findsOneWidget);
    });

    testWidgets('should call onDone once when the count ends', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      var done = 0;
      await pumpMotion(tester, counter(from: 0, onDone: () => done++));
      await tester.pump(const Duration(milliseconds: 80));
      expect(done, 0);
      await tester.pumpAndSettle();
      expect(done, 1);
      expect(find.text('R\$ 30'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(done, 1);

      await pumpMotion(tester, counter(value: 45, onDone: () => done++));
      await tester.pumpAndSettle();
      expect(done, 2);
      // The widget never vibrates itself: the app does it from onDone.
      expect(haptics, isEmpty);
    });

    testWidgets('should call onDone after one frame under reduce motion', (
      tester,
    ) async {
      var done = 0;
      await pumpMotion(
        tester,
        counter(from: 0, onDone: () => done++),
        reduceMotion: true,
      );
      expect(find.text('R\$ 30'), findsOneWidget);
      expect(done, 1);
      await expectSettledAtOnce(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(done, 1);

      await pumpMotion(
        tester,
        counter(value: 50, onDone: () => done++),
        reduceMotion: true,
      );
      await expectSettledAtOnce(tester);
      expect(find.text('R\$ 50'), findsOneWidget);
      expect(done, 2);
    });

    testWidgets('should not call onDone when nothing counts', (tester) async {
      var done = 0;
      await pumpMotion(tester, counter(from: 30, onDone: () => done++));
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpAndSettle();
      await pumpMotion(
        tester,
        counter(onDone: () => done++),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(find.text('R\$ 30'), findsOneWidget);
      expect(done, 0);
    });

    testWidgets('should render in light and dark at text scale 1 and 2', (
      tester,
    ) async {
      await expectRendersEverywhere(
        tester,
        () => AnimatedCount(
          value: 1250000,
          from: 0,
          format: format,
          style: const TextStyle(),
        ),
      );
    });

    testWidgets('should take the text color from the theme', (tester) async {
      final colors = <Color?>[];
      for (final palette in [TektonPalette.financialSober, altPalette]) {
        final theme = AppTheme.lightOf(palette);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(body: counter(from: 0)),
          ),
        );
        await tester.pumpAndSettle();
        final shown = tester.widget<RichText>(
          find.descendant(
            of: find.byType(AnimatedCount),
            matching: find.byType(RichText),
          ),
        );
        expect(shown.text.style?.color, theme.textTheme.bodyMedium?.color);
        colors.add(shown.text.style?.color);
      }
      expect(colors.first, isNot(colors.last));
    });
  });
}
