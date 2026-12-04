import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// A single fade + rise entrance, for the one hero moment of a screen (a total, a result, a title).
///
/// Runs once when inserted, after [delay], with the strong ease-out of [AppMotion.enter]. Use it
/// sparingly: one per screen. Lists use `StaggeredEntrance` instead. Under reduce motion the child
/// is shown in place at once.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 12,
    this.duration,
  });

  final Widget child;

  /// Wait before starting (to follow another element), part of the same single animation.
  final Duration delay;

  /// How far below its place the child starts, in logical pixels. Small: it rises, it does not fly.
  final double offsetY;

  /// Defaults to [AppMotion.medium].
  final Duration? duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _progress;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final motion = context.motion;
    if (context.reduceMotion) {
      _progress = const AlwaysStoppedAnimation(1);
      return;
    }
    final run = widget.duration ?? motion.medium;
    final total = widget.delay + run;
    // The delay lives inside the same controller (no Timer): nothing to cancel, nothing pending.
    final start = total == Duration.zero
        ? 0.0
        : widget.delay.inMicroseconds / total.inMicroseconds;
    _controller.duration = total;
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: motion.enter),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    final progress = _progress;
    if (progress is CurvedAnimation) progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FadeTransition animates the opacity layer directly; Opacity inside a builder rebuilds it every frame.
    return FadeTransition(
      opacity: _progress,
      child: AnimatedBuilder(
        animation: _progress,
        child: widget.child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, widget.offsetY * (1 - _progress.value)),
          child: child,
        ),
      ),
    );
  }
}
