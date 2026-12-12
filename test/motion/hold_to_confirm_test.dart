import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/hold_to_confirm.dart';

import 'motion_test_utils.dart';

void main() {
  testWidgets('should confirm only after a full hold', (tester) async {
    final calls = recordHaptics(tester);
    var confirmed = 0;
    await pumpMotion(
      tester,
      HoldToConfirm(
        label: 'Segure para apagar',
        onConfirmed: () => confirmed++,
      ),
    );
    final gesture = await tester
        .startGesture(tester.getCenter(find.text('Segure para apagar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(confirmed, 0);
    await tester.pump(const Duration(milliseconds: 900));
    expect(confirmed, 1);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(confirmed, 1);
    expect(
      calls,
      ['HapticFeedbackType.lightImpact', 'HapticFeedbackType.mediumImpact'],
    );
  });

  testWidgets('should empty and do nothing when released early',
      (tester) async {
    var confirmed = 0;
    await pumpMotion(
      tester,
      HoldToConfirm(
        label: 'Segure para apagar',
        onConfirmed: () => confirmed++,
      ),
    );
    final gesture = await tester
        .startGesture(tester.getCenter(find.text('Segure para apagar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(confirmed, 0);
  });

  testWidgets('should not fill when released at once', (tester) async {
    var confirmed = 0;
    await pumpMotion(
      tester,
      HoldToConfirm(
        label: 'Segure para apagar',
        onConfirmed: () => confirmed++,
      ),
    );
    final gesture = await tester
        .startGesture(tester.getCenter(find.text('Segure para apagar')));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(confirmed, 0);
  });

  testWidgets('should not confirm when the finger drags (a scroll)',
      (tester) async {
    var confirmed = 0;
    await pumpMotion(
      tester,
      HoldToConfirm(
        label: 'Segure para apagar',
        onConfirmed: () => confirmed++,
      ),
    );
    final gesture = await tester
        .startGesture(tester.getCenter(find.text('Segure para apagar')));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(seconds: 2));
    expect(confirmed, 0);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(confirmed, 0);
  });

  testWidgets('should confirm with a double tap of the screen reader',
      (tester) async {
    final handle = tester.ensureSemantics();
    var confirmed = 0;
    await pumpMotion(
      tester,
      HoldToConfirm(
        label: 'Segure para apagar',
        onConfirmed: () => confirmed++,
      ),
    );
    tester.semantics.tap(find.semantics.byAction(SemanticsAction.tap));
    expect(confirmed, 1);
    handle.dispose();
  });

  testWidgets('should do nothing when disabled', (tester) async {
    await pumpMotion(
      tester,
      const HoldToConfirm(label: 'Segure para apagar', onConfirmed: null),
    );
    final gesture = await tester
        .startGesture(tester.getCenter(find.text('Segure para apagar')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
    await gesture.up();
  });
}
