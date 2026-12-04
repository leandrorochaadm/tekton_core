import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Fade-through between the states of a screen or card: loading, empty, error and content.
///
/// The old state fades out quickly ([AppMotion.exit]); the new one fades in a beat later while
/// scaling from 0.98 to 1, so the two never look mixed. The swap happens when [state] changes
/// (use the state enum). Under reduce motion the new state appears at once.
class StateSwitcher extends StatefulWidget {
  const StateSwitcher({
    super.key,
    required this.state,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  /// Identifies the current state; a new value (by `==`) triggers the transition.
  final Object state;
  final Widget child;

  /// Alignment of the old and new states while they overlap.
  final AlignmentGeometry alignment;

  @override
  State<StateSwitcher> createState() => _StateSwitcherState();
}

class _StateSwitcherState extends State<StateSwitcher> {
  /// Where the incoming state starts to show: after the outgoing one is mostly gone.
  static const double _fadeInStart = 0.35;

  Key? _currentKey;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final child =
        KeyedSubtree(key: ValueKey<Object>(widget.state), child: widget.child);
    _currentKey = child.key;
    return AnimatedSwitcher(
      duration: context.duration((m) => m.medium),
      reverseDuration: context.duration((m) => m.exit),
      layoutBuilder: (current, previous) => Stack(
        alignment: widget.alignment,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, animation) {
        if (child.key != _currentKey) {
          // Outgoing: a plain quick fade (the animation runs 1 -> 0 over the exit duration).
          // Same widget structure as the incoming branch, so the leaving subtree is not rebuilt.
          return FadeTransition(
            opacity:
                CurvedAnimation(parent: animation, curve: motion.exitCurve),
            child: ScaleTransition(
              scale: const AlwaysStoppedAnimation(1),
              child: child,
            ),
          );
        }
        final fade = CurvedAnimation(
          parent: animation,
          curve: Interval(_fadeInStart, 1, curve: motion.emphasized),
        );
        final scale =
            CurvedAnimation(parent: animation, curve: motion.emphasized);
        return FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1).animate(scale),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
