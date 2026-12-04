import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Shakes its child sideways, briefly, each time [trigger] changes to a new non-null value.
///
/// Feed it the error of a form or field (an error enum, a message, an attempt counter): the shake
/// says "this did not work" right where the user is looking. It never replaces the error text,
/// which must always be shown too. The first build never shakes, and neither does going back to
/// null. Under reduce motion there is no shake at all.
class ShakeOnError extends StatefulWidget {
  const ShakeOnError({super.key, required this.trigger, required this.child});

  /// A new non-null value (compared with `==`) starts one shake.
  final Object? trigger;
  final Widget child;

  @override
  State<ShakeOnError> createState() => _ShakeOnErrorState();
}

class _ShakeOnErrorState extends State<ShakeOnError>
    with SingleTickerProviderStateMixin {
  /// Short on purpose: a shake longer than this reads as playful, not as an error.
  static const Duration _duration = Duration(milliseconds: 360);

  /// Peak sideways travel in logical pixels.
  static const double _amplitude = 8;

  /// Number of full back-and-forth swings.
  static const int _swings = 3;

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _duration);

  @override
  void didUpdateWidget(ShakeOnError oldWidget) {
    super.didUpdateWidget(oldWidget);
    final trigger = widget.trigger;
    if (trigger != null &&
        trigger != oldWidget.trigger &&
        !context.reduceMotion) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        // Damped sine: strongest at the start, settles at exactly 0.
        final dx = math.sin(t * math.pi * 2 * _swings) * _amplitude * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
