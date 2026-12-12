import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../motion/icon_swap.dart';
import '../theme/theme_context.dart';
import 'icons.dart';

/// One tab of an [AppNavigationBar]: outline [icon] while idle, filled [selectedIcon] when
/// selected, plus an optional count badge.
@immutable
class AppNavDestination {
  const AppNavDestination({
    this.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount = 0,
    this.showBadgeDot = false,
  });

  /// Identifies this tab in tests (`find.byKey`); it must not repeat between destinations.
  final Key? key;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badgeCount;
  final bool showBadgeDot;
}

/// The bottom navigation bar: the selected tab's icon swaps from outline to filled
/// ([IconSwap]), badges pop in and out, and switching tabs gives a light haptic tick.
///
/// The indicator moves on the motion tokens and settles at once under reduce motion. Labels are
/// always shown (icons alone are guesswork) and capped in size by the Material bar.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget icon(AppNavDestination d, bool selected) => AppBadgeIcon(
          count: d.badgeCount,
          showDot: d.showBadgeDot,
          child: IconSwap(
            child: Icon(
              selected ? d.selectedIcon : d.icon,
              key: ValueKey(selected),
            ),
          ),
        );
    return NavigationBar(
      selectedIndex: selectedIndex,
      animationDuration: context.duration((m) => m.medium),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (index) {
        if (index != selectedIndex) HapticFeedback.selectionClick();
        onSelected(index);
      },
      destinations: [
        for (var i = 0; i < destinations.length; i++)
          NavigationDestination(
            key: destinations[i].key,
            label: destinations[i].label,
            icon: icon(destinations[i], i == selectedIndex),
            selectedIcon: icon(destinations[i], i == selectedIndex),
          ),
      ],
    );
  }
}
