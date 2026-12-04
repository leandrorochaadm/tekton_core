import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/theme/app_motion.dart';

/// Pumps [child] centered in a phone-sized screen, optionally with "reduce motion" on.
Future<void> pumpMotion(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: const [AppMotion()]),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: app!,
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

/// Pumps once and checks that nothing is left animating (the reduce-motion contract).
Future<void> expectSettledAtOnce(WidgetTester tester) async {
  await tester.pump();
  expect(tester.hasRunningAnimations, isFalse);
  expect(tester.takeException(), isNull);
}
