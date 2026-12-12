import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/pop_in.dart';

import 'motion_test_utils.dart';

Finder _scaleOf() =>
    find.descendant(of: find.byType(PopIn), matching: find.byType(Transform));

void main() {
  testWidgets('should grow past full size and settle at 1', (tester) async {
    await pumpMotion(tester, const PopIn(child: Text('Selo')));
    var peak = 0.0;
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      final t = tester
          .widget<Transform>(_scaleOf().first)
          .transform
          .getMaxScaleOnAxis();
      if (t > peak) peak = t;
    }
    expect(peak, greaterThan(1.0));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Transform>(_scaleOf().first).transform.getMaxScaleOnAxis(),
      closeTo(1, 1e-6),
    );
  });

  testWidgets('should show in place under reduce motion', (tester) async {
    await pumpMotion(
      tester,
      const PopIn(child: Text('Selo')),
      reduceMotion: true,
    );
    expect(_scaleOf(), findsNothing);
    await expectSettledAtOnce(tester);
  });
}
