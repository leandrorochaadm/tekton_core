import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'component_test_utils.dart';

void main() {
  String brl(num v) => 'R\$ ${v.round()}';
  const image = ColoredBox(color: Color(0xFF336699));

  Widget gallery() => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            AppCard(
              onTap: () {},
              media: image,
              child: const Text('Resumo de outubro com um texto mais longo'),
            ),
            AppStatCard(
              label: 'Gastos do mês',
              value: 2450,
              baseline: 2100,
              comparison: 'em relação a outubro',
              format: brl,
              higherIsBetter: false,
            ),
            AppMediaCard(
              image: image,
              title: 'Viagem para a praia',
              subtitle: '12 fotos',
              heroTag: HeroScope.list.tagFor(1),
              onTap: () {},
            ),
          ],
        ),
      );

  testWidgets('should render in light and dark at text scale 1 and 2', (
    tester,
  ) async {
    await expectRendersEverywhere(tester, gallery);
  });

  group('AppCard', () {
    testWidgets('should tap, scale on press and outline the media', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpComponent(
        tester,
        AppCard(
          onTap: () => taps++,
          media: image,
          semanticLabel: 'Resumo',
          child: const Text('Outubro'),
        ),
      );
      expect(find.byType(ImageOutline), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(AppCard)),
        isSemantics(isButton: true),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Outubro')),
      );
      await tester.pumpAndSettle();
      final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scale.scale, lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('should use the soft shadows of the current mode', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        const AppCard(child: Text('Outubro')),
        brightness: Brightness.dark,
      );
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(AppCard),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = box.decoration as BoxDecoration;
      expect(decoration.boxShadow, AppShadows.soft(AppTheme.dark.colorScheme));
      expect(decoration.color, AppTheme.dark.colorScheme.surfaceContainerHigh);
    });
  });

  group('AppStatCard', () {
    testWidgets('should count to the new value and show the change', (
      tester,
    ) async {
      Widget card(num value) => AppStatCard(
            label: 'Gastos',
            value: value,
            baseline: 100,
            comparison: 'em relação a outubro',
            format: brl,
          );
      await pumpComponent(tester, card(100));
      expect(find.text('R\$ 100'), findsOneWidget);
      expect(find.textContaining('R\$ 0 em relação'), findsOneWidget);

      await pumpComponent(tester, card(250));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('R\$ 250'), findsNothing, reason: 'still counting');
      await tester.pumpAndSettle();
      expect(find.text('R\$ 250'), findsOneWidget);
      expect(find.textContaining('+R\$ 150 em relação a outubro'), findsOne);
    });

    testWidgets('should jump to the value under reduce motion', (
      tester,
    ) async {
      Widget card(num value) =>
          AppStatCard(label: 'Gastos', value: value, format: brl);
      await pumpComponent(tester, card(1), reduceMotion: true);
      await pumpComponent(tester, card(9), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('R\$ 9'), findsOneWidget);
    });
  });

  group('AppMediaCard', () {
    testWidgets('should zoom the photo slowly and lean when tappable', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        AppMediaCard(image: image, title: 'Praia', onTap: () {}),
      );
      expect(find.byType(KenBurns), findsOneWidget);
      expect(find.byType(TiltOnTouch), findsOneWidget);
      expect(find.byType(PressScale), findsOneWidget);
    });

    testWidgets('should keep a hero photo still and not lean without tap', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        AppMediaCard(
          image: image,
          title: 'Praia',
          heroTag: HeroScope.list.tagFor(1),
        ),
      );
      expect(find.byType(KenBurns), findsNothing);
      expect(find.byType(TiltOnTouch), findsNothing);
    });

    testWidgets('should nest the image radius and carry the hero tag', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        AppMediaCard(
          image: image,
          title: 'Praia',
          heroTag: HeroScope.list.tagFor(7),
        ),
      );
      expect(tester.widget<Hero>(find.byType(Hero)).tag, 'list-7');
      final outline = tester.widget<ImageOutline>(find.byType(ImageOutline));
      expect(
        outline.radius,
        BorderRadius.circular(
          NestedSurface.innerRadiusFor(
            AppSpacing.s8,
            radius: AppRadius.standard + AppSpacing.s8,
          ),
        ),
      );
    });
  });
}
