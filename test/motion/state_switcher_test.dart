import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

enum _Load { loading, content }

void main() {
  Widget screen(_Load state) => StateSwitcher(
        state: state,
        child: switch (state) {
          _Load.loading => const Text('Carregando'),
          _Load.content => const Text('Seus pedidos'),
        },
      );

  double opacityOf(WidgetTester tester, String text) {
    final fades = tester.widgetList<FadeTransition>(
      find.ancestor(of: find.text(text), matching: find.byType(FadeTransition)),
    );
    return fades.first.opacity.value;
  }

  testWidgets('should fade through to the new state', (tester) async {
    await pumpMotion(tester, screen(_Load.loading));
    await pumpMotion(tester, screen(_Load.content));

    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('Carregando'), findsOneWidget);
    expect(find.text('Seus pedidos'), findsOneWidget);
    // The incoming state waits for the outgoing one to be mostly gone.
    expect(opacityOf(tester, 'Seus pedidos'), 0);
    expect(opacityOf(tester, 'Carregando'), lessThan(1));

    final scale = tester.widget<ScaleTransition>(
      find
          .ancestor(
            of: find.text('Seus pedidos'),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    expect(scale.scale.value, greaterThanOrEqualTo(0.98));
    expect(scale.scale.value, lessThan(1));

    await tester.pumpAndSettle();
    expect(find.text('Carregando'), findsNothing);
    expect(opacityOf(tester, 'Seus pedidos'), 1);
  });

  testWidgets('should not animate when the state is the same', (
    tester,
  ) async {
    await pumpMotion(tester, screen(_Load.content));
    await pumpMotion(tester, screen(_Load.content));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should swap at once under reduce motion', (tester) async {
    await pumpMotion(tester, screen(_Load.loading), reduceMotion: true);
    await pumpMotion(tester, screen(_Load.content), reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(find.text('Carregando'), findsNothing);
    expect(find.text('Seus pedidos'), findsOneWidget);
  });
}
