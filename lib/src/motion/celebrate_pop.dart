import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'app_haptic.dart';

/// Squash (anticipation) before the jump: the element sinks a little first.
const double _squashScale = 0.88;

/// Peak of the jump.
const double _peakScale = 1.18;

/// Peak tilt of the wiggle, in radians (about 8 degrees).
const double _wiggleAngle = 0.14;

/// Full swings of the wiggle while the element settles.
const int _wiggleSwings = 2;

/// Makes its child pop each time [trigger] changes to a new non-null value: it squashes, jumps past its
/// size, wiggles and settles, with a vibration.
///
/// The movement channel of a celebration: put it on the element that won (the score, the badge, the
/// streak flame) and play [CelebrationBurst] next to it. Feed it the value that changed (points, level,
/// a win counter). The first build never pops, and neither does going back to null. Under reduce motion
/// there is no movement, but the vibration still plays and the new value shows at once.
class CelebratePop extends StatefulWidget {
  const CelebratePop({
    super.key,
    required this.trigger,
    required this.child,
    this.haptic = AppHaptic.success,
  });

  /// A new non-null value (compared with `==`) starts one pop.
  final Object? trigger;
  final Widget child;

  /// Vibration played with each pop; null for none. Use [AppHaptic.achievement] for a real win.
  final AppHaptic? haptic;

  /// The scale of the pop at [t] (0..1): squash, jump past 1, settle exactly at 1.
  @visibleForTesting
  static double scaleAt(double t) => _scale.transform(t);

  /// The tilt of the pop at [t] (0..1), in radians: a damped wiggle that ends at exactly 0.
  @visibleForTesting
  static double angleAt(double t) {
    if (t < _jumpStart) return 0;
    final w = (t - _jumpStart) / (1 - _jumpStart);
    return math.sin(w * math.pi * 2 * _wiggleSwings) * _wiggleAngle * (1 - w);
  }

  /// Share of the pop spent squashing before the jump.
  static const double _jumpStart = 0.2;

  static final Animatable<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: _squashScale)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 20,
    ),
    TweenSequenceItem(
      tween: Tween(begin: _squashScale, end: _peakScale)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(begin: _peakScale, end: 1.0)
          .chain(CurveTween(curve: Curves.elasticOut)),
      weight: 50,
    ),
  ]);

  @override
  State<CelebratePop> createState() => _CelebratePopState();
}

class _CelebratePopState extends State<CelebratePop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didUpdateWidget(CelebratePop oldWidget) {
    super.didUpdateWidget(oldWidget);
    final trigger = widget.trigger;
    if (trigger == null || trigger == oldWidget.trigger) return;
    widget.haptic?.play();
    if (context.reduceMotion) return;
    _controller.duration = context.motion.pop;
    _controller.forward(from: 0);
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
      // Always wrapped (neutral at rest): swapping the child for a Transform would rebuild its state.
      builder: (context, child) {
        final t = _controller.isAnimating ? _controller.value : 0.0;
        return Transform.rotate(
          angle: CelebratePop.angleAt(t),
          child: Transform.scale(scale: CelebratePop.scaleAt(t), child: child),
        );
      },
    );
  }
}
