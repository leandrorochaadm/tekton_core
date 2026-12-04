import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  testWidgets('should keep pulsing while shown', (tester) async {
    await pumpMotion(tester, const LivePulse());
    expect(tester.getSize(find.byType(LivePulse)), const Size(8, 8));
    await tester.pump(const Duration(seconds: 5));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('should take a custom size and color', (tester) async {
    await pumpMotion(tester, const LivePulse(size: 12, color: Colors.red));
    expect(tester.getSize(find.byType(LivePulse)), const Size(12, 12));
    expect(tester.takeException(), isNull);
  });

  testWidgets('should be a static dot under reduce motion', (tester) async {
    await pumpMotion(tester, const LivePulse(), reduceMotion: true);
    await expectSettledAtOnce(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should stop when reduce motion is turned on', (tester) async {
    await pumpMotion(tester, const LivePulse());
    expect(tester.hasRunningAnimations, isTrue);
    await pumpMotion(tester, const LivePulse(), reduceMotion: true);
    await expectSettledAtOnce(tester);
  });
}
