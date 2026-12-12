import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Scale the entering page starts from.
const double _enterScaleBegin = 0.95;

/// Part of the animation in which the old page fades out before the new one appears.
const double _fadeOutFraction = 0.35;

/// Fade-through page transition: the old page fades out fast, then the new one fades in while
/// growing from 0.95 to 1. Under reduce motion the new page appears at once.
///
/// Has the signature of a `transitionsBuilder`, so it plugs into `PageRouteBuilder` or go_router's
/// `CustomTransitionPage` without the package depending on go_router. Durations belong to whoever
/// builds the route:
///
/// ```dart
/// CustomTransitionPage(
///   child: page,
///   transitionDuration: const AppMotion().medium,
///   reverseTransitionDuration: const AppMotion().exit,
///   transitionsBuilder: appFadeThroughTransition,
/// )
/// ```
Widget appFadeThroughTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (context.reduceMotion) return child;
  final motion = context.motion;
  final fadeIn = CurvedAnimation(
    parent: animation,
    curve: Interval(_fadeOutFraction, 1, curve: motion.enter),
  );
  final fadeOut = CurvedAnimation(
    parent: secondaryAnimation,
    curve: Interval(0, _fadeOutFraction, curve: motion.exitCurve),
  );
  return FadeTransition(
    opacity: ReverseAnimation(fadeOut),
    child: FadeTransition(
      opacity: fadeIn,
      child: ScaleTransition(
        scale: Tween<double>(begin: _enterScaleBegin, end: 1).animate(fadeIn),
        child: child,
      ),
    ),
  );
}
