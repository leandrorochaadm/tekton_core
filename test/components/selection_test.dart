import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'component_test_utils.dart';
import '../motion/motion_test_utils.dart';

void main() {
  Widget gallery() => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 8,
          children: [
            Wrap(
              spacing: 8,
              children: [
                AppChip(label: 'Filtrar', icon: Icons.tune, onPressed: () {}),
                AppFilterChip(
                  label: 'Pagas',
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
            AppSwitchTile(
              title: 'Avisar quando a conta vencer',
              subtitle: 'Um dia antes',
              value: true,
              onChanged: (_) {},
            ),
            AppCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Aceito',
            ),
            const AppSearchField(),
          ],
        ),
      );

  testWidgets('should render in light and dark at text scale 1 and 2', (
    tester,
  ) async {
    await expectRendersEverywhere(tester, gallery);
  });

  group('AppFilterChip', () {
    testWidgets('should toggle and expose the selected state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      bool? next;
      await pumpComponent(
        tester,
        AppFilterChip(
          label: 'Pagas',
          selected: false,
          onSelected: (v) => next = v,
        ),
      );
      await tester.tap(find.text('Pagas'));
      expect(next, isTrue);
      await pumpComponent(
        tester,
        AppFilterChip(label: 'Pagas', selected: true, onSelected: (_) {}),
      );
      expect(
        tester.getSemantics(find.byType(FilterChip)),
        isSemantics(isSelected: true),
      );
      handle.dispose();
    });

    testWidgets('should show the check at once under reduce motion', (
      tester,
    ) async {
      Widget chip(bool selected) => AppFilterChip(
            label: 'Pagas',
            selected: selected,
            onSelected: (_) {},
          );
      await pumpComponent(tester, chip(false), reduceMotion: true);
      await pumpComponent(tester, chip(true), reduceMotion: true);
      await tester.pump();
      // The check drawer and the selection fade are instant; only Material's own 75 ms surface
      // color fade (not a movement, not configurable) may still be finishing.
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('AppSwitchTile', () {
    testWidgets('should toggle from anywhere on the row', (tester) async {
      final handle = tester.ensureSemantics();
      bool? next;
      await pumpComponent(
        tester,
        AppSwitchTile(
          title: 'Avisos',
          value: false,
          onChanged: (v) => next = v,
        ),
      );
      await tester.tap(find.text('Avisos'));
      expect(next, isTrue);
      expect(
        tester.getSemantics(find.text('Avisos')),
        isSemantics(hasToggledState: true, isToggled: false),
      );
      handle.dispose();
    });

    for (final target in ['row', 'switch']) {
      testWidgets('should vibrate once per tap on the $target', (tester) async {
        final haptics = recordHaptics(tester);
        await pumpComponent(
          tester,
          AppSwitchTile(title: 'Avisos', value: false, onChanged: (_) {}),
        );
        await tester.tap(
          target == 'row' ? find.text('Avisos') : find.byType(Switch),
        );
        expect(haptics, ['HapticFeedbackType.selectionClick']);
      });
    }
  });

  group('press effect', () {
    testWidgets('should squash the action chip and tick on tap', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      await pumpComponent(
        tester,
        AppChip(label: 'Filtrar', onPressed: () {}),
      );
      expect(find.byType(PressScale), findsOneWidget);

      await tester.tap(find.text('Filtrar'));
      await tester.pumpAndSettle();
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    testWidgets('should press the filter chip and the check box', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        Column(
          children: [
            AppFilterChip(label: 'Pago', selected: false, onSelected: (_) {}),
            AppCheckbox(value: false, onChanged: (_) {}),
          ],
        ),
      );
      expect(find.byType(PressScale), findsNWidgets(2));

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(Checkbox)),
      );
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.hasRunningAnimations, isTrue);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('AppCheckbox', () {
    testWidgets('should pass the new value', (tester) async {
      bool? next;
      await pumpComponent(
        tester,
        AppCheckbox(value: true, onChanged: (v) => next = v),
      );
      await tester.tap(find.byType(Checkbox));
      expect(next, isFalse);
    });
  });

  group('AppSearchField', () {
    testWidgets('should swap the clear button in and clear at once', (
      tester,
    ) async {
      final values = <String>[];
      await pumpComponent(tester, AppSearchField(onChanged: values.add));
      expect(find.byTooltip('Limpar busca'), findsNothing);

      await tester.enterText(find.byType(TextField), 'arroz');
      await tester.pumpAndSettle();
      expect(values.last, 'arroz');
      expect(find.byTooltip('Limpar busca'), findsOneWidget);

      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pumpAndSettle();
      expect(values.last, '');
      expect(find.byTooltip('Limpar busca'), findsNothing);
    });

    testWidgets('should debounce the search', (tester) async {
      final values = <String>[];
      await pumpComponent(
        tester,
        AppSearchField(
          onChanged: values.add,
          debounce: const Duration(milliseconds: 300),
        ),
      );
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'ar');
      await tester.pump(const Duration(milliseconds: 100));
      expect(values, isEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      expect(values, ['ar']);
    });
  });
}
