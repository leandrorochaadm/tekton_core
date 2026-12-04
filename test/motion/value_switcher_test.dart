import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  Widget status(String text, {AxisDirection direction = AxisDirection.up}) =>
      ValueSwitcher(
        valueKey: text,
        direction: direction,
        child: Text(text),
      );

  testWidgets('should rise the new value from below when going up', (
    tester,
  ) async {
    await pumpMotion(tester, status('Pendente'));
    final restY = tester.getTopLeft(find.text('Pendente')).dy;

    await pumpMotion(tester, status('Pago'));
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('Pendente'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Pago')).dy, greaterThan(restY));
    expect(tester.getTopLeft(find.text('Pendente')).dy, lessThan(restY));

    await tester.pumpAndSettle();
    expect(find.text('Pendente'), findsNothing);
    expect(tester.getTopLeft(find.text('Pago')).dy, closeTo(restY, 0.01));
  });

  testWidgets('should drop the new value from above when going down', (
    tester,
  ) async {
    await pumpMotion(tester, status('10', direction: AxisDirection.down));
    final restY = tester.getTopLeft(find.text('10')).dy;
    await pumpMotion(tester, status('9', direction: AxisDirection.down));
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.getTopLeft(find.text('9')).dy, lessThan(restY));
    await tester.pumpAndSettle();
  });

  testWidgets('should support horizontal directions', (tester) async {
    await pumpMotion(tester, status('A', direction: AxisDirection.left));
    final restX = tester.getTopLeft(find.text('A')).dx;
    await pumpMotion(tester, status('B', direction: AxisDirection.left));
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.getTopLeft(find.text('B')).dx, greaterThan(restX - 50));
    await tester.pumpAndSettle();
    await pumpMotion(tester, status('C', direction: AxisDirection.right));
    await tester.pumpAndSettle();
    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('should use the child key when valueKey is null', (
    tester,
  ) async {
    await pumpMotion(
      tester,
      const ValueSwitcher(child: Text('Um', key: ValueKey(1))),
    );
    await pumpMotion(
      tester,
      const ValueSwitcher(child: Text('Dois', key: ValueKey(2))),
    );
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('Um'), findsOneWidget);
    expect(find.text('Dois'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Um'), findsNothing);
  });

  testWidgets('should swap at once under reduce motion', (tester) async {
    await pumpMotion(tester, status('Pendente'), reduceMotion: true);
    await pumpMotion(tester, status('Pago'), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(find.text('Pendente'), findsNothing);
    expect(find.text('Pago'), findsOneWidget);
  });
}
