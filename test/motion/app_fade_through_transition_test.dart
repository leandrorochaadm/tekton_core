import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/app_fade_through_transition.dart';
import 'package:tekton_core/src/theme/app_motion.dart';

import 'motion_test_utils.dart';

const _newKey = Key('new-page');

PageRouteBuilder<void> _route(String label, Key? key) => PageRouteBuilder<void>(
      transitionDuration: const AppMotion().medium,
      transitionsBuilder: appFadeThroughTransition,
      pageBuilder: (a, b, c) => Scaffold(body: Text(label, key: key)),
    );

Future<void> _push(WidgetTester tester, {bool reduceMotion = false}) async {
  await pumpMotion(tester, const SizedBox(), reduceMotion: reduceMotion);
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.push(_route('old', null));
  await tester.pumpAndSettle();
  navigator.push(_route('new', _newKey));
  await tester.pump();
}

double _opacityOf(WidgetTester tester, Finder f) {
  final widgets = tester.widgetList<FadeTransition>(
    find.ancestor(of: f, matching: find.byType(FadeTransition)),
  );
  return widgets.fold(1.0, (a, w) => a * w.opacity.value);
}

void main() {
  testWidgets('should return child directly when reduce motion is on', (
    tester,
  ) async {
    await pumpMotion(tester, const SizedBox(), reduceMotion: true);
    const child = SizedBox();
    late Widget result;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppMotion()]),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: app!,
        ),
        home: Builder(
          builder: (context) {
            result = appFadeThroughTransition(
              context,
              kAlwaysCompleteAnimation,
              kAlwaysDismissedAnimation,
              child,
            );
            return result;
          },
        ),
      ),
    );
    expect(identical(result, child), isTrue);

    await _push(tester, reduceMotion: true);
    // The route controller still runs (its duration belongs to the caller), but the page is
    // fully visible on the first frame, with no fade or scale wrapped around it.
    expect(
      find.ancestor(
        of: find.byKey(_newKey),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('should fade out the old page before the new one appears', (
    tester,
  ) async {
    await _push(tester);
    await tester.pump(const AppMotion().medium * 0.2);
    expect(_opacityOf(tester, find.byKey(_newKey)), 0);
    expect(
      _opacityOf(tester, find.text('old', skipOffstage: false)),
      lessThan(1),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('should end with full opacity and scale', (tester) async {
    await _push(tester);
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, find.byKey(_newKey)), 1);
    final scale = tester.widget<ScaleTransition>(
      find
          .ancestor(
            of: find.byKey(_newKey),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    expect(scale.scale.value, 1);
  });

  testWidgets('should scale the new page from 0.95', (tester) async {
    await _push(tester);
    await tester.pump(const AppMotion().medium * 0.5);
    final scale = tester.widget<ScaleTransition>(
      find
          .ancestor(
            of: find.byKey(_newKey),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    expect(scale.scale.value, inInclusiveRange(0.95, 1.0));
    expect(scale.scale.value, lessThan(1));
    await tester.pumpAndSettle();
  });
}
