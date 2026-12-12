import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Wait before the first nudge: the person gets a chance to find it alone.
const Duration _firstWait = Duration(milliseconds: 2500);

/// Time between the start of two nudges.
const Duration _interval = Duration(seconds: 6);

/// Length of one nudge (two small hops).
const Duration _nudge = Duration(milliseconds: 700);

/// How many nudges before it gives up (never an endless loop).
const int _nudges = 3;

/// Height of the first hop, in logical pixels.
const double _hop = 6;

/// Draws attention to its child with a small double hop, a few times, until the person touches it.
///
/// For the next step the person has not found: the button to start a lesson, the card to swipe, the
/// field to fill. Waits 2.5 s, hops, repeats every 6 s, at most 3 times, and stops for good on the first
/// touch on it or when [active] turns false. Under reduce motion it does nothing.
class NudgeHint extends StatefulWidget {
  const NudgeHint({super.key, required this.child, this.active = true});

  final Widget child;

  /// False stops the nudges (for example, once the person did the action elsewhere).
  final bool active;

  /// Upward offset at [elapsed] since the start, in logical pixels (0 between nudges).
  @visibleForTesting
  static double liftAt(Duration elapsed) {
    final sinceFirst = elapsed - _firstWait;
    if (sinceFirst.isNegative) return 0;
    final index = sinceFirst.inMicroseconds ~/ _interval.inMicroseconds;
    if (index >= _nudges) return 0;
    final inNudge = sinceFirst - _interval * index;
    if (inNudge >= _nudge) return 0;
    final u = inNudge.inMicroseconds / _nudge.inMicroseconds;
    // Two hops, the second smaller: |sin| makes the hops, (1 - u) damps them.
    return _hop * math.sin(u * 2 * math.pi).abs() * (1 - u);
  }

  /// Total time of the whole hint, from insertion to the end of the last nudge.
  static Duration get total => _firstWait + _interval * (_nudges - 1) + _nudge;

  @override
  State<NudgeHint> createState() => _NudgeHintState();
}

class _NudgeHintState extends State<NudgeHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: NudgeHint.total);

  @override
  void initState() {
    super.initState();
    // Created up front: creating it lazily in dispose would look up the context after it is gone.
    _controller;
  }

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.active && !context.reduceMotion) _controller.forward();
  }

  @override
  void didUpdateWidget(NudgeHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) _stop();
  }

  void _stop() {
    if (!_controller.isAnimating) return;
    _controller.stop();
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _stop(),
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        // Always wrapped (no offset at rest): swapping the child for a Transform would rebuild its state.
        builder: (context, child) {
          final lift = _controller.isAnimating
              ? NudgeHint.liftAt(NudgeHint.total * _controller.value)
              : 0.0;
          return Transform.translate(offset: Offset(0, -lift), child: child);
        },
      ),
    );
  }
}
