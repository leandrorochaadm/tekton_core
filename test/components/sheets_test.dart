import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../motion/motion_test_utils.dart' show expectSettledAtOnce, recordHaptics;
import '../screens/screen_test_utils.dart' show altPalette, pumpScreen;
import 'component_test_utils.dart';

void main() {
  Future<BuildContext> pumpHost(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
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
      brightness: brightness,
      textScale: textScale,
      reduceMotion: reduceMotion,
      platform: platform,
    );
    return captured;
  }

  Widget sheetBody(BuildContext context) => const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(title: 'Filtros', subtitle: 'Escolha o período'),
          Padding(
            padding: EdgeInsets.all(24),
            child: Text('Conteúdo do filtro'),
          ),
        ],
      );

  testWidgets('should render sheet and dialog in light and dark at 1 and 2', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        final context = await pumpHost(
          tester,
          brightness: brightness,
          textScale: scale,
        );
        unawaited(showAppBottomSheet<void>(context, builder: sheetBody));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Navigator.of(context).pop();
        await tester.pumpAndSettle();

        unawaited(
          showAppConfirmDialog(
            context,
            title: 'Apagar a despesa?',
            message: 'Ela sai de todos os relatórios.',
            confirmLabel: 'Apagar',
            destructive: true,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$brightness $scale');
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
      }
    }
  });

  group('showAppBottomSheet', () {
    testWidgets('should show the handle and close from the header', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      unawaited(showAppBottomSheet<void>(context, builder: sheetBody));
      await tester.pumpAndSettle();
      expect(find.text('Conteúdo do filtro'), findsOneWidget);
      expect(
        tester.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle,
        isTrue,
      );
      expect(
        find.bySemanticsLabel('Filtros'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();
      expect(find.text('Conteúdo do filtro'), findsNothing);
    });

    testWidgets('should use the iOS text close button on iOS', (tester) async {
      final context = await pumpHost(tester, platform: TargetPlatform.iOS);
      await tester.pumpAndSettle();
      unawaited(showAppBottomSheet<void>(context, builder: sheetBody));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(CupertinoButton, 'Fechar'), findsOneWidget);
    });

    testWidgets('should open at once under reduce motion', (tester) async {
      final context = await pumpHost(tester, reduceMotion: true);
      unawaited(showAppBottomSheet<void>(context, builder: sheetBody));
      await tester.pump();
      await tester.pump();
      expect(find.text('Conteúdo do filtro'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('showAppConfirmDialog', () {
    testWidgets('should return true on the verb and false on cancel', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      final yes = showAppConfirmDialog(
        context,
        title: 'Apagar a despesa?',
        confirmLabel: 'Apagar',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar'));
      await tester.pumpAndSettle();
      expect(await yes, isTrue);

      final no = showAppConfirmDialog(
        context,
        title: 'Apagar a despesa?',
        confirmLabel: 'Apagar',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(await no, isFalse);
    });

    testWidgets('should lock while running, show the done verb, then close', (tester) async {
      final context = await pumpHost(tester);
      final completer = Completer<void>();
      var calls = 0;
      final result = showAppConfirmDialog(
        context,
        title: 'Apagar a despesa?',
        confirmLabel: 'Apagar',
        doneLabel: 'Apagado',
        destructive: true,
        onConfirm: () {
          calls++;
          return completer.future;
        },
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar'));
      await tester.pump();
      await tester.tap(find.text('Apagar'), warnIfMissed: false);
      await tester.pump();
      expect(calls, 1);
      final cancel = tester.widget<TextButton>(
        find.descendant(
          of: find.widgetWithText(AppButton, 'Cancelar'),
          matching: find.byType(TextButton),
        ),
      );
      expect(cancel.onPressed, isNull);

      completer.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Apagado'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.text('Apagar a despesa?'), findsNothing);
      expect(await result, isTrue);
    });

    testWidgets('should keep the dialog open and show the error inside', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      unawaited(
        showAppConfirmDialog(
          context,
          title: 'Apagar a despesa?',
          confirmLabel: 'Apagar',
          onConfirm: () async => throw StateError('offline'),
        ),
      );
      await tester.pumpAndSettle();
      final haptics = recordHaptics(tester);
      await tester.tap(find.text('Apagar'));
      await tester.pumpAndSettle();
      expect(find.text('Apagar a despesa?'), findsOneWidget);
      expect(
        find.text('Não foi possível concluir. Tente de novo.'),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.text('Não foi possível concluir. Tente de novo.'),
          matching: find.byType(Reveal),
        ),
        findsOneWidget,
      );
      expect(haptics, contains('HapticFeedbackType.heavyImpact'));
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    });

    testWidgets('should use the iOS alert on iOS', (tester) async {
      final context = await pumpHost(tester, platform: TargetPlatform.iOS);
      await tester.pumpAndSettle();
      final result = showAppConfirmDialog(
        context,
        title: 'Apagar a despesa?',
        confirmLabel: 'Apagar',
        destructive: true,
        onConfirm: () async {},
      );
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      await tester.tap(find.text('Apagar'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);
    });

    testWidgets('confirm dialog opens with the spring on iOS', (tester) async {
      final context = await pumpHost(tester, platform: TargetPlatform.iOS);
      await tester.pumpAndSettle();
      final result = showAppConfirmDialog(
        context,
        title: 'Apagar a despesa?',
        confirmLabel: 'Apagar',
        onConfirm: () async {},
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      final scale = tester.widget<ScaleTransition>(
        find
            .ancestor(
              of: find.byType(CupertinoAlertDialog),
              matching: find.byType(ScaleTransition),
            )
            .first,
      );
      expect(scale.scale.value, isNot(1.0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);
    });
  });

  group('showAppConfirmDialog with holdLabel', () {
    const errorText = 'Não foi possível concluir. Tente de novo.';
    final holdTime = const AppMotion().hold + const Duration(milliseconds: 100);

    Future<void> hold(WidgetTester tester) async {
      final gesture = await tester.startGesture(tester.getCenter(find.text('Segure para apagar')));
      await tester.pump();
      await tester.pump(holdTime);
      await gesture.up();
    }

    Future<bool> open(
      BuildContext context, {
      bool destructive = true,
      String? doneLabel,
      AppAsyncCallback? onConfirm,
    }) =>
        showAppConfirmDialog(
          context,
          title: 'Apagar a despesa?',
          message: 'Ela sai de todos os relatórios.',
          confirmLabel: 'Apagar',
          holdLabel: 'Segure para apagar',
          destructive: destructive,
          doneLabel: doneLabel,
          onConfirm: onConfirm,
        );

    double fill(WidgetTester tester) => tester
        .widget<FractionallySizedBox>(
          find.descendant(
            of: find.byType(HoldToConfirm),
            matching: find.byType(FractionallySizedBox),
          ),
        )
        .widthFactor!;

    testWidgets('should render in light and dark at 1 and 2', (tester) async {
      await expectRendersEverywhere(
        tester,
        () => const _OpenOnStart(),
        scroll: false,
      );
      expect(find.byType(HoldToConfirm), findsWidgets);
    });

    testWidgets('should not confirm on a short press', (tester) async {
      final context = await pumpHost(tester);
      var done = false;
      unawaited(open(context).then((_) => done = true));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(tester.getCenter(find.text('Segure para apagar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(fill(tester), greaterThan(0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(fill(tester), 0);
      expect(find.text('Apagar a despesa?'), findsOneWidget);
      expect(done, isFalse);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    });

    testWidgets('should confirm after holding', (tester) async {
      final context = await pumpHost(tester);
      final result = open(context);
      await tester.pumpAndSettle();
      final haptics = recordHaptics(tester);
      await hold(tester);
      await tester.pumpAndSettle();
      expect(find.text('Apagar a despesa?'), findsNothing);
      expect(await result, isTrue);
      expect(
        haptics,
        ['HapticFeedbackType.lightImpact', 'HapticFeedbackType.mediumImpact'],
      );
    });

    testWidgets('should show the spinner, then the done verb, then close', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      final completer = Completer<void>();
      final result = open(
        context,
        doneLabel: 'Apagado',
        onConfirm: () => completer.future,
      );
      await tester.pumpAndSettle();
      await hold(tester);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final cancel = tester.widget<TextButton>(
        find.descendant(
          of: find.widgetWithText(AppButton, 'Cancelar'),
          matching: find.byType(TextButton),
        ),
      );
      expect(cancel.onPressed, isNull);

      completer.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Apagado'), findsOneWidget);
      expect(find.byType(SuccessCheck), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.text('Apagar a despesa?'), findsNothing);
      expect(await result, isTrue);
    });

    testWidgets('should show the error inside the dialog after a hold', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      unawaited(open(context, onConfirm: () async => throw StateError('x')));
      await tester.pumpAndSettle();
      final haptics = recordHaptics(tester);
      await hold(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final shake = tester.widget<ShakeOnError>(
        find
            .ancestor(
              of: find.text('Ela sai de todos os relatórios.'),
              matching: find.byType(ShakeOnError),
            )
            .first,
      );
      expect(shake.trigger, isNotNull);
      expect(shake.haptic, AppHaptic.error);
      await tester.pumpAndSettle();
      expect(find.text('Apagar a despesa?'), findsOneWidget);
      expect(find.text(errorText), findsOneWidget);
      expect(
        find.ancestor(of: find.text(errorText), matching: find.byType(Reveal)),
        findsOneWidget,
      );
      expect(find.byType(HoldToConfirm), findsOneWidget);
      expect(haptics, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.heavyImpact',
      ]);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    });

    testWidgets('should settle at once under reduce motion after a failure', (
      tester,
    ) async {
      final context = await pumpHost(tester, reduceMotion: true);
      unawaited(open(context, onConfirm: () async => throw StateError('x')));
      await tester.pump();
      await tester.pump();
      final haptics = recordHaptics(tester);
      await hold(tester);
      await tester.pump();
      await expectSettledAtOnce(tester);
      expect(find.text(errorText), findsOneWidget);
      expect(haptics, contains('HapticFeedbackType.heavyImpact'));
    });

    testWidgets('should read confirmLabel and confirm by semantics tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final context = await pumpHost(tester);
      final result = open(context);
      await tester.pumpAndSettle();
      expect(find.text('Apagar'), findsNothing);
      expect(find.text('Segure para apagar'), findsOneWidget);
      final node = find.semantics.byLabel('Apagar');
      expect(node, findsOne);
      tester.semantics.tap(node);
      await tester.pumpAndSettle();
      expect(await result, isTrue);
      handle.dispose();
    });

    testWidgets('should hold inside the iOS alert content', (tester) async {
      final context = await pumpHost(tester, platform: TargetPlatform.iOS);
      await tester.pumpAndSettle();
      final result = open(context, onConfirm: () async {});
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      expect(find.byType(CupertinoDialogAction), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CupertinoAlertDialog),
          matching: find.byType(HoldToConfirm),
        ),
        findsOneWidget,
      );
      await hold(tester);
      await tester.pumpAndSettle();
      expect(await result, isTrue);
    });

    testWidgets('should shake the iOS content when the hold fails', (
      tester,
    ) async {
      final context = await pumpHost(tester, platform: TargetPlatform.iOS);
      await tester.pumpAndSettle();
      unawaited(open(context, onConfirm: () async => throw StateError('x')));
      await tester.pumpAndSettle();
      final haptics = recordHaptics(tester);
      await hold(tester);
      await tester.pumpAndSettle();
      expect(find.text(errorText), findsOneWidget);
      expect(find.byType(HoldToConfirm), findsOneWidget);
      expect(haptics.last, 'HapticFeedbackType.heavyImpact');
    });

    testWidgets('should take the hold colors from the theme', (tester) async {
      final fills = <Color>[];
      for (final palette in [TektonPalette.financialSober, altPalette]) {
        late BuildContext captured;
        await pumpScreen(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) {
                captured = context;
                return const SizedBox.expand();
              },
            ),
          ),
          palette: palette,
        );
        unawaited(open(captured, destructive: false));
        await tester.pumpAndSettle();
        final holdButton = find.byType(HoldToConfirm);
        final background = tester
            .widget<ColoredBox>(
              find.descendant(of: holdButton, matching: find.byType(ColoredBox)).first,
            )
            .color;
        final expected = tester.element(holdButton).tone(AppTone.info);
        expect(background, expected.container);
        expect(
          expected.container,
          AppTheme.lightOf(palette).colorScheme.primaryContainer,
        );
        fills.add(background);
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
      }
      expect(fills.first, isNot(fills.last));
    });
  });
}

/// Opens a hold confirm dialog on its first frame, closing any dialog left from a previous pump.
class _OpenOnStart extends StatefulWidget {
  const _OpenOnStart();

  @override
  State<_OpenOnStart> createState() => _OpenOnStartState();
}

class _OpenOnStartState extends State<_OpenOnStart> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      showAppConfirmDialog(
        context,
        title: 'Apagar a despesa?',
        message: 'Ela sai de todos os relatórios.',
        confirmLabel: 'Apagar',
        holdLabel: 'Segure para apagar',
        destructive: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
