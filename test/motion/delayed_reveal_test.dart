import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/delayed_reveal.dart';

import 'motion_test_utils.dart';

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(DelayedReveal),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('should stay hidden during the wait, then fade in',
      (tester) async {
    await pumpMotion(tester, const DelayedReveal(child: Text('Carregando')));
    await tester.pump(const Duration(milliseconds: 250));
    expect(_opacity(tester), 0);
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
  });

  testWidgets('should wait and show at once under reduce motion',
      (tester) async {
    await pumpMotion(
      tester,
      const DelayedReveal(child: Text('Carregando')),
      reduceMotion: true,
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(_opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacity(tester), 1);
  });
}
