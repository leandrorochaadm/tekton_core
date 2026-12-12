import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/animated_progress_ring.dart';

import 'motion_test_utils.dart';

void main() {
  testWidgets('should fill smoothly to the new value', (tester) async {
    await pumpMotion(
      tester,
      const AnimatedProgressRing(value: 0.2, child: Text('2/10')),
    );
    await tester.pumpAndSettle();
    await pumpMotion(
      tester,
      const AnimatedProgressRing(value: 0.8, child: Text('8/10')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('8/10'), findsOneWidget);
  });

  testWidgets('should read the label and the percentage', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(
      tester,
      const AnimatedProgressRing(value: 0.5, semanticLabel: 'Meta do dia'),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(AnimatedProgressRing)),
      matchesSemantics(label: 'Meta do dia', value: '50%'),
    );
    handle.dispose();
  });

  testWidgets('should jump to the value under reduce motion', (tester) async {
    await pumpMotion(
      tester,
      const AnimatedProgressRing(value: 0.2),
      reduceMotion: true,
    );
    await pumpMotion(
      tester,
      const AnimatedProgressRing(value: 0.8),
      reduceMotion: true,
    );
    await expectSettledAtOnce(tester);
  });
}
