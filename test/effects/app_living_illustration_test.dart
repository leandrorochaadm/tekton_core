import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../components/component_test_utils.dart';

const _short = AppMotion(ambient: Duration(seconds: 1), ambientCycles: 2);

Widget _themed(Widget child, {AppMotion? motion, bool reduceMotion = false}) {
  final base = AppTheme.light;
  return MaterialApp(
    theme: motion == null
        ? base
        : base.copyWith(
            extensions: [
              ...base.extensions.values.where((e) => e is! AppMotion),
              motion,
            ],
          ),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: app!,
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

Finder get _illustration => find.byType(AppLivingIllustration);

/// The scale of the circle: the middle Transform.scale of the stack.
double _circleScale(WidgetTester tester) {
  final scales = tester
      .widgetList<Transform>(
        find.descendant(of: _illustration, matching: find.byType(Transform)),
      )
      .toList();
  // order in the stack: halo, circle, icon (translate)
  return scales[1].transform.getMaxScaleOnAxis();
}

double _haloOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(of: _illustration, matching: find.byType(Opacity)),
    )
    .opacity;

double _iconDy(WidgetTester tester) {
  final transforms = tester
      .widgetList<Transform>(
        find.descendant(of: _illustration, matching: find.byType(Transform)),
      )
      .toList();
  return transforms[2].transform.getTranslation().y;
}

void main() {
  const illustration = AppLivingIllustration(icon: Icons.inbox);

  testWidgets('should animate when inserted', (tester) async {
    await tester.pumpWidget(_themed(illustration, motion: _short));
    await tester.pump(const Duration(milliseconds: 250));
    expect(_circleScale(tester), isNot(closeTo(1, 1e-6)));
    expect(_haloOpacity(tester), greaterThan(0));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('should stop at rest after ambientCycles', (tester) async {
    await tester.pumpWidget(_themed(illustration, motion: _short));
    await tester.pump(); // first frame starts the ticker
    await tester.pump(const Duration(milliseconds: 1999));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 1));
    // The frame that reaches the end still reports the ticker as running.
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
    expect(_circleScale(tester), closeTo(1, 1e-6));
    expect(_iconDy(tester), closeTo(0, 1e-6));
    expect(_haloOpacity(tester), closeTo(0, 1e-6));
    await tester.pumpAndSettle();
  });

  testWidgets('should use default ambient tokens', (tester) async {
    await tester.pumpWidget(_themed(illustration));
    await tester.pump(); // first frame starts the ticker
    await tester.pump(const Duration(milliseconds: 7199));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should be still with reduce motion', (tester) async {
    await tester.pumpWidget(_themed(illustration, reduceMotion: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
    expect(_circleScale(tester), closeTo(1, 1e-6));
    expect(_haloOpacity(tester), closeTo(0, 1e-6));
  });

  testWidgets('should stop when reduce motion turns on', (tester) async {
    final reduce = ValueNotifier(false);
    addTearDown(reduce.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: reduce,
        builder: (context, value, _) =>
            _themed(illustration, motion: _short, reduceMotion: value),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.hasRunningAnimations, isTrue);
    reduce.value = true;
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(_circleScale(tester), closeTo(1, 1e-6));
    expect(_haloOpacity(tester), closeTo(0, 1e-6));
  });

  testWidgets('should not replay on rebuild', (tester) async {
    final rebuild = ValueNotifier(0);
    addTearDown(rebuild.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<int>(
        valueListenable: rebuild,
        builder: (context, value, _) => _themed(
          Column(children: [Text('$value'), illustration]),
          motion: _short,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    rebuild.value++;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should be excluded from semantics without label',
      (tester) async {
    await tester.pumpWidget(_themed(illustration, reduceMotion: true));
    final excluded = tester
        .widgetList<ExcludeSemantics>(
          find.ancestor(
            of: find.byType(Icon),
            matching: find.byType(ExcludeSemantics),
          ),
        )
        .where((w) => w.excluding);
    expect(excluded, isNotEmpty);
  });

  testWidgets('should expose semanticLabel', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _themed(
        const AppLivingIllustration(
          icon: Icons.inbox,
          semanticLabel: 'Lista vazia',
        ),
        reduceMotion: true,
      ),
    );
    expect(find.bySemanticsLabel('Lista vazia'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('should paint with tone colors', (tester) async {
    await tester.pumpWidget(
      _themed(
        const AppLivingIllustration(icon: Icons.inbox, tone: AppTone.danger),
        reduceMotion: true,
      ),
    );
    final context = tester.element(_illustration);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.inbox)).color,
      context.tone(AppTone.danger).onContainer,
    );
  });

  testWidgets('should render in light, dark, large text and iOS',
      (tester) async {
    await expectRendersEverywhere(tester, () => illustration);
    await pumpComponent(tester, illustration, platform: TargetPlatform.iOS);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });
}
