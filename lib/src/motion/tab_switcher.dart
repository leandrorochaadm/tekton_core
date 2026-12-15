import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Scale the entering tab grows from.
const double _enterScaleBegin = 0.98;

/// Body of a tab bar: keeps every tab alive and, on a switch, fades the new one
/// in over the previous one while it grows from 0.98 to 1.
///
/// The previous tab stays still underneath until the new one covers it, so the
/// background never shows through. With reduced motion the switch is instant.
class TabSwitcher extends StatefulWidget {
  const TabSwitcher({required this.currentIndex, required this.children, super.key})
      : assert(currentIndex >= 0 && currentIndex < children.length, 'currentIndex must point to a child');

  final int currentIndex;
  final List<Widget> children;

  @override
  State<TabSwitcher> createState() => _TabSwitcherState();
}

class _TabSwitcherState extends State<TabSwitcher> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, value: 1);

  /// Tab still visible under the entering one, during a switch.
  int? _leaving;

  @override
  void didUpdateWidget(TabSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex == widget.currentIndex) return;
    if (context.reduceMotion) {
      _leaving = null;
      _controller.value = 1;
      return;
    }
    final leaving = oldWidget.currentIndex;
    _leaving = leaving;
    _controller.duration = context.motion.medium;
    // A newer switch cancels this one, and owns _leaving from then on.
    _controller.forward(from: 0).then((_) {
      if (mounted) setState(() => _leaving = null);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.currentIndex;
    final animation = _controller.drive(CurveTween(curve: context.motion.enter));
    return Stack(
      fit: StackFit.expand,
      children: [
        // The current tab is painted last. The keys keep each tab's state while
        // the order changes.
        for (var i = 0; i < widget.children.length; i++)
          if (i != current) _layer(i, animation),
        _layer(current, animation),
      ],
    );
  }

  Widget _layer(int index, Animation<double> animation) {
    final entering = index == widget.currentIndex;
    final visible = entering || index == _leaving;
    return Offstage(
      key: ValueKey<int>(index),
      offstage: !visible,
      child: TickerMode(
        enabled: visible,
        child: IgnorePointer(
          ignoring: !entering,
          child: ExcludeSemantics(
            excluding: !entering,
            child: FadeTransition(
              opacity: entering ? animation : kAlwaysCompleteAnimation,
              child: ScaleTransition(
                scale: entering
                    ? Tween<double>(begin: _enterScaleBegin, end: 1).animate(animation)
                    : kAlwaysCompleteAnimation,
                child: widget.children[index],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
