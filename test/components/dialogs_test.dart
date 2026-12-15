import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../motion/motion_test_utils.dart' show expectSettledAtOnce;
import 'component_test_utils.dart';

void main() {
  Future<BuildContext> pumpHost(
    WidgetTester tester, {
    bool reduceMotion = false,
    TargetPlatform? platform,
  }) async {
    late BuildContext captured;
    await pumpComponent(
      tester,
      Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.expand();
        },
      ),
      scroll: false,
      reduceMotion: reduceMotion,
      platform: platform,
    );
    return captured;
  }

  Widget body(BuildContext context) => AlertDialog(
        title: const Text('Titulo'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'ok'),
            child: const Text('Ok'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      );

  double scaleOfDialog(WidgetTester tester) {
    final transition = tester.widget<ScaleTransition>(
      find
          .ancestor(
            of: find.byType(AlertDialog),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    return transition.scale.value;
  }

  testWidgets('returns the value passed to pop', (tester) async {
    final context = await pumpHost(tester);
    final result = showAppDialog<String>(context, builder: body);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();
    expect(await result, 'ok');
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('returns null when the barrier is tapped', (tester) async {
    final context = await pumpHost(tester);
    final result = showAppDialog<String>(context, builder: body);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(await result, isNull);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('keeps the dialog open on barrier tap when not dismissible', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    unawaited(
      showAppDialog<String>(
        context,
        builder: body,
        barrierDismissible: false,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('opens with a spring scale and fade', (tester) async {
    final context = await pumpHost(tester);
    unawaited(showAppDialog<String>(context, builder: body));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(scaleOfDialog(tester), isNot(1.0));
    await tester.pumpAndSettle();
    expect(scaleOfDialog(tester), 1.0);
  });

  testWidgets('closes faster than it opens', (tester) async {
    final context = await pumpHost(tester);
    unawaited(showAppDialog<String>(context, builder: body));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fechar'));
    await tester.pump();
    await tester.pump(const AppMotion().exit + const Duration(milliseconds: 50));
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('shows the final state at once with reduce motion', (
    tester,
  ) async {
    final context = await pumpHost(tester, reduceMotion: true);
    unawaited(showAppDialog<String>(context, builder: body));
    await tester.pump();
    await expectSettledAtOnce(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('springs on iOS too', (tester) async {
    final context = await pumpHost(tester, platform: TargetPlatform.iOS);
    unawaited(showAppDialog<String>(context, builder: body));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(scaleOfDialog(tester), isNot(1.0));
    await tester.pumpAndSettle();
  });
}
