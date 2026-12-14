import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'component_test_utils.dart';

void main() {
  group('AppThemeModeSelector', () {
    testWidgets('should render in light and dark at text scale 1 and 2',
        (tester) async {
      await expectRendersEverywhere(
        tester,
        () => AppThemeModeSelector(value: ThemeMode.system, onChanged: (_) {}),
      );
    });

    testWidgets('should show the pt-BR labels and pick a mode', (tester) async {
      final handle = tester.ensureSemantics();
      ThemeMode? picked;
      await pumpComponent(
        tester,
        AppThemeModeSelector(
          value: ThemeMode.system,
          onChanged: (mode) => picked = mode,
        ),
      );
      expect(find.text('Claro'), findsOneWidget);
      expect(find.text('Escuro'), findsOneWidget);
      expect(
        find.text('Automático'),
        findsOneWidget,
      );

      await tester.tap(find.text('Escuro'));
      expect(picked, ThemeMode.dark);
      expect(
        tester.getSemantics(find.byKey(const ValueKey(ThemeMode.system))),
        isSemantics(
          isChecked: true,
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('should fill the icon of the chosen mode only', (tester) async {
      await pumpComponent(
        tester,
        AppThemeModeSelector(value: ThemeMode.dark, onChanged: (_) {}),
      );
      expect(find.byIcon(AppIcons.themeDark.fill), findsOneWidget);
      expect(find.byIcon(AppIcons.themeLight.regular), findsOneWidget);
      expect(find.byIcon(AppIcons.themeAuto.regular), findsOneWidget);
    });

    testWidgets(
        'should pop the icon of the new choice and show it at once under reduce motion',
        (
      tester,
    ) async {
      Widget selector(ThemeMode mode) =>
          AppThemeModeSelector(value: mode, onChanged: (_) {});
      // The pop's own rotate + scale are the first two transforms under CelebratePop (IconSwap has its own).
      bool darkIconAtRest() => tester
          .widgetList<Transform>(
            find.descendant(
              of: find.ancestor(
                of: find.byIcon(AppIcons.themeDark.fill),
                matching: find.byType(CelebratePop),
              ),
              matching: find.byType(Transform),
            ),
          )
          .take(2)
          .every((t) => t.transform.isIdentity());

      await pumpComponent(tester, selector(ThemeMode.light));
      await pumpComponent(tester, selector(ThemeMode.dark));
      await tester.pump(const Duration(milliseconds: 150));
      expect(darkIconAtRest(), isFalse, reason: 'the chosen icon is mid-hop');
      await tester.pumpAndSettle();
      expect(darkIconAtRest(), isTrue);

      await pumpComponent(
        tester,
        selector(ThemeMode.light),
        reduceMotion: true,
      );
      await pumpComponent(tester, selector(ThemeMode.dark), reduceMotion: true);
      await tester.pump(const Duration(milliseconds: 150));
      expect(darkIconAtRest(), isTrue, reason: 'no hop under reduce motion');
    });

    testWidgets('should accept custom labels', (tester) async {
      await pumpComponent(
        tester,
        AppThemeModeSelector(
          value: ThemeMode.light,
          onChanged: (_) {},
          labelOf: (mode) => switch (mode) {
            ThemeMode.light => 'Dia',
            ThemeMode.dark => 'Noite',
            ThemeMode.system => 'Sistema',
          },
        ),
      );
      expect(find.text('Noite'), findsOneWidget);
      expect(find.text('Escuro'), findsNothing);
    });

    testWidgets('should drive MaterialApp.themeMode through the controller',
        (tester) async {
      final controller = ThemeModeController(store: _MemoryStore());
      await tester.pumpWidget(
        ValueListenableBuilder<ThemeMode>(
          valueListenable: controller,
          builder: (context, mode, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            home: Scaffold(
              body: AppThemeModeSelector(
                value: mode,
                onChanged: controller.select,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Escuro'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(
          tester.element(find.text('Escuro')),
        ).brightness,
        Brightness.dark,
      );
    });
  });
}

class _MemoryStore implements ThemeModeStore {
  ThemeMode? saved;

  @override
  Future<ThemeMode?> read() async => saved;

  @override
  Future<void> write(ThemeMode mode) async => saved = mode;
}
