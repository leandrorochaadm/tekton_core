import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Slides and fades text or a status in place when it changes ("Pendente" -> "Pago", 12 -> 13).
///
/// The new value comes in moving toward [direction] and the old one leaves the same way, so the
/// direction can tell the story: [AxisDirection.up] for an increase, [AxisDirection.down] for a
/// decrease. The swap is keyed by [valueKey] (or by the child's own key when [valueKey] is null).
/// Under reduce motion the new value appears at once.
class ValueSwitcher extends StatefulWidget {
  const ValueSwitcher({
    super.key,
    required this.child,
    this.valueKey,
    this.direction = AxisDirection.up,
    this.alignment = Alignment.centerLeft,
  });

  final Widget child;

  /// What identifies the current value; a change of key triggers the swap.
  final Object? valueKey;

  /// Where the content moves to: up means the new value rises from below.
  final AxisDirection direction;

  /// Alignment of the old and new values while they overlap.
  final AlignmentGeometry alignment;

  @override
  State<ValueSwitcher> createState() => _ValueSwitcherState();
}

class _ValueSwitcherState extends State<ValueSwitcher> {
  /// Fraction of the child's size the content travels: a few pixels, not a full slide.
  static const double _travel = 0.4;

  Key? _currentKey;

  Offset get _unit => switch (widget.direction) {
        AxisDirection.up => const Offset(0, -1),
        AxisDirection.down => const Offset(0, 1),
        AxisDirection.left => const Offset(-1, 0),
        AxisDirection.right => const Offset(1, 0),
      };

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final child = widget.valueKey == null
        ? widget.child
        : KeyedSubtree(
            key: ValueKey<Object>(widget.valueKey!),
            child: widget.child,
          );
    _currentKey = child.key;
    final unit = _unit;
    return AnimatedSwitcher(
      duration: context.duration((m) => m.medium),
      reverseDuration: context.duration((m) => m.exit),
      switchInCurve: motion.emphasized,
      switchOutCurve: motion.exitCurve,
      layoutBuilder: (current, previous) => Stack(
        alignment: widget.alignment,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == _currentKey;
        // Incoming starts behind the movement; outgoing ends ahead of it (animation runs 1 -> 0).
        final from = incoming ? -unit * _travel : unit * _travel;
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position:
                Tween<Offset>(begin: from, end: Offset.zero).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
