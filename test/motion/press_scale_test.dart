import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  double scaleOf(WidgetTester tester) =>
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

  Widget box({VoidCallback? onTap, bool enabled = true, double? scale}) =>
      PressScale(
        onTap: onTap,
        enabled: enabled,
        scale: scale,
        child: const SizedBox(width: 120, height: 48, child: Text('Salvar')),
      );

  testWidgets('should scale down on press and restore on release', (
    tester,
  ) async {
    var taps = 0;
    await pumpMotion(tester, box(onTap: () => taps++));
    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Salvar')));
    await tester.pump();
    expect(scaleOf(tester), 0.96);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pump();
    expect(scaleOf(tester), 1.0);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('should restore when the press is cancelled', (tester) async {
    await pumpMotion(tester, box(onTap: () {}));
    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Salvar')));
    await tester.pump();
    expect(scaleOf(tester), 0.96);
    await gesture.cancel();
    await tester.pump();
    expect(scaleOf(tester), 1.0);
  });

  testWidgets('should use a custom scale', (tester) async {
    await pumpMotion(tester, box(scale: 0.9));
    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Salvar')));
    await tester.pump();
    expect(scaleOf(tester), 0.9);
    await gesture.up();
  });

  testWidgets('should neither scale nor tap when disabled', (tester) async {
    var taps = 0;
    await pumpMotion(tester, box(onTap: () => taps++, enabled: false));
    await tester.tap(find.text('Salvar'));
    await tester.pump();
    expect(scaleOf(tester), 1.0);
    expect(taps, 0);
  });

  testWidgets('should call haptics only when asked', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await pumpMotion(
      tester,
      PressScale(onTap: () {}, haptic: true, child: const Text('Salvar')),
    );
    await tester.tap(find.text('Salvar'));
    expect(calls, contains('HapticFeedback.vibrate'));
  });

  testWidgets('should scale instantly under reduce motion', (tester) async {
    await pumpMotion(tester, box(onTap: () {}), reduceMotion: true);
    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Salvar')));
    await expectSettledAtOnce(tester);
    expect(scaleOf(tester), 0.96);
    await gesture.up();
    await expectSettledAtOnce(tester);
    expect(scaleOf(tester), 1.0);
  });
}
