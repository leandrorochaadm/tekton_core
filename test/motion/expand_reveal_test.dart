import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  Widget section(bool expanded) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Filtros'),
          ExpandReveal(
            expanded: expanded,
            child: const SizedBox(height: 120, child: Text('Detalhes')),
          ),
        ],
      );

  double revealHeight(WidgetTester tester) =>
      tester.getSize(find.byType(ExpandReveal)).height;

  testWidgets('should leave the tree when collapsed', (tester) async {
    await pumpMotion(tester, section(false));
    expect(find.text('Detalhes'), findsNothing);
    expect(revealHeight(tester), 0);
  });

  testWidgets('should grow open and shrink closed', (tester) async {
    await pumpMotion(tester, section(false));

    await pumpMotion(tester, section(true));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Detalhes'), findsOneWidget);
    expect(revealHeight(tester), greaterThan(0));
    expect(revealHeight(tester), lessThan(120));
    await tester.pumpAndSettle();
    expect(revealHeight(tester), 120);

    await pumpMotion(tester, section(false));
    await tester.pump(const Duration(milliseconds: 50));
    expect(revealHeight(tester), lessThan(120));
    await tester.pumpAndSettle();
    expect(find.text('Detalhes'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('should start open when expanded from the beginning', (
    tester,
  ) async {
    await pumpMotion(tester, section(true));
    expect(tester.hasRunningAnimations, isFalse);
    expect(revealHeight(tester), 120);
  });

  testWidgets('should open and close at once under reduce motion', (
    tester,
  ) async {
    await pumpMotion(tester, section(false), reduceMotion: true);
    await pumpMotion(tester, section(true), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(revealHeight(tester), 120);
    await pumpMotion(tester, section(false), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(find.text('Detalhes'), findsNothing);
  });
}
