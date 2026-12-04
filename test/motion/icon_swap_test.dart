import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  Widget swap(bool copied) => IconSwap(
        child: Icon(
          copied ? Icons.check : Icons.copy,
          key: ValueKey(copied),
        ),
      );

  testWidgets('should cross-fade with blur and scale into the new icon', (
    tester,
  ) async {
    await pumpMotion(tester, swap(false));
    expect(find.byIcon(Icons.copy), findsOneWidget);

    await pumpMotion(tester, swap(true));
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.byIcon(Icons.copy), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byType(ImageFiltered), findsWidgets);

    final scales = tester
        .widgetList<Transform>(
          find.descendant(
            of: find.byType(IconSwap),
            matching: find.byType(Transform),
          ),
        )
        .map((t) => t.transform.entry(0, 0));
    expect(scales.every((s) => s >= 0.25 && s < 1), isTrue);

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.copy), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);
  });

  testWidgets('should not animate when the key stays the same', (
    tester,
  ) async {
    await pumpMotion(tester, swap(true));
    await pumpMotion(tester, swap(true));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should show the new icon at once under reduce motion', (
    tester,
  ) async {
    await pumpMotion(tester, swap(false), reduceMotion: true);
    await pumpMotion(tester, swap(true), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(find.byIcon(Icons.copy), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
