import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/tilt_on_touch.dart';

import 'motion_test_utils.dart';

Finder _tilt() => find.descendant(
      of: find.byType(TiltOnTouch),
      matching: find.byType(Transform),
    );

Widget _card({VoidCallback? onTap}) => TiltOnTouch(
      child: GestureDetector(
        onTap: onTap,
        child: const SizedBox(width: 200, height: 120, child: Text('Plano')),
      ),
    );

void main() {
  testWidgets('should lean while touched and spring back on release',
      (tester) async {
    await pumpMotion(tester, _card());
    final corner =
        tester.getTopLeft(find.byType(TiltOnTouch)) + const Offset(10, 10);
    final gesture = await tester.startGesture(corner);
    await tester.pump();
    expect(_tilt(), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should let taps reach the child', (tester) async {
    var taps = 0;
    await pumpMotion(tester, _card(onTap: () => taps++));
    await tester.tap(find.text('Plano'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('should not tilt under reduce motion', (tester) async {
    await pumpMotion(tester, _card(), reduceMotion: true);
    final gesture = await tester.startGesture(
      tester.getTopLeft(find.byType(TiltOnTouch)) + const Offset(10, 10),
    );
    await tester.pump();
    expect(_tilt(), findsNothing);
    await gesture.up();
  });
}
