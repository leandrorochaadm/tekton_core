import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/ken_burns.dart';

import 'motion_test_utils.dart';

double _scale(WidgetTester tester) => tester
    .widget<Transform>(
      find.descendant(
        of: find.byType(KenBurns),
        matching: find.byType(Transform),
      ),
    )
    .transform
    .getMaxScaleOnAxis();

void main() {
  testWidgets('should zoom in slowly once and keep the end', (tester) async {
    await pumpMotion(
      tester,
      const SizedBox(
        width: 200,
        height: 100,
        child: KenBurns(child: Placeholder()),
      ),
    );
    expect(_scale(tester), 1);
    await tester.pump(const Duration(seconds: 4));
    expect(_scale(tester), greaterThan(1));
    await tester.pumpAndSettle();
    expect(_scale(tester), closeTo(1.08, 1e-6));
    expect(find.byType(ClipRect), findsWidgets);
  });

  testWidgets('should stay still under reduce motion', (tester) async {
    await pumpMotion(
      tester,
      const SizedBox(
        width: 200,
        height: 100,
        child: KenBurns(child: Placeholder()),
      ),
      reduceMotion: true,
    );
    await expectSettledAtOnce(tester);
    expect(_scale(tester), 1);
  });
}
