import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/step_indicator.dart';

import 'motion_test_utils.dart';

void main() {
  testWidgets('should stretch the current dot and slide to the next',
      (tester) async {
    await pumpMotion(tester, const AppStepIndicator(count: 3, current: 0));
    final first = tester.getSize(find.byType(AnimatedContainer).first).width;
    final second = tester.getSize(find.byType(AnimatedContainer).at(1)).width;
    expect(first, greaterThan(second));
    await pumpMotion(tester, const AppStepIndicator(count: 3, current: 1));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AnimatedContainer).at(1)).width, first);
  });

  testWidgets('should read the step', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(tester, const AppStepIndicator(count: 4, current: 1));
    expect(find.bySemanticsLabel('Passo 2 de 4'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('should change at once under reduce motion', (tester) async {
    await pumpMotion(
      tester,
      const AppStepIndicator(count: 3, current: 0),
      reduceMotion: true,
    );
    await pumpMotion(
      tester,
      const AppStepIndicator(count: 3, current: 2),
      reduceMotion: true,
    );
    await expectSettledAtOnce(tester);
  });
}
