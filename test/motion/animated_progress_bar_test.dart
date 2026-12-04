import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  Widget bar(double value) => SizedBox(
        width: 300,
        child: AnimatedProgressBar(value: value, semanticsLabel: 'Meta do mês'),
      );

  /// The value currently painted (read from the private painter).
  double drawnValue(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(AnimatedProgressBar),
        matching: find.byType(CustomPaint),
      ),
    );
    return (paint.painter as dynamic).value as double;
  }

  testWidgets('should glide to the new value', (tester) async {
    await pumpMotion(tester, bar(0.2));
    expect(tester.hasRunningAnimations, isFalse);
    await pumpMotion(tester, bar(0.8));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 40));
    expect(drawnValue(tester), greaterThan(0.2));
    expect(drawnValue(tester), lessThan(0.8));
    await tester.pumpAndSettle();
    expect(drawnValue(tester), 0.8);
    expect(
      tester.getSize(find.byType(AnimatedProgressBar)),
      const Size(300, 6),
    );
  });

  testWidgets('should clamp values outside 0..1', (tester) async {
    await pumpMotion(tester, bar(1.7));
    expect(drawnValue(tester), 1);
    await pumpMotion(tester, bar(-1));
    await tester.pumpAndSettle();
    expect(drawnValue(tester), 0);
  });

  testWidgets('should announce the label and the percentage', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(tester, bar(0.456));
    expect(
      tester.getSemantics(find.byType(AnimatedProgressBar)),
      matchesSemantics(label: 'Meta do mês', value: '46%'),
    );
    handle.dispose();
  });

  testWidgets('should paint in RTL without errors', (tester) async {
    await pumpMotion(
      tester,
      Directionality(textDirection: TextDirection.rtl, child: bar(0.5)),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('should jump to the new value under reduce motion', (
    tester,
  ) async {
    await pumpMotion(tester, bar(0.2), reduceMotion: true);
    await pumpMotion(tester, bar(0.9), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(drawnValue(tester), 0.9);
  });
}
