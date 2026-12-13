import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  Widget field(Object? error) => ShakeOnError(
        trigger: error,
        child: const SizedBox(width: 200, height: 48, child: Text('Senha')),
      );

  double dx(WidgetTester tester) => tester.getTopLeft(find.text('Senha')).dx;

  testWidgets('should not shake on the first build, even with an error', (
    tester,
  ) async {
    await pumpMotion(tester, field('wrong'));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should shake once when the trigger changes and end in place', (
    tester,
  ) async {
    await pumpMotion(tester, field(null));
    final rest = dx(tester);

    await pumpMotion(tester, field(1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 30));
    expect(dx(tester), isNot(closeTo(rest, 0.01)));

    await tester.pumpAndSettle();
    expect(dx(tester), closeTo(rest, 0.01));
  });

  testWidgets('should not shake again for the same trigger', (tester) async {
    await pumpMotion(tester, field(1));
    await pumpMotion(tester, field(1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should shake again for a new attempt', (tester) async {
    await pumpMotion(tester, field(1));
    await pumpMotion(tester, field(2));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('should not shake when the error is cleared', (tester) async {
    await pumpMotion(tester, field(1));
    await pumpMotion(tester, field(null));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should never shake under reduce motion', (tester) async {
    await pumpMotion(tester, field(null), reduceMotion: true);
    final rest = dx(tester);
    await pumpMotion(tester, field(1), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(dx(tester), rest);
  });

  testWidgets('should vibrate with each shake, also under reduce motion', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    Widget shaking(Object? error) => ShakeOnError(
          trigger: error,
          haptic: AppHaptic.error,
          child: const Text('Senha'),
        );
    await pumpMotion(tester, shaking(null), reduceMotion: true);
    await pumpMotion(tester, shaking(1), reduceMotion: true);

    expect(haptics, ['HapticFeedbackType.heavyImpact']);
    await expectSettledAtOnce(tester);
  });
}
