import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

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
}
