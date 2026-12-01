import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/theme_context.dart';

/// Fade + slight rise for list items, only on the first load and only for the first visible items.
/// flutter_animate does not honor "reduce motion" by itself, so it is checked here.
/// The decision is taken once per item: items recreated while scrolling see `enabled: false`.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.enabled,
    required this.child,
  });

  final int index;

  /// The screen's `firstLoad` flag (true until the first list is shown).
  final bool enabled;
  final Widget child;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance> {
  bool? _animate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate ??= widget.enabled &&
        !context.reduceMotion &&
        widget.index < context.motion.staggerLimit;
  }

  @override
  Widget build(BuildContext context) {
    if (_animate != true) return widget.child;
    final motion = context.motion;
    return widget.child
        .animate(delay: motion.staggerInterval * widget.index)
        .fadeIn(duration: motion.slow, curve: motion.enter)
        .slideY(
          begin: 0.08,
          end: 0,
          duration: motion.slow,
          curve: motion.enter,
        );
  }
}
