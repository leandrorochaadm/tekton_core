import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  double opacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('Total'),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('should fade and rise into place once', (tester) async {
    await pumpMotion(tester, const Reveal(child: Text('Total')));
    expect(opacity(tester), 0);
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
    final rest = tester.getTopLeft(find.text('Total'));

    // A rebuild does not replay the entrance.
    await pumpMotion(tester, const Reveal(child: Text('Total')));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.getTopLeft(find.text('Total')), rest);
  });

  testWidgets('should start below its place by offsetY', (tester) async {
    await pumpMotion(tester, const Reveal(offsetY: 20, child: Text('Total')));
    final start = tester.getTopLeft(find.text('Total')).dy;
    await tester.pumpAndSettle();
    final end = tester.getTopLeft(find.text('Total')).dy;
    expect(start - end, closeTo(20, 0.01));
  });

  testWidgets('should wait for the delay before showing', (tester) async {
    await pumpMotion(
      tester,
      const Reveal(
        delay: Duration(milliseconds: 200),
        duration: Duration(milliseconds: 100),
        child: Text('Total'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 60));
    expect(opacity(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should not replay an id when the section comes back', (
    tester,
  ) async {
    await pumpMotion(tester, const Reveal(id: 'total', child: Text('Total')));
    await tester.pumpAndSettle();

    // Scrolled out (removed) and back in (a new State): shows in place.
    await pumpMotion(tester, const SizedBox());
    await pumpMotion(tester, const Reveal(id: 'total', child: Text('Total')));
    expect(opacity(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should replay without an id when the section comes back', (
    tester,
  ) async {
    await pumpMotion(tester, const Reveal(child: Text('Total')));
    await tester.pumpAndSettle();
    await pumpMotion(tester, const SizedBox());
    await pumpMotion(tester, const Reveal(child: Text('Total')));
    expect(opacity(tester), 0);
    await tester.pumpAndSettle();
  });

  testWidgets('should show the child in place under reduce motion', (
    tester,
  ) async {
    await pumpMotion(
      tester,
      const Reveal(delay: Duration(seconds: 1), child: Text('Total')),
      reduceMotion: true,
    );
    await expectSettledAtOnce(tester);
    expect(opacity(tester), 1);
  });
}
