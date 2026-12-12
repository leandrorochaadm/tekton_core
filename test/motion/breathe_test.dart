import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/breathe.dart';

import 'motion_test_utils.dart';

Finder _transform() =>
    find.descendant(of: find.byType(Breathe), matching: find.byType(Transform));

bool _atRest(WidgetTester tester) =>
    tester.widget<Transform>(_transform()).transform.isIdentity();

void main() {
  for (final style in BreatheStyle.values) {
    testWidgets('should breathe with ${style.name} and stop at rest',
        (tester) async {
      await pumpMotion(
        tester,
        Breathe(style: style, child: const Text('Mascote')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(_atRest(tester), isFalse);
      await tester.pumpAndSettle();
      expect(_atRest(tester), isTrue);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('should keep the state of its child through the breaths',
      (tester) async {
    var inits = 0;
    await pumpMotion(
      tester,
      Breathe(child: InitCounter(label: 'Mascote', onInit: () => inits++)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(inits, 1);
  });

  testWidgets('should stay still under reduce motion', (tester) async {
    await pumpMotion(
      tester,
      const Breathe(child: Text('Mascote')),
      reduceMotion: true,
    );
    await expectSettledAtOnce(tester);
    expect(_atRest(tester), isTrue);
  });
}
