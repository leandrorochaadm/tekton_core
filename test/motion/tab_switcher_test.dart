import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'motion_test_utils.dart';

void main() {
  var inits = 0;
  setUp(() => inits = 0);

  Widget tabs(int index) => TabSwitcher(
        currentIndex: index,
        children: [
          InitCounter(label: 'first', onInit: () => inits++),
          InitCounter(label: 'second', onInit: () => inits++),
        ],
      );

  double opacityOf(WidgetTester tester, String label) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text(label, skipOffstage: false),
              matching: find.byType(FadeTransition, skipOffstage: false),
            )
            .first,
      )
      .opacity
      .value;

  double scaleOf(WidgetTester tester, String label) => tester
      .widget<ScaleTransition>(
        find
            .ancestor(
              of: find.text(label, skipOffstage: false),
              matching: find.byType(ScaleTransition, skipOffstage: false),
            )
            .first,
      )
      .scale
      .value;

  testWidgets('shows only the new tab after the switch', (tester) async {
    await pumpMotion(tester, tabs(0));
    await pumpMotion(tester, tabs(1));
    await tester.pumpAndSettle();

    expect(find.text('second'), findsOneWidget);
    expect(find.text('first'), findsNothing);
  });

  testWidgets('switches without intermediate frames when motion is reduced', (tester) async {
    await pumpMotion(tester, tabs(0), reduceMotion: true);
    await pumpMotion(tester, tabs(1), reduceMotion: true);
    await tester.pump();

    expect(opacityOf(tester, 'second'), 1);
    expect(scaleOf(tester, 'second'), 1);
    expect(find.text('first'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('keeps the outgoing tab at scale 1 during the switch', (tester) async {
    await pumpMotion(tester, tabs(0));
    await pumpMotion(tester, tabs(1));
    await tester.pump();
    await tester.pump(const AppMotion().medium ~/ 2);

    expect(find.text('first'), findsOneWidget);
    expect(scaleOf(tester, 'first'), 1);
    expect(opacityOf(tester, 'first'), 1);
    expect(opacityOf(tester, 'second'), inExclusiveRange(0, 1));
    expect(scaleOf(tester, 'second'), inExclusiveRange(0.98, 1));
    await tester.pumpAndSettle();
  });

  testWidgets('preserves the state of each tab', (tester) async {
    await pumpMotion(tester, tabs(0));
    for (final index in [1, 0, 1]) {
      await pumpMotion(tester, tabs(index));
      await tester.pumpAndSettle();
    }

    expect(inits, 2);
  });

  testWidgets('shows the first tab without animation', (tester) async {
    await pumpMotion(tester, tabs(1));

    expect(opacityOf(tester, 'second'), 1);
    expect(scaleOf(tester, 'second'), 1);
    expect(find.text('first'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
