import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/effects/effects.dart';
import 'package:tekton_core/src/theme/app_theme.dart';

Future<void> pumpIn(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  bool reduceMotion = false,
}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.light ? AppTheme.light : AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data:
              MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: Scaffold(body: child),
      ),
    );

const _colors = [Color(0xFF1B5E3B), Color(0xFF2EA065), Color(0xFFB8923A)];

void main() {
  for (final brightness in Brightness.values) {
    group('in ${brightness.name} mode', () {
      testWidgets('GrainOverlay should render over content and as a layer',
          (tester) async {
        await pumpIn(
          tester,
          const Column(
            children: [
              GrainOverlay(child: SizedBox(width: 100, height: 100)),
              Expanded(child: GrainOverlay(opacity: 0.08)),
            ],
          ),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(GrainOverlay), findsNWidgets(2));
      });

      testWidgets('MeshGradient should render static and animated',
          (tester) async {
        await pumpIn(
          tester,
          const Column(
            children: [
              Expanded(child: MeshGradient(colors: _colors)),
              Expanded(child: MeshGradient(colors: _colors, animate: true)),
            ],
          ),
          brightness: brightness,
        );
        await tester.pump(const Duration(seconds: 5));
        expect(tester.takeException(), isNull);
      });

      testWidgets('Vignette should render', (tester) async {
        await pumpIn(
          tester,
          const Vignette(child: SizedBox(width: 200, height: 200)),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('SpotlightCard should light up on mouse hover',
          (tester) async {
        await pumpIn(
          tester,
          const Center(child: SpotlightCard(child: Text('Plano anual'))),
          brightness: brightness,
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.byType(SpotlightCard)));
        await tester.pumpAndSettle();
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Plano anual'), findsOneWidget);
      });
    });
  }

  testWidgets('GrainOverlay should cache one tile per text color',
      (tester) async {
    expect(
      GrainTile.of(AppTheme.light.colorScheme.onSurface),
      same(GrainTile.of(AppTheme.light.colorScheme.onSurface)),
    );
    expect(
      GrainTile.of(AppTheme.light.colorScheme.onSurface),
      isNot(same(GrainTile.of(AppTheme.dark.colorScheme.onSurface))),
    );
  });

  testWidgets('MeshGradient should drift when animated', (tester) async {
    await pumpIn(tester, const MeshGradient(colors: _colors, animate: true));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('MeshGradient should not drift under reduce motion',
      (tester) async {
    await pumpIn(
      tester,
      const MeshGradient(colors: _colors, animate: true),
      reduceMotion: true,
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('MeshGradient should stop drifting when reduce motion turns on',
      (tester) async {
    await pumpIn(tester, const MeshGradient(colors: _colors, animate: true));
    expect(tester.hasRunningAnimations, isTrue);
    await pumpIn(
      tester,
      const MeshGradient(colors: _colors, animate: true),
      reduceMotion: true,
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('MeshGradient should stay still when not animated',
      (tester) async {
    await pumpIn(tester, const MeshGradient(colors: _colors));
    expect(tester.hasRunningAnimations, isFalse);
  });
}
