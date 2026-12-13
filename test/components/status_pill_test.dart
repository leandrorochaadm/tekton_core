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
          for (final tone in AppTone.values)
            AppStatusPill(label: 'Pago', tone: tone),
          const AppStatusPill(
            label: 'Ao vivo',
            tone: AppTone.danger,
            live: true,
          ),
          const AppStatusPill(
            label: 'Aguardando a confirmação do pagamento',
            tone: AppTone.warning,
            icon: Icons.schedule,
          ),
        ],
      );

  Finder pillBox() => find
      .descendant(
        of: find.byType(AppStatusPill),
        matching: find.byType(DecoratedBox),
      )
      .first;

  Transform popScale(WidgetTester tester) => tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(CelebratePop),
              matching: find.byType(Transform),
            )
            .at(1),
      );

  testWidgets('should render in light and dark at text scale 1 and 2', (
    tester,
  ) async {
    await expectRendersEverywhere(tester, gallery);
  });

  testWidgets('should show a live dot when there is no icon', (tester) async {
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Ao vivo', tone: AppTone.danger, live: true),
    );
    final dot = tester.widget<AppStatusDot>(find.byType(AppStatusDot));
    expect(dot.live, isTrue);
    expect(dot.tone, AppTone.danger);
    expect(find.byType(LivePulse), findsOneWidget);
    expect(find.text('Ao vivo'), findsOneWidget);
  });

  testWidgets('should size the icon by the label style', (tester) async {
    await pumpComponent(
      tester,
      const AppStatusPill(
        label: 'Pago',
        tone: AppTone.success,
        icon: Icons.check,
      ),
    );
    expect(find.byType(AppStatusDot), findsNothing);
    final context = tester.element(find.byType(AppStatusPill));
    final icon = tester.widget<Icon>(find.byIcon(Icons.check));
    expect(icon.size, context.text.labelLarge!.fontSize);
    expect(icon.color, context.tone(AppTone.success).onContainer);
  });

  testWidgets('should use the tone container, small radius and label style', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Pendente', tone: AppTone.warning),
    );
    final context = tester.element(find.byType(AppStatusPill));
    final tone = context.tone(AppTone.warning);
    final decoration =
        tester.widget<DecoratedBox>(pillBox()).decoration as BoxDecoration;
    expect(decoration.color, tone.container);
    expect(
      decoration.borderRadius,
      BorderRadius.circular(AppRadius.small),
    );
    final text = tester.widget<Text>(find.text('Pendente'));
    expect(text.style!.color, tone.onContainer);
    expect(text.style!.fontSize, context.text.labelLarge!.fontSize);
  });

  testWidgets('should not pop on first build', (tester) async {
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Pendente', tone: AppTone.warning),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(popScale(tester).transform, Matrix4.identity());
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should pop without haptic when tone changes', (tester) async {
    final haptics = recordHaptics(tester);
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Pendente', tone: AppTone.warning),
    );
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Pago', tone: AppTone.success),
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(popScale(tester).transform, isNot(Matrix4.identity()));
    expect(find.text('Pendente'), findsOneWidget, reason: 'old value leaving');
    expect(find.text('Pago'), findsOneWidget, reason: 'new value entering');
    await tester.pumpAndSettle();
    expect(find.text('Pendente'), findsNothing);
    expect(popScale(tester).transform, Matrix4.identity());
    expect(haptics, isEmpty);
  });

  testWidgets('should pop when only the label changes', (tester) async {
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Em análise', tone: AppTone.info),
    );
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Em revisão', tone: AppTone.info),
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(popScale(tester).transform, isNot(Matrix4.identity()));
    await tester.pumpAndSettle();
  });

  testWidgets('should change at once under reduce motion', (tester) async {
    final haptics = recordHaptics(tester);
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Pendente', tone: AppTone.warning),
      reduceMotion: true,
    );
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Pago', tone: AppTone.success),
      reduceMotion: true,
    );
    await expectSettledAtOnce(tester);
    expect(find.text('Pendente'), findsNothing);
    expect(find.text('Pago'), findsOneWidget);
    expect(haptics, isEmpty);
  });

  testWidgets('should wrap at large text scale', (tester) async {
    const label = 'Aguardando a confirmação do pagamento pelo banco';
    await pumpComponent(
      tester,
      const Padding(
        padding: EdgeInsets.all(AppSpacing.s16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AppStatusPill(
            label: label,
            tone: AppTone.warning,
            icon: Icons.schedule,
          ),
        ),
      ),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(find.text(label));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
    final lineHeight = tester.getSize(find.byIcon(Icons.schedule)).height;
    expect(
      tester.getSize(find.text(label)).height,
      greaterThan(lineHeight * 1.5),
      reason: 'the label breaks into more lines instead of being cut',
    );
  });

  testWidgets('should read the label as one node', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const AppStatusPill(label: 'Pago', tone: AppTone.success, live: true),
    );
    expect(
      tester.getSemantics(find.byType(AppStatusPill)),
      isSemantics(label: 'Pago'),
    );
    expect(find.bySemanticsLabel('Pago'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('should take colors from the theme', (tester) async {
    final backgrounds = <Color?>[];
    for (final palette in [TektonPalette.financialSober, altPalette]) {
      await pumpScreen(
        tester,
        const Scaffold(
          body: Center(
            child: AppStatusPill(label: 'Novo', tone: AppTone.info),
          ),
        ),
        palette: palette,
      );
      // The theme change animates (AnimatedTheme); wait for the final colors.
      await tester.pumpAndSettle();
      final scheme = AppTheme.lightOf(palette).colorScheme;
      final decoration =
          tester.widget<DecoratedBox>(pillBox()).decoration as BoxDecoration;
      expect(decoration.color, scheme.primaryContainer);
      expect(
        tester.widget<Text>(find.text('Novo')).style!.color,
        scheme.onPrimaryContainer,
      );
      backgrounds.add(decoration.color);
    }
    expect(backgrounds.first, isNot(backgrounds.last));
  });
}
