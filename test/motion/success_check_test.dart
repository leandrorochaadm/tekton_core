import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  Finder checkOpacity() => find.descendant(
        of: find.byType(SuccessCheck),
        matching: find.byType(Opacity),
      );

  Finder checkScale() => find.descendant(
        of: find.byType(SuccessCheck),
        matching: find.byType(Transform),
      );

  testWidgets('should scale the circle from 0.95, never from 0', (
    tester,
  ) async {
    await pumpMotion(tester, const SuccessCheck());
    final start = tester.widget<Transform>(checkScale());
    expect(start.transform.entry(0, 0), closeTo(0.95, 0.001));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpAndSettle();
    final end = tester.widget<Transform>(checkScale());
    expect(end.transform.entry(0, 0), closeTo(1, 0.001));
    expect(tester.widget<Opacity>(checkOpacity()).opacity, 1);
  });

  testWidgets('should take the given size and a custom color', (
    tester,
  ) async {
    await pumpMotion(
      tester,
      const SuccessCheck(
        size: 64,
        color: Colors.teal,
        duration: Duration(milliseconds: 200),
      ),
    );
    expect(tester.getSize(find.byType(SuccessCheck)), const Size(64, 64));
    await tester.pump(const Duration(milliseconds: 210));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should be announced as done', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(tester, const SuccessCheck());
    expect(find.bySemanticsLabel('Concluído'), findsOneWidget);
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('should show the finished check under reduce motion', (
    tester,
  ) async {
    await pumpMotion(tester, const SuccessCheck(), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(tester.widget<Opacity>(checkOpacity()).opacity, 1);
  });
}
