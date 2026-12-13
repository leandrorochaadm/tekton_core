import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../motion/motion_test_utils.dart' show recordHaptics;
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

    testWidgets('should lock while running, show the done verb, then close',
        (tester) async {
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
  });
}
