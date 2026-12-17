import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../motion/motion_test_utils.dart' show expectSettledAtOnce, recordHaptics;
import '../screens/screen_test_utils.dart' show altPalette;
import 'component_test_utils.dart';

void main() {
  tearDown(hideAppToast);

  Widget gallery() => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            AppEmptyState(
              title: 'Nenhuma despesa em outubro',
              message: 'As despesas que você lançar aparecem aqui.',
              actionLabel: 'Lançar despesa',
              onAction: () {},
            ),
            AppErrorState(onRetry: () {}),
            for (final type in AppFeedbackType.values)
              AppBanner(
                type: type,
                title: 'Sem internet',
                message: 'Os dados podem estar desatualizados.',
                actionLabel: 'Tentar de novo',
                onAction: () {},
                onDismiss: () {},
              ),
            AppBanner(
              tone: AppTone.neutral,
              icon: AppIcons.inbox.regular,
              announce: false,
              title: 'Pontos da semana',
              message: 'Os pontos entram na conta até sexta-feira.',
              actionLabel: 'Ver regras',
              onAction: () {},
              actionKey: const Key('rules'),
            ),
            const AppLoadingList(itemCount: 2),
          ],
        ),
      );

  testWidgets('should render in light and dark at text scale 1 and 2', (
    tester,
  ) async {
    await expectRendersEverywhere(tester, gallery);
  });

  group('AppEmptyState', () {
    testWidgets('should rise in once and run its action', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        AppEmptyState(
          title: 'Nada por aqui',
          actionLabel: 'Adicionar',
          onAction: () => taps++,
        ),
      );
      expect(find.byType(Reveal), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adicionar'));
      expect(taps, 1);
    });

    testWidgets('should appear at once under reduce motion', (tester) async {
      await pumpComponent(
        tester,
        const AppEmptyState(title: 'Nada por aqui'),
        reduceMotion: true,
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should stay centered when there is room', (tester) async {
      await pumpComponent(
        tester,
        const SizedBox(
          key: Key('box'),
          height: 600,
          child: AppEmptyState(title: 'Nada por aqui'),
        ),
        scroll: false,
        reduceMotion: true,
      );
      await tester.pump();

      final box = tester.getRect(find.byKey(const Key('box')));
      final content = tester.getRect(
        find
            .descendant(
              of: find.byType(AppEmptyState),
              matching: find.byType(Column),
            )
            .first,
      );
      expect(content.center.dy, closeTo(box.center.dy, 1));
      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(AppEmptyState),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.maxScrollExtent, 0);
    });

    testWidgets('should show illustration instead of icon', (tester) async {
      var retries = 0;
      await pumpComponent(
        tester,
        AppErrorState(
          onRetry: () => retries++,
          illustration: const AppLivingIllustration(
            icon: Icons.error,
            tone: AppTone.danger,
          ),
        ),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppLivingIllustration), findsOneWidget);
      expect(find.byIcon(AppIcons.cloudOff.regular), findsNothing);
      await tester.tap(find.text('Tentar de novo'));
      expect(retries, 1);
    });

    testWidgets('should keep default icon without illustration', (
      tester,
    ) async {
      await pumpComponent(tester, AppErrorState(onRetry: () {}));
      await tester.pumpAndSettle();
      expect(find.byType(AppLivingIllustration), findsNothing);
      expect(find.byIcon(AppIcons.cloudOff.regular), findsOneWidget);
    });

    testWidgets('should scroll at 200% text in a short space', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        SizedBox(
          height: 200,
          child: AppEmptyState(
            title: 'Nenhuma despesa em outubro',
            message: 'Toque em adicionar para lançar a primeira.',
            actionLabel: 'Adicionar',
            onAction: () => taps++,
          ),
        ),
        scroll: false,
        textScale: 2,
        reduceMotion: true,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(AppEmptyState),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));

      await tester.ensureVisible(find.text('Adicionar'));
      await tester.pump();
      await tester.tap(find.text('Adicionar'));
      expect(taps, 1);
    });

    testWidgets('should not add a scroll view inside a scrolling parent', (
      tester,
    ) async {
      await pumpComponent(tester, const AppEmptyState(title: 'Nada por aqui'));

      expect(
        find.descendant(
          of: find.byType(AppEmptyState),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
      );
    });
  });

  group('AppErrorState', () {
    testWidgets('should retry with the default pt-BR texts', (tester) async {
      var retries = 0;
      await pumpComponent(tester, AppErrorState(onRetry: () => retries++));
      await tester.pumpAndSettle();
      expect(find.text('Não foi possível carregar'), findsOneWidget);
      await tester.tap(find.text('Tentar de novo'));
      expect(retries, 1);
    });

    testWidgets('should scroll at 200% text in a short space', (tester) async {
      await pumpComponent(
        tester,
        SizedBox(height: 200, child: AppErrorState(onRetry: () {})),
        scroll: false,
        textScale: 2,
        reduceMotion: true,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(AppErrorState),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
    });
  });

  group('AppBanner', () {
    testWidgets('should close with the button and collapse', (tester) async {
      final handle = tester.ensureSemantics();
      var dismissed = 0;
      await pumpComponent(
        tester,
        AppBanner(
          message: 'Sem internet',
          type: AppFeedbackType.warning,
          onDismiss: () => dismissed++,
        ),
      );
      expect(find.text('Sem internet'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Sem internet')),
        isSemantics(isLiveRegion: true),
      );
      await tester.tap(find.byTooltip('Fechar aviso'));
      await tester.pumpAndSettle();
      expect(dismissed, 1);
      expect(find.text('Sem internet'), findsNothing);
      handle.dispose();
    });

    testWidgets('should wrap the close button in a PressScale', (tester) async {
      var dismissed = 0;
      await pumpComponent(
        tester,
        AppBanner(message: 'Sem internet', onDismiss: () => dismissed++),
      );
      expect(
        find.ancestor(
          of: find.byTooltip('Fechar aviso'),
          matching: find.byType(PressScale),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Fechar aviso'));
      await tester.pumpAndSettle();
      expect(dismissed, 1);
    });

    testWidgets('should show and hide at once under reduce motion', (
      tester,
    ) async {
      Widget banner(bool visible) => AppBanner(message: 'Sem internet', visible: visible);
      await pumpComponent(tester, banner(false), reduceMotion: true);
      expect(find.text('Sem internet'), findsNothing);
      await pumpComponent(tester, banner(true), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('Sem internet'), findsOneWidget);
    });
  });

  group('AppBanner overrides', () {
    BoxDecoration bannerDecoration(WidgetTester tester) => tester
        .widget<Container>(
          find
              .descendant(
                of: find.byType(AppBanner),
                matching: find.byType(Container),
              )
              .first,
        )
        .decoration! as BoxDecoration;

    testWidgets('should use tone and icon overrides', (tester) async {
      final icon = AppIcons.inbox.regular;
      await pumpComponent(
        tester,
        AppBanner(
          message: 'Os pontos entram até sexta-feira.',
          type: AppFeedbackType.error,
          tone: AppTone.neutral,
          icon: icon,
        ),
      );
      final scheme = AppTheme.light.colorScheme;
      expect(bannerDecoration(tester).color, scheme.surfaceContainerHighest);
      final shown = tester.widget<Icon>(find.byIcon(icon));
      expect(shown.color, scheme.onSurfaceVariant);
      expect(find.byType(IconSwap), findsOneWidget);
    });

    testWidgets('should put actionKey on the action button', (tester) async {
      final haptics = recordHaptics(tester);
      var taps = 0;
      await pumpComponent(
        tester,
        AppBanner(
          message: 'Sem internet',
          actionLabel: 'Tentar de novo',
          onAction: () => taps++,
          actionKey: const Key('retry'),
        ),
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('retry')),
          matching: find.text('Tentar de novo'),
        ),
        findsOneWidget,
      );
      expect(tester.widget(find.byKey(const Key('retry'))), isA<AppButton>());
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('retry')),
          matching: find.text('Tentar de novo'),
        ),
      );
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(haptics, hasLength(1));
    });

    testWidgets('should not be a live region when announce is false', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        const AppBanner(message: 'Aviso fixo', announce: false),
      );
      expect(
        tester.getSemantics(find.text('Aviso fixo')),
        isSemantics(isLiveRegion: false),
      );
      handle.dispose();
    });

    testWidgets('should reveal a late action', (tester) async {
      final haptics = recordHaptics(tester);
      Widget banner({required bool withAction}) => AppBanner(
            message: 'Sincronizando',
            actionLabel: withAction ? 'Ver detalhes' : null,
            onAction: withAction ? () {} : null,
          );
      await pumpComponent(tester, banner(withAction: false));
      await tester.pumpAndSettle();
      expect(find.text('Ver detalhes'), findsNothing);
      final before = tester.getSize(find.byType(AppBanner)).height;

      await pumpComponent(tester, banner(withAction: true));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 60));
      final growing = tester.getSize(find.byType(AppBanner)).height;
      await tester.pumpAndSettle();
      final after = tester.getSize(find.byType(AppBanner)).height;
      expect(growing, greaterThan(before));
      expect(growing, lessThan(after));
      expect(find.text('Ver detalhes'), findsOneWidget);

      await pumpComponent(tester, banner(withAction: false));
      await tester.pumpAndSettle();
      expect(find.text('Ver detalhes'), findsNothing);
      expect(tester.getSize(find.byType(AppBanner)).height, before);
      expect(haptics, isEmpty);
    });

    testWidgets('should not animate the first action', (tester) async {
      await pumpComponent(
        tester,
        AppBanner(
          message: 'Sem internet',
          actionLabel: 'Tentar',
          onAction: () {},
        ),
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('Tentar'), findsOneWidget);
    });

    testWidgets('should cross-fade a new icon', (tester) async {
      Widget banner(IconData icon) => AppBanner(message: 'Sincronizando', icon: icon);
      await pumpComponent(tester, banner(AppIcons.inbox.regular));
      await tester.pumpAndSettle();
      await pumpComponent(tester, banner(AppIcons.cloudOff.regular));
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.byIcon(AppIcons.inbox.regular), findsOneWidget);
      expect(find.byIcon(AppIcons.cloudOff.regular), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byIcon(AppIcons.inbox.regular), findsNothing);
    });

    testWidgets('should change icon and action at once under reduce motion', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      await pumpComponent(
        tester,
        AppBanner(message: 'Sincronizando', icon: AppIcons.inbox.regular),
        reduceMotion: true,
      );
      await pumpComponent(
        tester,
        AppBanner(
          message: 'Sincronizando',
          icon: AppIcons.cloudOff.regular,
          actionLabel: 'Ver detalhes',
          onAction: () {},
        ),
        reduceMotion: true,
      );
      await expectSettledAtOnce(tester);
      expect(find.byIcon(AppIcons.inbox.regular), findsNothing);
      expect(find.text('Ver detalhes'), findsOneWidget);
      expect(haptics, isEmpty);
    });

    testWidgets('should take colors from the theme', (tester) async {
      final containers = <Color?>[];
      for (final palette in [TektonPalette.financialSober, altPalette]) {
        final theme = AppTheme.lightOf(palette);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(body: AppBanner(message: 'Sem internet')),
          ),
        );
        await tester.pumpAndSettle();
        final decoration = bannerDecoration(tester);
        expect(decoration.color, theme.colorScheme.primaryContainer);
        final icon = tester.widget<Icon>(
          find.descendant(
            of: find.byType(IconSwap),
            matching: find.byType(Icon),
          ),
        );
        expect(icon.color, theme.colorScheme.primary);
        containers.add(decoration.color);
      }
      expect(containers.first, isNot(containers.last));
    });
  });

  group('showAppToast', () {
    Future<BuildContext> pumpHost(
      WidgetTester tester, {
      bool reduceMotion = false,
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
      );
      return captured;
    }

    testWidgets('should slide in and close by itself', (tester) async {
      final context = await pumpHost(tester);
      showAppToast(context, 'Despesa salva', type: AppFeedbackType.success);
      await tester.pump();
      expect(find.text('Despesa salva'), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Despesa salva'), findsNothing);
    });

    testWidgets('should keep only one toast at a time', (tester) async {
      final context = await pumpHost(tester);
      showAppToast(context, 'Primeiro');
      await tester.pump();
      showAppToast(context, 'Segundo');
      await tester.pump();
      expect(find.text('Primeiro'), findsNothing);
      expect(find.text('Segundo'), findsOneWidget);
    });

    testWidgets('should run the action and close', (tester) async {
      final context = await pumpHost(tester);
      var undone = 0;
      showAppToast(
        context,
        'Despesa apagada',
        actionLabel: 'Desfazer',
        onAction: () => undone++,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Despesa apagada'), findsNothing);
    });

    testWidgets('should wrap the action in a PressScale and call it once', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      var undone = 0;
      showAppToast(
        context,
        'Despesa apagada',
        actionLabel: 'Desfazer',
        onAction: () => undone++,
      );
      await tester.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.text('Desfazer'),
          matching: find.byType(PressScale),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(undone, 1);
    });

    testWidgets('should close on a swipe down', (tester) async {
      final context = await pumpHost(tester);
      showAppToast(context, 'Despesa salva');
      await tester.pumpAndSettle();
      await tester.drag(find.text('Despesa salva'), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(find.text('Despesa salva'), findsNothing);
    });

    testWidgets('should appear and leave at once under reduce motion', (
      tester,
    ) async {
      final context = await pumpHost(tester, reduceMotion: true);
      showAppToast(context, 'Despesa salva');
      await tester.pump();
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('Despesa salva'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
      expect(find.text('Despesa salva'), findsNothing);
    });
  });

  group('AppLoadingList', () {
    testWidgets('should match the list row geometry and read as loading', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(tester, const AppLoadingList(itemCount: 3));
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
      final leading = tester.getSize(find.byType(SkeletonBox).first);
      expect(leading, const Size.square(AppSizes.listTileLeading));
      final rows = find.descendant(
        of: find.byType(AppLoadingList),
        matching: find.byWidgetPredicate(
          (w) => w is ConstrainedBox && w.constraints.minHeight == AppSizes.listTile,
        ),
      );
      expect(rows, findsNWidgets(3));
      handle.dispose();
    });
  });
}
