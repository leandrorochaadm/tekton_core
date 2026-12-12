import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/app_haptic.dart';
import 'package:tekton_core/src/motion/celebrate_pop.dart';

import 'motion_test_utils.dart';

Widget _pop(Object? trigger, {AppHaptic? haptic = AppHaptic.success}) =>
    CelebratePop(
      trigger: trigger,
      haptic: haptic,
      child: Text('$trigger pontos'),
    );

Finder get _transforms => find.descendant(
      of: find.byType(CelebratePop),
      matching: find.byType(Transform),
    );

bool _atRest(WidgetTester tester) => tester
    .widgetList<Transform>(_transforms)
    .every((transform) => transform.transform.isIdentity());

void main() {
  group('CelebratePop curve', () {
    test('should squash first, jump past full size and settle at 1', () {
      expect(CelebratePop.scaleAt(0), 1.0);
      expect(CelebratePop.scaleAt(0.2), lessThan(1.0));
      expect(CelebratePop.scaleAt(0.5), greaterThan(1.1));
      expect(CelebratePop.scaleAt(1), closeTo(1.0, 1e-9));
    });

    test('should not tilt while squashing and end upright', () {
      expect(CelebratePop.angleAt(0.1), 0);
      expect(CelebratePop.angleAt(0.35).abs(), greaterThan(0));
      expect(CelebratePop.angleAt(1), closeTo(0, 1e-9));
    });
  });

  testWidgets('should not pop on the first build', (tester) async {
    final calls = recordHaptics(tester);
    await pumpMotion(tester, _pop(10));
    expect(tester.hasRunningAnimations, isFalse);
    expect(calls, isEmpty);
  });

  testWidgets('should pop and vibrate when the trigger changes',
      (tester) async {
    final calls = recordHaptics(tester);
    await pumpMotion(tester, _pop(10));
    await pumpMotion(tester, _pop(20));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.hasRunningAnimations, isTrue);
    expect(_atRest(tester), isFalse);
    await tester.pumpAndSettle();
    expect(_atRest(tester), isTrue);
    expect(calls, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('should keep the state of its child through a pop',
      (tester) async {
    var inits = 0;
    Widget pop(int points) => CelebratePop(
          trigger: points,
          child: InitCounter(label: '$points', onInit: () => inits++),
        );
    await pumpMotion(tester, pop(10));
    await pumpMotion(tester, pop(20));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(inits, 1);
  });

  testWidgets('should not pop when the trigger goes back to null',
      (tester) async {
    final calls = recordHaptics(tester);
    await pumpMotion(tester, _pop(10));
    await pumpMotion(tester, _pop(null));
    expect(tester.hasRunningAnimations, isFalse);
    expect(calls, isEmpty);
  });

  testWidgets('should only vibrate under reduce motion', (tester) async {
    final calls = recordHaptics(tester);
    await pumpMotion(tester, _pop(10), reduceMotion: true);
    await pumpMotion(tester, _pop(20), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(find.text('20 pontos'), findsOneWidget);
    expect(calls, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('should not vibrate when haptic is null', (tester) async {
    final calls = recordHaptics(tester);
    await pumpMotion(tester, _pop(10, haptic: null));
    await pumpMotion(tester, _pop(20, haptic: null));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
  });
}
