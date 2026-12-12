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
}
