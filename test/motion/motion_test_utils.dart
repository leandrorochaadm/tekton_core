import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Records every vibration the code under test asks for (`HapticFeedbackType.*`), in order.
List<Object?> recordHaptics(WidgetTester tester) {
  final calls = <Object?>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') calls.add(call.arguments);
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return calls;
}

/// Counts how many times its State is created: a child that keeps its state is created once.
class InitCounter extends StatefulWidget {
  const InitCounter({super.key, required this.label, required this.onInit});

  final String label;
  final VoidCallback onInit;

  @override
  State<InitCounter> createState() => _InitCounterState();
}

class _InitCounterState extends State<InitCounter> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => Text(widget.label);
}
