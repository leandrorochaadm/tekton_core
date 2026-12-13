import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../motion/motion_test_utils.dart';
import '../screens/screen_test_utils.dart' as screens;
import 'component_test_utils.dart';

enum _Period { day, week, month }

void main() {
  TextButton buttonOf(WidgetTester tester) => tester.widget<TextButton>(
        find.descendant(
          of: find.byType(AppButton),
          matching: find.byType(TextButton),
        ),
      );

  Widget gallery() => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 8,
          children: [
            for (final variant in AppButtonVariant.values)
              for (final size in AppButtonSize.values)
                AppButton(
                  label: 'Salvar despesa',
                  variant: variant,
                  size: size,
                  leadingIcon: Icons.add,
                  trailingIcon: Icons.chevron_right,
                  onPressed: () {},
                ),
            const AppButton(label: 'Indisponível', onPressed: null),
            AppButton(label: 'Continuar', expand: true, onPressed: () {}),
            Row(
              children: [
                for (final variant in AppIconButtonVariant.values)
                  AppIconButton(
                    icon: Icons.notifications_none,
                    tooltip: 'Notificações',
                    variant: variant,
                    badgeCount: 120,
                    onPressed: () {},
                  ),
              ],
            ),
            AppToggleButton(
              selected: true,
              onChanged: (_) {},
              icon: Icons.push_pin_outlined,
              selectedIcon: Icons.push_pin,
              tooltip: 'Fixar',
            ),
            AppSegmentedControl<_Period>(
              options: _Period.values,
              selected: _Period.week,
              labelOf: (p) => switch (p) {
                _Period.day => 'Dia',
                _Period.week => 'Semana',
                _Period.month => 'Mês',
              },
              onChanged: (_) {},
            ),
            AppFab.extended(
              icon: Icons.add,
              label: 'Nova despesa',
              onPressed: () {},
            ),
          ],
        ),
      );

  testWidgets('should render in light and dark at text scale 1 and 2', (
    tester,
  ) async {
    await expectRendersEverywhere(tester, gallery);
  });

  group('AppButton', () {
    testWidgets('should lock while the future runs and run a double tap once', (
      tester,
    ) async {
      final completer = Completer<void>();
      var calls = 0;
      await pumpComponent(
        tester,
        AppButton(
          label: 'Salvar',
          onPressed: () {
            calls++;
            return completer.future;
          },
        ),
      );

      await tester.tap(find.text('Salvar'));
      await tester.pump();
      expect(buttonOf(tester).onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Salvar'), warnIfMissed: false);
      await tester.pump();
      expect(calls, 1);

      completer.complete();
      await tester.pumpAndSettle();
      expect(buttonOf(tester).onPressed, isNotNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('should tell screen readers it is loading', (tester) async {
      final handle = tester.ensureSemantics();
      final completer = Completer<void>();
      await pumpComponent(
        tester,
        AppButton(label: 'Salvar', onPressed: () => completer.future),
      );
      expect(
        tester.getSemantics(find.byType(TextButton)),
        isSemantics(label: 'Salvar', isButton: true, isEnabled: true),
      );

      await tester.tap(find.text('Salvar'));
      await tester.pump();
      expect(
        tester.getSemantics(find.byType(TextButton)),
        isSemantics(label: 'Salvar', value: 'Carregando'),
      );
      completer.complete();
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('should show the check and success label, then go back', (
      tester,
    ) async {
      var done = 0;
      await pumpComponent(
        tester,
        AppButton(
          label: 'Salvar',
          showSuccess: true,
          successLabel: 'Salvo',
          onSuccessDone: () => done++,
          onPressed: () async {},
        ),
      );

      await tester.tap(find.text('Salvar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SuccessCheck), findsOneWidget);
      expect(find.text('Salvo'), findsOneWidget);
      expect(buttonOf(tester).onPressed, isNull);
      expect(done, 0);

      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.byType(SuccessCheck), findsNothing);
      expect(buttonOf(tester).onPressed, isNotNull);
      expect(done, 1);
    });

    testWidgets('should shake and hand the error over when the future fails', (
      tester,
    ) async {
      Object? received;
      await pumpComponent(
        tester,
        AppButton(
          label: 'Salvar',
          onError: (error, _) => received = error,
          onPressed: () async => throw StateError('offline'),
        ),
      );

      await tester.tap(find.text('Salvar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(received, isA<StateError>());
      final shifted = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(ShakeOnError),
              matching: find.byType(Transform),
            ),
          )
          .any((t) => t.transform.getTranslation().x.abs() > 0.1);
      expect(shifted, isTrue);
      await tester.pumpAndSettle();
      expect(buttonOf(tester).onPressed, isNotNull);
    });

    testWidgets('should settle at once under reduce motion after success', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        AppButton(
          label: 'Salvar',
          showSuccess: true,
          onPressed: () async {},
        ),
        reduceMotion: true,
      );
      await tester.tap(find.text('Salvar'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(SuccessCheck), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump();
      expect(find.byType(SuccessCheck), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should draw dangerText as a text button in the error color',
        (tester) async {
      await pumpComponent(
        tester,
        AppButton(
          label: 'Apagar conta',
          variant: AppButtonVariant.dangerText,
          onPressed: () {},
        ),
      );
      final context = tester.element(find.byType(AppButton));
      final colors = Theme.of(context).colorScheme;
      final style = buttonOf(tester).style!;
      expect(style.backgroundColor!.resolve({}), Colors.transparent);
      expect(style.foregroundColor!.resolve({}), colors.error);
      expect(style.side, isNull);
    });

    testWidgets('should keep the double-tap lock on dangerText', (
      tester,
    ) async {
      final completer = Completer<void>();
      var calls = 0;
      await pumpComponent(
        tester,
        AppButton(
          label: 'Apagar conta',
          variant: AppButtonVariant.dangerText,
          onPressed: () {
            calls++;
            return completer.future;
          },
        ),
      );

      await tester.tap(find.text('Apagar conta'));
      await tester.pump();
      await tester.tap(find.text('Apagar conta'), warnIfMissed: false);
      await tester.pump();
      expect(calls, 1);
      expect(buttonOf(tester).onPressed, isNull);

      completer.complete();
      await tester.pumpAndSettle();
      expect(buttonOf(tester).onPressed, isNotNull);
    });

    testWidgets('should cross-fade a new label', (tester) async {
      Widget button(String label) => AppButton(label: label, onPressed: () {});

      await pumpComponent(tester, button('Assinar por R\$ 9,90'));
      await pumpComponent(tester, button('Assinar por R\$ 99,00'));
      await tester.pump(const Duration(milliseconds: 20));

      expect(find.text('Assinar por R\$ 9,90'), findsOneWidget);
      expect(find.text('Assinar por R\$ 99,00'), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpAndSettle();
      expect(find.text('Assinar por R\$ 9,90'), findsNothing);
      expect(find.text('Assinar por R\$ 99,00'), findsOneWidget);
    });

    testWidgets('should read only the new label while it cross-fades', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Widget button(String label) => AppButton(label: label, onPressed: () {});

      await pumpComponent(tester, button('Mensal'));
      await pumpComponent(tester, button('Anual'));
      await tester.pump(const Duration(milliseconds: 20));

      expect(
        tester.getSemantics(find.byType(TextButton)),
        isSemantics(label: 'Anual', isButton: true),
      );
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('should swap the label at once under reduce motion', (
      tester,
    ) async {
      Widget button(String label) => AppButton(label: label, onPressed: () {});

      await pumpComponent(tester, button('Mensal'), reduceMotion: true);
      await pumpComponent(tester, button('Anual'), reduceMotion: true);
      await tester.pump();

      expect(find.text('Mensal'), findsNothing);
      expect(find.text('Anual'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should keep a 48 tap target on the small size', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        AppButton(
          label: 'Ok',
          size: AppButtonSize.small,
          onPressed: () {},
        ),
      );
      final size = tester.getSize(
        find.descendant(
          of: find.byType(AppButton),
          matching: find.byType(TextButton),
        ),
      );
      expect(size.height, greaterThanOrEqualTo(AppSizes.touchTarget));
    });
  });

  group('press', () {
    Finder pressOf(Type button) => find.descendant(
          of: find.byType(button),
          matching: find.byType(PressScale),
        );

    (double, double) squashOf(WidgetTester tester, Type button) {
      final matrix = tester
          .widget<Transform>(
            find
                .descendant(
                  of: pressOf(button),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform;
      return (matrix.entry(0, 0), matrix.entry(1, 1));
    }

    double shrinkOf(WidgetTester tester, Type button) => tester
        .widget<AnimatedScale>(
          find.descendant(
            of: pressOf(button),
            matching: find.byType(AnimatedScale),
          ),
        )
        .scale;

    Future<void> hold(
      WidgetTester tester,
      Type button,
      Future<void> Function() check,
    ) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(button)),
      );
      await tester.pumpAndSettle();
      await check();
      await gesture.up();
      await tester.pumpAndSettle();
    }

    final buttons = <Type, Widget>{
      AppButton: AppButton(label: 'Salvar', onPressed: () {}),
      AppIconButton: AppIconButton(
        icon: Icons.close,
        tooltip: 'Fechar',
        onPressed: () {},
      ),
      AppToggleButton: AppToggleButton(
        selected: false,
        onChanged: (_) {},
        icon: Icons.push_pin_outlined,
        selectedIcon: Icons.push_pin,
        tooltip: 'Fixar',
      ),
    };

    for (final MapEntry(key: type, value: button) in buttons.entries) {
      testWidgets('$type should squash while held', (tester) async {
        await pumpComponent(tester, Center(child: button));
        await hold(tester, type, () async {
          final (width, height) = squashOf(tester, type);
          expect(width, greaterThan(1.0));
          expect(height, lessThan(1.0));
        });
        expect(squashOf(tester, type), (1.0, 1.0));
      });
    }

    testWidgets('AppFab should squash while held', (tester) async {
      await pumpComponent(
        tester,
        const SizedBox.shrink(),
        floatingActionButton: AppFab(
          icon: Icons.add,
          label: 'Nova',
          onPressed: () {},
        ),
      );
      await tester.pumpAndSettle();
      await hold(tester, AppFab, () async {
        expect(squashOf(tester, AppFab).$2, lessThan(1.0));
      });
    });

    testWidgets('should shrink instead when the button asks for it', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        Center(
          child: AppIconButton(
            icon: Icons.close,
            tooltip: 'Fechar',
            press: PressStyle.shrink,
            onPressed: () {},
          ),
        ),
      );
      await hold(tester, AppIconButton, () async {
        expect(squashOf(tester, AppIconButton), (1.0, 1.0));
        expect(shrinkOf(tester, AppIconButton), lessThan(1.0));
      });
    });

    testWidgets('should follow the theme when it picks shrink', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        Builder(
          builder: (context) {
            final theme = Theme.of(context);
            return Theme(
              data: theme.copyWith(
                extensions: [
                  ...theme.extensions.values.where((e) => e is! AppMotion),
                  const AppMotion(buttonPress: PressStyle.shrink),
                ],
              ),
              child: Center(
                child: AppButton(label: 'Salvar', onPressed: () {}),
              ),
            );
          },
        ),
      );
      await hold(tester, AppButton, () async {
        expect(squashOf(tester, AppButton), (1.0, 1.0));
        expect(shrinkOf(tester, AppButton), lessThan(1.0));
      });
    });

    testWidgets('should not squash a disabled button', (tester) async {
      await pumpComponent(
        tester,
        const Center(
          child: AppIconButton(
            icon: Icons.close,
            tooltip: 'Fechar',
            onPressed: null,
          ),
        ),
      );
      await hold(tester, AppIconButton, () async {
        expect(squashOf(tester, AppIconButton), (1.0, 1.0));
      });
    });

    testWidgets('AppIconButton should vibrate once with a tap tick', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      await pumpComponent(
        tester,
        Center(
          child: AppIconButton(
            icon: Icons.close,
            tooltip: 'Fechar',
            onPressed: () {},
          ),
        ),
      );
      await tester.tap(find.byType(AppIconButton));
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    testWidgets('AppToggleButton should vibrate once with a selection tick', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      await pumpComponent(
        tester,
        Center(
          child: AppToggleButton(
            selected: false,
            onChanged: (_) {},
            icon: Icons.push_pin_outlined,
            selectedIcon: Icons.push_pin,
            tooltip: 'Fixar',
          ),
        ),
      );
      await tester.tap(find.byType(AppToggleButton));
      expect(haptics, ['HapticFeedbackType.selectionClick']);
    });

    testWidgets('should squash at once under reduce motion', (tester) async {
      await pumpComponent(
        tester,
        Center(child: AppButton(label: 'Salvar', onPressed: () {})),
        reduceMotion: true,
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(AppButton)),
      );
      await tester.pump();
      expect(squashOf(tester, AppButton).$2, closeTo(0.88, 1e-9));
      await gesture.up();
      await tester.pump();
      expect(squashOf(tester, AppButton), (1.0, 1.0));
    });
  });

  group('AppIconButton', () {
    testWidgets('should read the tooltip and cap the badge at 99+', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        AppIconButton(
          icon: Icons.notifications_none,
          tooltip: 'Notificações',
          badgeCount: 150,
          onPressed: () {},
        ),
      );
      expect(find.text('99+'), findsOneWidget);
      expect(find.byTooltip('Notificações'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(AppBadgeIcon)),
        isSemantics(value: 'mais de 99'),
      );
      handle.dispose();
    });
  });

  group('AppToggleButton', () {
    testWidgets('should flip the state and expose it as toggled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      bool? next;
      await pumpComponent(
        tester,
        AppToggleButton(
          selected: false,
          onChanged: (v) => next = v,
          icon: Icons.push_pin_outlined,
          selectedIcon: Icons.push_pin,
          tooltip: 'Fixar',
        ),
      );
      expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(AppToggleButton)),
        isSemantics(hasToggledState: true, isToggled: false),
      );
      await tester.tap(find.byType(AppToggleButton));
      expect(next, isTrue);
      handle.dispose();
    });
  });

  group('AppFab', () {
    testWidgets('should collapse to the icon and keep its name', (
      tester,
    ) async {
      Future<void> pump(bool extended) => pumpComponent(
            tester,
            const SizedBox.shrink(),
            floatingActionButton: AppFab.extended(
              icon: Icons.add,
              label: 'Nova despesa',
              isExtended: extended,
              onPressed: () {},
            ),
          );
      await pump(true);
      expect(find.text('Nova despesa'), findsOneWidget);
      final wide = tester.getSize(find.byType(FloatingActionButton)).width;

      await pump(false);
      await tester.pumpAndSettle();
      expect(find.text('Nova despesa'), findsNothing);
      final narrow = tester.getSize(find.byType(FloatingActionButton)).width;
      expect(narrow, lessThan(wide));
      expect(narrow, AppSizes.fab);
      expect(find.bySemanticsLabel('Nova despesa'), findsOneWidget);
    });

    double fabScale(WidgetTester tester) => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(AppFab),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform
        .entry(0, 0);

    Widget fab() => AppFab(icon: Icons.add, label: 'Nova', onPressed: () {});

    testWidgets('should grow into place when it first appears', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        const SizedBox.shrink(),
        floatingActionButton: fab(),
      );
      expect(fabScale(tester), lessThan(1));

      await tester.pumpAndSettle();
      expect(fabScale(tester), 1);
    });

    testWidgets('should show in place at once under reduce motion', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        const SizedBox.shrink(),
        floatingActionButton: fab(),
        reduceMotion: true,
      );
      expect(fabScale(tester), 1);
    });
  });

  group('AppSegmentedControl', () {
    Widget control(_Period selected, ValueChanged<_Period> onChanged) =>
        AppSegmentedControl<_Period>(
          options: _Period.values,
          selected: selected,
          labelOf: (p) => p.name,
          onChanged: onChanged,
        );

    testWidgets('should select a segment and mark it selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      _Period? picked;
      await pumpComponent(tester, control(_Period.day, (p) => picked = p));
      await tester.tap(find.text('month'));
      expect(picked, _Period.month);

      picked = null;
      await tester.tap(find.text('day'));
      expect(picked, isNull, reason: 'the selected option does not fire');
      expect(
        tester.getSemantics(find.text('day')),
        isSemantics(isSelected: true, isButton: true),
      );
      handle.dispose();
    });

    testWidgets('should slide the thumb and settle at once under reduce motion',
        (tester) async {
      await pumpComponent(tester, control(_Period.day, (_) {}));
      await pumpComponent(tester, control(_Period.month, (_) {}));
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();

      await pumpComponent(
        tester,
        control(_Period.day, (_) {}),
        reduceMotion: true,
      );
      await pumpComponent(
        tester,
        control(_Period.week, (_) {}),
        reduceMotion: true,
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should become chips at large text', (tester) async {
      await pumpComponent(
        tester,
        control(_Period.day, (_) {}),
        textScale: 2,
      );
      expect(find.byType(ChoiceChip), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });

    group('keyOf and haptics', () {
      Key keyOf(_Period p) => ValueKey('period-${p.name}');

      Widget keyed(_Period selected, ValueChanged<_Period> onChanged) =>
          AppSegmentedControl<_Period>(
            options: _Period.values,
            selected: selected,
            labelOf: (p) => p.name,
            keyOf: keyOf,
            onChanged: onChanged,
          );

      for (final scale in [1.0, 2.0]) {
        testWidgets('should key each segment ($scale)', (tester) async {
          _Period? picked;
          await pumpComponent(
            tester,
            keyed(_Period.day, (p) => picked = p),
            textScale: scale,
          );
          for (final period in _Period.values) {
            expect(find.byKey(keyOf(period)), findsOneWidget);
          }
          expect(
            find.descendant(
              of: find.byKey(keyOf(_Period.week)),
              matching: find.text('week'),
            ),
            findsOneWidget,
          );
          await tester.tap(find.byKey(keyOf(_Period.week)));
          expect(picked, _Period.week);
        });

        testWidgets('should vibrate once per change ($scale)', (tester) async {
          final haptics = recordHaptics(tester);
          final picked = <_Period>[];
          await pumpComponent(
            tester,
            keyed(_Period.day, picked.add),
            textScale: scale,
          );
          await tester.tap(find.text('month'));
          await tester.tap(find.text('day'));
          await tester.pumpAndSettle();
          expect(haptics, ['HapticFeedbackType.selectionClick']);
          expect(picked, [_Period.month]);
        });
      }

      testWidgets('should render keyed segments everywhere', (tester) async {
        await expectRendersEverywhere(
          tester,
          () => keyed(_Period.week, (_) {}),
        );
      });

      testWidgets('should take the label colors from the theme',
          (tester) async {
        final seen = <Color?>{};
        for (final palette in [
          screens.altPalette,
          TektonPalette.financialSober,
        ]) {
          await screens.pumpScreen(
            tester,
            Scaffold(body: keyed(_Period.week, (_) {})),
            palette: palette,
          );
          await tester.pumpAndSettle();
          Color? colorOf(String text) => tester
              .renderObject<RenderParagraph>(find.text(text))
              .text
              .style
              ?.color;
          final colors = AppTheme.lightOf(palette).colorScheme;
          expect(colorOf('week'), colors.onSurface);
          expect(colorOf('day'), colors.onSurfaceVariant);
          seen.add(colorOf('week'));
        }
        expect(seen, hasLength(2), reason: 'the color follows the palette');
      });
    });
  });
}
