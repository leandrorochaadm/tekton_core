import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'component_test_utils.dart';

void main() {
  const destinations = [
    AppNavDestination(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: 'Início',
    ),
    AppNavDestination(
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      label: 'Contas',
      badgeCount: 3,
    ),
    AppNavDestination(
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      label: 'Perfil',
      showBadgeDot: true,
    ),
  ];

  Widget bar(int selected, ValueChanged<int> onSelected) => AppNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onSelected: onSelected,
      );

  testWidgets('should render in light and dark at text scale 1 and 2', (
    tester,
  ) async {
    await expectRendersEverywhere(
      tester,
      () => const SizedBox.shrink(),
      bottomNavigationBar: () => bar(0, (_) {}),
    );
  });

  testWidgets('should fill the selected icon and select on tap', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    int? picked;
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(0, (i) => picked = i),
    );
    expect(find.byIcon(Icons.home), findsWidgets);
    expect(find.byIcon(Icons.receipt_long_outlined), findsWidgets);
    expect(find.text('3'), findsWidgets);

    await tester.tap(find.text('Contas'));
    expect(picked, 1);

    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(1, (_) {}),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.receipt_long), findsWidgets);
    expect(find.byIcon(Icons.home_outlined), findsWidgets);
    expect(find.byIcon(Icons.home), findsNothing);
    expect(
      tester.getSemantics(find.text('Contas')),
      isSemantics(isSelected: true),
    );
    handle.dispose();
  });

  testWidgets('should switch tabs at once under reduce motion', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(0, (_) {}),
      reduceMotion: true,
    );
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(2, (_) {}),
      reduceMotion: true,
    );
    await tester.pump();
    // The indicator slide and the icon swap are instant; only Material's fixed 100 ms indicator
    // fade (a color fade, not configurable) may still be finishing.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 20));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should find the destination by key and select it on tap', (
    tester,
  ) async {
    int? picked;
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: AppNavigationBar(
        destinations: const [
          AppNavDestination(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            label: 'Início',
          ),
          AppNavDestination(
            key: ValueKey('tab-b'),
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long,
            label: 'Contas',
          ),
          AppNavDestination(
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: 'Perfil',
          ),
        ],
        selectedIndex: 0,
        onSelected: (i) => picked = i,
      ),
    );
    expect(find.byKey(const ValueKey('tab-b')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tab-b')));
    expect(picked, 1);
  });

  double indicatorCenterX(WidgetTester tester) => tester.getCenter(find.byKey(AppNavigationBar.indicatorKey)).dx;

  double iconCenterX(WidgetTester tester, IconData icon) => tester.getCenter(find.byIcon(icon).first).dx;

  double maxIconScale(WidgetTester tester, IconData icon) => tester
      .widgetList<ScaleTransition>(
        find.ancestor(
          of: find.byIcon(icon).first,
          matching: find.byType(ScaleTransition),
        ),
      )
      .map((t) => t.scale.value)
      .fold(0, (a, b) => a > b ? a : b);

  testWidgets('should show an indicator on the first frame, under the selected icon', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(1, (_) {}),
    );
    final bar0 = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar0.indicatorColor, isNot(Colors.transparent));

    await tester.pump();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).indicatorColor,
      Colors.transparent,
    );
    expect(
      indicatorCenterX(tester),
      moreOrLessEquals(
        iconCenterX(tester, Icons.receipt_long),
        epsilon: 0.5,
      ),
    );
  });

  testWidgets('should slide the indicator on a spring that passes the new tab and settles', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(0, (_) {}),
    );
    await tester.pumpAndSettle();
    final start = indicatorCenterX(tester);

    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(2, (_) {}),
    );
    await tester.pump();
    final target = iconCenterX(tester, Icons.person);
    var furthest = start;
    var sawMidway = false;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final x = indicatorCenterX(tester);
      if (x > start + 1 && x < target - 1) sawMidway = true;
      if (x > furthest) furthest = x;
    }
    await tester.pumpAndSettle();

    expect(sawMidway, isTrue, reason: 'slides through the middle, no jump');
    expect(
      furthest,
      greaterThan(target + 1),
      reason: 'passes the tab a little',
    );
    expect(
      furthest,
      lessThan(target + (target - start) * 0.15),
      reason: 'a small overshoot, not a wobble',
    );
    expect(indicatorCenterX(tester), moreOrLessEquals(target, epsilon: 0.5));
  });

  testWidgets('should make the new icon jump and settle back', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(0, (_) {}),
    );
    await tester.pumpAndSettle();
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(1, (_) {}),
    );

    var peak = 0.0;
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final s = maxIconScale(tester, Icons.receipt_long);
      if (s > peak) peak = s;
    }
    await tester.pumpAndSettle();

    expect(peak, greaterThan(1.1));
    expect(maxIconScale(tester, Icons.receipt_long), moreOrLessEquals(1));
  });

  testWidgets('should put the indicator on the new tab at once under reduce motion', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(0, (_) {}),
      reduceMotion: true,
    );
    await tester.pump();
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(2, (_) {}),
      reduceMotion: true,
    );
    await tester.pump();

    expect(
      indicatorCenterX(tester),
      moreOrLessEquals(iconCenterX(tester, Icons.person), epsilon: 0.5),
    );
    expect(maxIconScale(tester, Icons.person), moreOrLessEquals(1));
  });

  testWidgets('should not schedule a frame when a badge changes without moving', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: bar(0, (_) {}),
      reduceMotion: true,
    );
    await tester.pump();
    await pumpComponent(
      tester,
      const SizedBox.shrink(),
      bottomNavigationBar: AppNavigationBar(
        destinations: [
          destinations[0],
          const AppNavDestination(
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long,
            label: 'Contas',
            badgeCount: 27,
          ),
          destinations[2],
        ],
        selectedIndex: 0,
        onSelected: (_) {},
      ),
      reduceMotion: true,
    );

    expect(find.text('27'), findsWidgets);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  group('centerAction', () {
    const actionKey = ValueKey<String>('center');

    Widget centered(
      int selected, {
      ValueChanged<int>? onSelected,
      VoidCallback? onAction,
    }) =>
        AppNavigationBar(
          destinations: destinations,
          selectedIndex: selected,
          onSelected: onSelected ?? (_) {},
          centerAction: IconButton(key: actionKey, onPressed: onAction ?? () {}, icon: const Icon(Icons.add)),
          centerActionIndex: 2,
        );

    Future<void> pumpBar(WidgetTester tester, Widget navigationBar, {double textScale = 1}) => pumpComponent(
          tester,
          const SizedBox.shrink(),
          bottomNavigationBar: navigationBar,
          textScale: textScale,
        );

    testWidgets('centers the action between two and one destinations', (tester) async {
      await pumpBar(tester, centered(0));

      final center = tester.getCenter(find.byKey(AppNavigationBar.centerActionKey)).dx;
      expect(center, moreOrLessEquals(195, epsilon: 1));
      expect(tester.getCenter(find.text('Início')).dx, lessThan(center));
      expect(tester.getCenter(find.text('Contas')).dx, lessThan(center));
      expect(tester.getCenter(find.text('Perfil')).dx, greaterThan(center));
    });

    testWidgets('calls only the action callback when the action is tapped', (tester) async {
      var actions = 0;
      final picked = <int>[];
      await pumpBar(tester, centered(0, onSelected: picked.add, onAction: () => actions++));

      await tester.tap(find.byKey(actionKey));

      expect(actions, 1);
      expect(picked, isEmpty);
    });

    testWidgets('keeps the indicator off the action', (tester) async {
      await pumpBar(tester, centered(2));
      await tester.pumpAndSettle();
      final indicator = find.byKey(AppNavigationBar.indicatorKey);
      final before = tester.getRect(indicator);
      expect(before.center.dx, moreOrLessEquals(iconCenterX(tester, Icons.person), epsilon: 0.5));
      expect(before.left, greaterThan(tester.getRect(find.byKey(AppNavigationBar.centerActionKey)).right));

      await tester.tap(find.byKey(actionKey));
      await tester.pumpAndSettle();

      expect(tester.getRect(indicator), before);
    });

    testWidgets('selects destinations on both sides of the action', (tester) async {
      final picked = <int>[];
      await pumpBar(tester, centered(0, onSelected: picked.add));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Perfil'));
      await tester.tap(find.text('Início'));
      expect(picked, [2, 0]);

      await pumpBar(tester, centered(2));
      await tester.pumpAndSettle();
      expect(indicatorCenterX(tester), moreOrLessEquals(iconCenterX(tester, Icons.person), epsilon: 0.5));
    });

    testWidgets('keeps using the Material bar without the action', (tester) async {
      await pumpBar(tester, bar(0, (_) {}));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byKey(AppNavigationBar.centerActionKey), findsNothing);
    });

    test('asserts centerAction and centerActionIndex come together and inside the bar', () {
      AppNavigationBar build({Widget? action, int? index}) => AppNavigationBar(
            destinations: destinations,
            selectedIndex: 0,
            onSelected: (_) {},
            centerAction: action,
            centerActionIndex: index,
          );

      expect(() => build(action: const Icon(Icons.add)), throwsAssertionError);
      expect(() => build(index: 1), throwsAssertionError);
      expect(() => build(action: const Icon(Icons.add), index: 0), throwsAssertionError);
      expect(() => build(action: const Icon(Icons.add), index: destinations.length), throwsAssertionError);
    });

    testWidgets('fits the bar with the action at 200% text', (tester) async {
      await pumpBar(tester, centered(1), textScale: 2);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(AppNavigationBar)).height, 80);
    });
  });
}
