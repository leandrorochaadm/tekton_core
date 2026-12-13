import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../motion/motion_test_utils.dart';
import '../screens/screen_test_utils.dart';
import 'component_test_utils.dart';

void main() {
  Widget gallery() => Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final size in AppIconSize.values)
            AppIcon(Icons.home_outlined, size: size),
          for (final tone in AppTone.values)
            AppIcon(Icons.check_circle_outline, tone: tone),
          const AppBadgeIcon(count: 7, child: Icon(Icons.mail_outline)),
          const AppBadgeIcon(showDot: true, child: Icon(Icons.mail_outline)),
          for (final tone in AppTone.values)
            AppIconTile(icon: Icons.savings_outlined, tone: tone),
          AppFavoriteIcon(selected: true, onChanged: (_) {}),
          const AppStatusDot(label: 'Pago'),
          const AppStatusDot(label: 'Ao vivo', live: true),
        ],
      );

  testWidgets('should render in light and dark at text scale 1 and 2', (
    tester,
  ) async {
    await expectRendersEverywhere(tester, gallery);
  });

  group('AppIcon', () {
    testWidgets('should take the token size and the text role color', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        const AppIcon(
          Icons.home_outlined,
          size: AppIconSize.large,
          role: AppIconRole.primary,
        ),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.size, AppSizes.iconLarge);
      expect(icon.color, AppTheme.light.colorScheme.onSurface);
    });

    Color toneAccent(WidgetTester tester, AppTone tone) =>
        tester.element(find.byType(AppIcon)).tone(tone).accent;

    testWidgets('should use the tone accent when tone is given', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        const AppIcon(Icons.check_circle_outline, tone: AppTone.success),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, toneAccent(tester, AppTone.success));
      expect(icon.color, AppTheme.light.extension<AppStatusColors>()!.success);
    });

    testWidgets('should prefer tone over role', (tester) async {
      await pumpComponent(
        tester,
        const AppIcon(
          Icons.warning_outlined,
          role: AppIconRole.primary,
          tone: AppTone.danger,
        ),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, toneAccent(tester, AppTone.danger));
      expect(icon.color, isNot(AppTheme.light.colorScheme.onSurface));
    });

    testWidgets('should cross-fade when the icon changes', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpComponent(tester, const AppIcon(Icons.copy));
      await pumpComponent(tester, const AppIcon(Icons.check));
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.byIcon(Icons.copy), findsOneWidget, reason: 'leaving');
      expect(find.byIcon(Icons.check), findsOneWidget, reason: 'entering');
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.copy), findsNothing);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(haptics, isEmpty, reason: 'an icon swap never vibrates');
    });

    testWidgets('should swap at once under reduce motion', (tester) async {
      await pumpComponent(
        tester,
        const AppIcon(Icons.copy),
        reduceMotion: true,
      );
      await pumpComponent(
        tester,
        const AppIcon(Icons.check),
        reduceMotion: true,
      );
      await expectSettledAtOnce(tester);
      expect(find.byIcon(Icons.copy), findsNothing);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('should keep the icon hidden from screen readers by default', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        const Column(
          children: [
            AppIcon(Icons.home_outlined, tone: AppTone.info),
            AppIcon(Icons.check, tone: AppTone.success, semanticLabel: 'Pago'),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Pago'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('should take the tone color from the theme palette', (
      tester,
    ) async {
      final colors = <Color?>[];
      for (final palette in [TektonPalette.financialSober, altPalette]) {
        await pumpScreen(
          tester,
          const Scaffold(
            body: Center(
              child: AppIcon(Icons.star_outline, tone: AppTone.info),
            ),
          ),
          palette: palette,
        );
        // The theme change animates (AnimatedTheme); wait for the final colors.
        await tester.pumpAndSettle();
        final icon = tester.widget<Icon>(find.byType(Icon));
        expect(icon.color, AppTheme.lightOf(palette).colorScheme.primary);
        colors.add(icon.color);
      }
      expect(colors.first, isNot(colors.last));
    });
  });

  group('AppBadgeIcon', () {
    Widget badge(int count) => AppBadgeIcon(
          count: count,
          semanticLabel: 'Mensagens',
          child: const Icon(Icons.mail_outline),
        );

    test('should cap the label at 99+', () {
      expect(AppBadgeIcon.labelFor(5), '5');
      expect(AppBadgeIcon.labelFor(99), '99');
      expect(AppBadgeIcon.labelFor(100), '99+');
    });

    testWidgets('should pop in, swap the number and pop out', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(tester, badge(0));
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        lessThan(1),
      );

      await pumpComponent(tester, badge(3));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1,
      );
      expect(find.text('3'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(AppBadgeIcon)),
        isSemantics(label: 'Mensagens', value: '3'),
      );

      await pumpComponent(tester, badge(4));
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      await tester.pumpAndSettle();

      await pumpComponent(tester, badge(0));
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.text('4'), findsOneWidget, reason: 'kept while leaving');
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        0,
      );
      handle.dispose();
    });

    testWidgets('should change at once under reduce motion', (tester) async {
      await pumpComponent(tester, badge(1), reduceMotion: true);
      await pumpComponent(tester, badge(150), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('99+'), findsOneWidget);
    });
  });

  group('AppIconTile', () {
    testWidgets('should use the concentric radius', (tester) async {
      await pumpComponent(
        tester,
        const AppIconTile(icon: Icons.savings_outlined, insetFromParent: 8),
      );
      final box = tester.widget<Container>(
        find.descendant(
          of: find.byType(AppIconTile),
          matching: find.byType(Container),
        ),
      );
      final decoration = box.decoration! as BoxDecoration;
      expect(
        decoration.borderRadius,
        BorderRadius.circular(AppRadius.nested(AppRadius.standard, 8)),
      );
      expect(
        tester.getSize(find.byType(AppIconTile)),
        const Size.square(AppSizes.listTileLeading),
      );
    });
  });

  group('AppFavoriteIcon', () {
    testWidgets('should swap to filled, pop on select and expose toggled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      bool? next;
      Widget icon(bool selected) =>
          AppFavoriteIcon(selected: selected, onChanged: (v) => next = v);
      await pumpComponent(tester, icon(false));
      expect(find.byIcon(AppIcons.heart.regular), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(AppFavoriteIcon)),
        isSemantics(hasToggledState: true, isToggled: false),
      );
      await tester.tap(find.byType(AppFavoriteIcon));
      expect(next, isTrue);

      await pumpComponent(tester, icon(true));
      await tester.pump(const Duration(milliseconds: 60));
      final scale = tester
          .widget<ScaleTransition>(
            find
                .descendant(
                  of: find.byType(AppStateIcon),
                  matching: find.byType(ScaleTransition),
                )
                .first,
          )
          .scale
          .value;
      expect(scale, greaterThan(1));
      await tester.pumpAndSettle();
      expect(find.byIcon(AppIcons.heart.fill), findsOneWidget);
      handle.dispose();
    });

    testWidgets('should not pop when turned off nor under reduce motion', (
      tester,
    ) async {
      Widget icon(bool selected) =>
          AppFavoriteIcon(selected: selected, onChanged: (_) {});
      await pumpComponent(tester, icon(false), reduceMotion: true);
      await pumpComponent(tester, icon(true), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('AppStatusDot', () {
    testWidgets('should pulse only when live', (tester) async {
      await pumpComponent(tester, const AppStatusDot(label: 'Pago'));
      expect(find.byType(LivePulse), findsNothing);
      expect(find.textContaining('Pago'), findsOneWidget);

      await pumpComponent(
        tester,
        const AppStatusDot(label: 'Ao vivo', live: true),
      );
      expect(find.byType(LivePulse), findsOneWidget);
    });
  });
}
