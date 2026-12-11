import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'component_test_utils.dart';

void main() {
  String brl(num v) => 'R\$ ${v.toStringAsFixed(2)}';

  Widget gallery() => Column(
        children: [
          AppListTile(
            title: 'Mercado do bairro com um nome bem comprido',
            subtitle: 'Ontem, 18:40',
            leading: const AppIconTile(icon: Icons.shopping_cart_outlined),
            trailing: const Text('R\$ 1.234,56'),
            onTap: () {},
            selected: true,
          ),
          const AppListTile(title: 'Compacto', dense: true),
          AppSwipeTile(
            id: 1,
            startAction: AppSwipeAction.archive(onTriggered: () {}),
            endAction: AppSwipeAction.delete(onTriggered: () {}),
            child: const AppListTile(title: 'Conta de luz'),
          ),
          const AppExpandableTile(
            title: 'Detalhes',
            initiallyExpanded: true,
            child: Text('Pago no cartão'),
          ),
          AppSelectableTile(
            title: 'Alimentação',
            selected: true,
            onChanged: (_) {},
          ),
          AppSelectableTile(
            title: 'Mensal',
            selected: true,
            mode: AppSelectionMode.radio,
            onChanged: (_) {},
          ),
          AppValueTile(
            label: 'Saldo',
            value: 1500,
            format: brl,
            change: -120,
          ),
          AppNavigationTile(
            title: 'Idioma',
            value: 'Português',
            onTap: () {},
          ),
        ],
      );

  testWidgets('should render in light and dark at text scale 1 and 2', (
    tester,
  ) async {
    await expectRendersEverywhere(tester, gallery);
  });

  group('AppListTile', () {
    testWidgets('should tap and expose the selected state', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpComponent(
        tester,
        AppListTile(title: 'Conta', selected: true, onTap: () => taps++),
      );
      await tester.tap(find.text('Conta'));
      expect(taps, 1);
      expect(
        tester.getSemantics(find.text('Conta')),
        isSemantics(isSelected: true),
      );
      expect(
        tester.getSize(find.byType(AppListTile)).height,
        greaterThanOrEqualTo(AppSizes.listTile),
      );
      handle.dispose();
    });
  });

  group('AppSwipeTile', () {
    Future<List<String>> pumpList(WidgetTester tester) async {
      final log = <String>[];
      final items = [1, 2];
      await pumpComponent(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              for (final id in items)
                AppSwipeTile(
                  id: id,
                  startAction: AppSwipeAction(
                    icon: Icons.mark_email_read_outlined,
                    label: 'Marcar como lida',
                    onTriggered: () => log.add('read $id'),
                  ),
                  endAction: AppSwipeAction.delete(
                    onTriggered: () {
                      log.add('delete $id');
                      setState(() => items.remove(id));
                    },
                  ),
                  child: AppListTile(title: 'Item $id'),
                ),
            ],
          ),
        ),
        scroll: false,
      );
      return log;
    }

    testWidgets('should delete past the threshold and leave the row', (
      tester,
    ) async {
      final log = await pumpList(tester);
      await tester.drag(find.text('Item 1'), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(log, ['delete 1']);
      expect(find.text('Item 1'), findsNothing);
    });

    testWidgets('should run a non-dismissing action and snap back', (
      tester,
    ) async {
      final log = await pumpList(tester);
      await tester.drag(find.text('Item 2'), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(log, ['read 2']);
      expect(find.text('Item 2'), findsOneWidget);
    });

    testWidgets('should not act below the threshold', (tester) async {
      final log = await pumpList(tester);
      await tester.drag(find.text('Item 1'), const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(log, isEmpty);
    });

    testWidgets('should fill with the action color past the threshold', (
      tester,
    ) async {
      await pumpList(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Item 1')),
      );
      await gesture.moveBy(const Offset(-300, 0));
      await tester.pumpAndSettle();
      final scale = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byType(AppSwipeTile).first,
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(scale.scale, 1);
      await gesture.moveBy(const Offset(280, 0));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AnimatedScale>(
              find.descendant(
                of: find.byType(AppSwipeTile).first,
                matching: find.byType(AnimatedScale),
              ),
            )
            .scale,
        lessThan(1),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('should offer the actions to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      final log = await pumpList(tester);
      final node = tester.getSemantics(find.text('Item 1'));
      final data = node.getSemanticsData();
      expect(data.customSemanticsActionIds, isNotEmpty);
      expect(log, isEmpty);
      handle.dispose();
    });
  });

  group('AppExpandableTile', () {
    testWidgets('should open, turn the chevron and expose expanded', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        const AppExpandableTile(title: 'Detalhes', child: Text('Corpo')),
      );
      expect(find.text('Corpo'), findsNothing);
      expect(
        tester.getSemantics(find.text('Detalhes')),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );
      await tester.tap(find.text('Detalhes'));
      await tester.pumpAndSettle();
      expect(find.text('Corpo'), findsOneWidget);
      expect(
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
        0.5,
      );
      handle.dispose();
    });

    testWidgets('should open at once under reduce motion', (tester) async {
      await pumpComponent(
        tester,
        const AppExpandableTile(title: 'Detalhes', child: Text('Corpo')),
        reduceMotion: true,
      );
      await tester.tap(find.text('Detalhes'));
      await tester.pump();
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('Corpo'), findsOneWidget);
    });
  });

  group('AppSelectableTile', () {
    testWidgets('should vibrate once per tap', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpComponent(
        tester,
        AppSelectableTile(
          title: 'Alimentação',
          selected: false,
          onChanged: (_) {},
        ),
      );
      await tester.tap(find.text('Alimentação'));
      expect(haptics, ['HapticFeedbackType.selectionClick']);
    });

    testWidgets('should toggle a checkbox row and expose checked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      bool? value;
      await pumpComponent(
        tester,
        AppSelectableTile(
          title: 'Alimentação',
          selected: false,
          onChanged: (v) => value = v,
        ),
      );
      expect(
        tester.getSemantics(find.text('Alimentação')),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
      await tester.tap(find.text('Alimentação'));
      expect(value, isTrue);
      handle.dispose();
    });

    testWidgets('should ignore taps on a selected radio row', (tester) async {
      var calls = 0;
      await pumpComponent(
        tester,
        AppSelectableTile(
          title: 'Mensal',
          selected: true,
          mode: AppSelectionMode.radio,
          onChanged: (_) => calls++,
        ),
      );
      await tester.tap(find.text('Mensal'));
      expect(calls, 0);
    });

    testWidgets('should draw the check at once under reduce motion', (
      tester,
    ) async {
      Widget tile(bool selected) => AppSelectableTile(
            title: 'Alimentação',
            selected: selected,
            onChanged: (_) {},
          );
      await pumpComponent(tester, tile(false), reduceMotion: true);
      await pumpComponent(tester, tile(true), reduceMotion: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.byIcon(AppIcons.check.regular), findsOneWidget);
    });
  });

  group('AppValueTile', () {
    testWidgets('should show the change in words to screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        AppValueTile(
          label: 'Gastos',
          value: 500,
          format: brl,
          change: 120,
          higherIsBetter: false,
        ),
      );
      expect(find.textContaining('+R\$ 120.00'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'subiu R\$ 120\.00')),
        findsOneWidget,
      );
      final text = tester.widget<Text>(find.textContaining('+R\$ 120.00'));
      final color = text.style?.color;
      expect(color, AppTheme.light.colorScheme.error);
      handle.dispose();
    });
  });

  group('AppNavigationTile', () {
    testWidgets('should use a smaller, quieter chevron on iOS', (tester) async {
      double chevronSize() =>
          tester.widget<Icon>(find.byIcon(AppIcons.chevronRight.regular)).size!;
      await pumpComponent(
        tester,
        AppNavigationTile(title: 'Idioma', onTap: () {}),
        platform: TargetPlatform.iOS,
      );
      expect(chevronSize(), AppSizes.iconSmall);
      await pumpComponent(
        tester,
        AppNavigationTile(title: 'Idioma', onTap: () {}),
        platform: TargetPlatform.android,
      );
      await tester.pumpAndSettle();
      expect(chevronSize(), AppSizes.iconLarge);
    });
  });
}

List<Object?> recordHaptics(WidgetTester tester) {
  final calls = <Object?>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') calls.add(call.arguments);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return calls;
}
