import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Cross-fades one icon into another when the child's key changes (copy -> check, play -> pause).
///
/// The incoming icon goes opacity 0 -> 1, scale 0.25 -> 1 and blur 4 -> 0 with a flat ease-out and
/// no bounce; the outgoing one leaves the same way, faster. Give each state its own key:
///
/// ```dart
/// IconSwap(child: Icon(copied ? Icons.check : Icons.copy, key: ValueKey(copied)))
/// ```
///
/// Under reduce motion the new icon appears at once.
class IconSwap extends StatelessWidget {
  const IconSwap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return AnimatedSwitcher(
      duration: context.duration((m) => m.fast),
      reverseDuration: context.duration((m) => m.exit),
      switchInCurve: motion.swap,
      switchOutCurve: motion.exitCurve,
      transitionBuilder: _transition,
      child: child,
    );
  }

  static Widget _transition(Widget child, Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final sigma = 4 * (1 - t);
        Widget result = Transform.scale(scale: 0.25 + 0.75 * t, child: child);
        if (sigma > 0.01) {
          result = ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: result,
          );
        }
        return Opacity(opacity: t.clamp(0.0, 1.0), child: result);
      },
    );
  }
}
