import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/nudge_hint.dart';

import 'motion_test_utils.dart';

Finder _transform() => find.descendant(
      of: find.byType(NudgeHint),
      matching: find.byType(Transform),
    );

bool _atRest(WidgetTester tester) =>
    tester.widget<Transform>(_transform()).transform.isIdentity();

void main() {
  group('NudgeHint.liftAt', () {
    test('should wait, hop and rest between nudges', () {
      expect(NudgeHint.liftAt(const Duration(seconds: 1)), 0);
      expect(
        NudgeHint.liftAt(const Duration(milliseconds: 2500 + 175)),
        greaterThan(0),
      );
      expect(NudgeHint.liftAt(const Duration(seconds: 5)), 0);
      expect(
        NudgeHint.liftAt(const Duration(milliseconds: 8500 + 175)),
        greaterThan(0),
      );
    });

    test('should give up after three nudges', () {
      expect(NudgeHint.liftAt(const Duration(milliseconds: 20500 + 175)), 0);
    });
  });

  testWidgets('should end on its own', (tester) async {
    await pumpMotion(tester, const NudgeHint(child: Text('Começar')));
    await tester.pump(const Duration(milliseconds: 2700));
    expect(_atRest(tester), isFalse);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    expect(_atRest(tester), isTrue);
  });

  testWidgets('should keep the state of its child through the nudges',
      (tester) async {
    var inits = 0;
    await pumpMotion(
      tester,
      NudgeHint(child: InitCounter(label: 'Começar', onInit: () => inits++)),
    );
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();
    expect(inits, 1);
  });

  testWidgets('should stop for good on the first touch', (tester) async {
    await pumpMotion(tester, const NudgeHint(child: Text('Começar')));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Começar'));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(_atRest(tester), isTrue);
  });

  testWidgets('should stop when it turns inactive', (tester) async {
    await pumpMotion(tester, const NudgeHint(child: Text('Começar')));
    await pumpMotion(
      tester,
      const NudgeHint(active: false, child: Text('Começar')),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should do nothing under reduce motion', (tester) async {
    await pumpMotion(
      tester,
      const NudgeHint(child: Text('Começar')),
      reduceMotion: true,
    );
    await expectSettledAtOnce(tester);
  });
}
