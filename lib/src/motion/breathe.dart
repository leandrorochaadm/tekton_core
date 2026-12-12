import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// How an idle element moves while it "breathes".
enum BreatheStyle {
  /// Grows and shrinks a little around its center.
  scale,

  /// Floats up and down a few pixels.
  float,
}

/// Peak growth of [BreatheStyle.scale]: subtle, the element still reads as still.
const double _scaleAmplitude = 0.03;

/// Peak rise of [BreatheStyle.float], in logical pixels.
const double _floatAmplitude = 4;

/// Idle motion: makes a still element "breathe" for a few cycles and then rest.
///
/// For a mascot, an illustration, a call to action or a reward waiting to be opened: the screen feels alive
/// even when nobody touches it. Plays [AppMotion.ambientCycles] cycles of [AppMotion.ambient] and stops at
/// rest (never an endless loop: the battery is spared and tests settle). Under reduce motion it stays still.
class Breathe extends StatefulWidget {
  const Breathe({
    super.key,
    required this.child,
    this.style = BreatheStyle.scale,
  });

  final Widget child;
  final BreatheStyle style;

  @override
  State<Breathe> createState() => _BreatheState();
}

class _BreatheState extends State<Breathe> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    // Created up front: creating it lazily in dispose would look up the context after it is gone.
    _controller;
  }

  bool _started = false;
  int _cycles = 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reduceMotion) return;
    final motion = context.motion;
    _cycles = motion.ambientCycles;
    _controller.duration = motion.ambient * _cycles;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 0 at rest, 1 at the peak of a breath; starts and ends at rest.
  double _breath() =>
      (1 - math.cos(_controller.value * _cycles * 2 * math.pi)) / 2;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: RepaintBoundary(child: widget.child),
      // Always wrapped (neutral at rest): swapping the child for a Transform would rebuild its state.
      builder: (context, child) {
        final b = _controller.isAnimating ? _breath() : 0.0;
        return switch (widget.style) {
          BreatheStyle.scale =>
            Transform.scale(scale: 1 + _scaleAmplitude * b, child: child),
          BreatheStyle.float => Transform.translate(
              offset: Offset(0, -_floatAmplitude * b),
              child: child,
            ),
        };
      },
    );
  }
}
