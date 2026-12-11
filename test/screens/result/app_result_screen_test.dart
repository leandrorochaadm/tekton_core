import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screen_test_utils.dart';

void main() {
  const title = 'Pagamento feito';
  const message = 'Seu comprovante foi enviado por e-mail.';

  Widget screen({
    AppFeedbackType type = AppFeedbackType.success,
    String? message,
    Widget? illustration,
    Widget? details,
    AppAsyncCallback? onPrimary,
    String? secondaryLabel,
    AppAsyncCallback? onSecondary,
    VoidCallback? onClose,
  }) {
    return AppResultScreen(
      type: type,
      title: title,
      message: message,
      illustration: illustration,
      details: details,
      primaryLabel: 'Continuar',
      onPrimary: onPrimary ?? () async {},
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary,
      onClose: onClose,
    );
  }

  /// Records the light impacts asked to the platform (buttons use a selection click instead).
  List<MethodCall> recordLightImpacts(WidgetTester tester) {
    final calls = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate' &&
          call.arguments == 'HapticFeedbackType.lightImpact') {
        calls.add(call);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    return calls;
  }

  Finder liveRegion() => find.ancestor(
        of: find.text(title),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
      );

  testWidgets('should show check and haptic once when type is success',
      (tester) async {
    final impacts = recordLightImpacts(tester);

    await pumpScreen(tester, screen());
    await tester.pumpAndSettle();
    await pumpScreen(tester, screen());
    await tester.pumpAndSettle();
    expect(impacts, hasLength(1));
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();

    expect(find.byType(SuccessCheck), findsOneWidget);
    expect(find.text(title), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    // The success haptic played once; the second one is the button's own press tick.
    expect(impacts, hasLength(2));
  });

  testWidgets('should not vibrate when type is not success', (tester) async {
    final impacts = recordLightImpacts(tester);

    for (final type in [
      AppFeedbackType.error,
      AppFeedbackType.warning,
      AppFeedbackType.info,
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, screen(type: type));
      await tester.pumpAndSettle();
    }

    expect(impacts, isEmpty);
  });

  testWidgets('should use tone of type for error, warning and info',
      (tester) async {
    final expected = {
      AppFeedbackType.error: (AppTone.danger, AppIcons.error.regular, true),
      AppFeedbackType.warning: (
        AppTone.warning,
        AppIcons.warning.regular,
        true
      ),
      AppFeedbackType.info: (AppTone.info, AppIcons.info.regular, false),
    };

    for (final MapEntry(key: type, value: (tone, icon, announced))
        in expected.entries) {
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, screen(type: type));
      await tester.pumpAndSettle();

      final tile = tester.widget<AppIconTile>(find.byType(AppIconTile));
      expect(tile.tone, tone, reason: '$type');
      expect(tile.icon, icon, reason: '$type');
      expect(find.byType(SuccessCheck), findsNothing, reason: '$type');
      expect(
        liveRegion(),
        announced ? findsOneWidget : findsNothing,
        reason: '$type',
      );
    }
  });

  testWidgets('should not mark title as live region for success and info',
      (tester) async {
    for (final type in [AppFeedbackType.success, AppFeedbackType.info]) {
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, screen(type: type));
      await tester.pumpAndSettle();

      expect(liveRegion(), findsNothing, reason: '$type');
    }
  });

  testWidgets('should show message only when given', (tester) async {
    await pumpScreen(tester, screen(message: message));
    await tester.pumpAndSettle();
    expect(find.text(message), findsOneWidget);

    await pumpScreen(tester, screen());
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('should show illustration instead of icon', (tester) async {
    const art = SizedBox(key: Key('art'), width: 80, height: 80);

    for (final type in [AppFeedbackType.success, AppFeedbackType.error]) {
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, screen(type: type, illustration: art));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('art')), findsOneWidget, reason: '$type');
      expect(find.byType(SuccessCheck), findsNothing, reason: '$type');
      expect(find.byType(AppIconTile), findsNothing, reason: '$type');
    }
  });

  testWidgets('should place details between message and actions',
      (tester) async {
    await pumpScreen(
      tester,
      screen(message: message, details: const Text('Comprovante')),
    );
    await tester.pumpAndSettle();

    final detailsY = tester.getCenter(find.text('Comprovante')).dy;
    expect(detailsY, greaterThan(tester.getCenter(find.text(message)).dy));
    expect(detailsY, lessThan(tester.getCenter(find.byType(AppButton)).dy));
  });

  testWidgets('should keep the action at the bottom when there is room',
      (tester) async {
    await pumpScreen(tester, screen());
    await tester.pumpAndSettle();

    final height = tester.getSize(find.byType(Scaffold)).height;
    expect(
      tester.getBottomLeft(find.byType(AppButton)).dy,
      height - AppSpacing.s24,
    );
  });

  testWidgets('should call onPrimary once when tapped twice while busy',
      (tester) async {
    final pending = Completer<void>();
    var calls = 0;
    await pumpScreen(
      tester,
      screen(
        onPrimary: () {
          calls++;
          return pending.future;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppButton));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));

    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('should call onSecondary and onClose when tapped',
      (tester) async {
    var secondary = 0;
    var closed = 0;
    await pumpScreen(
      tester,
      screen(
        secondaryLabel: 'Ver comprovante',
        onSecondary: () async => secondary++,
        onClose: () => closed++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver comprovante'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();

    expect(secondary, 1);
    expect(closed, 1);
  });

  testWidgets('should hide secondary and close when not given', (tester) async {
    await pumpScreen(tester, screen());
    await tester.pumpAndSettle();

    expect(find.byType(AppButton), findsOneWidget);
    expect(find.byType(AppIconButton), findsNothing);
  });

  testWidgets('should hide secondary when its callback is null',
      (tester) async {
    await pumpScreen(tester, screen(secondaryLabel: 'Ver comprovante'));
    await tester.pumpAndSettle();

    expect(find.text('Ver comprovante'), findsNothing);
    expect(find.byType(AppButton), findsOneWidget);
  });

  testWidgets('should render with both palettes at 2.0 text scale',
      (tester) async {
    Widget build() => screen(
          message: message,
          details: const Text('Comprovante número 123456'),
          secondaryLabel: 'Ver comprovante',
          onSecondary: () async {},
          onClose: () {},
        );

    await expectScreenEverywhere(tester, build);

    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final brightness in Brightness.values) {
        await pumpScreen(
          tester,
          build(),
          palette: palette,
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expectPrimaryFromTheme(tester, palette, brightness);
      }
    }
  });

  testWidgets('should not animate when reduce motion is on', (tester) async {
    await pumpScreen(tester, screen(message: message), reduceMotion: true);
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.byType(SuccessCheck), findsOneWidget);
    final fade = tester.widget<FadeTransition>(
      find
          .descendant(
            of: find.byType(Reveal),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(fade.opacity.value, 1);
  });
}
