import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// Scale the pop starts from: small, never from nothing.
const double _startScale = 0.8;

/// Share of the pop over which the opacity reaches 1 (it shows fast, then bounces).
const double _fadeShare = 0.4;

/// Makes its child appear with a playful pop: it grows past its size and settles, once, when inserted.
///
/// For things that arrive to be noticed: a badge just unlocked, a mascot, a new item in a cart, a reward
/// card. Uses [AppMotion.pop] and the overshoot of [AppMotion.pressRelease]. For sections and text use
/// `Reveal` (calmer); for lists, `AppListView`. Under reduce motion the child shows in place at once.
class PopIn extends StatefulWidget {
  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.alignment = Alignment.center,
  });

  final Widget child;

  /// Wait before popping (to follow another element), part of the same single animation.
  final Duration delay;

  /// Point the child grows from: the corner of the button it came from, the center by default.
  final Alignment alignment;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    // Created up front: creating it lazily in dispose would look up the context after it is gone.
    _controller;
  }

  CurvedAnimation? _scale;
  CurvedAnimation? _opacity;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reduceMotion) return;
    final motion = context.motion;
    final total = widget.delay + motion.pop;
    final start = widget.delay.inMicroseconds / total.inMicroseconds;
    _controller.duration = total;
    _scale = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: motion.pressRelease),
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, start + (1 - start) * _fadeShare),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _scale?.dispose();
    _opacity?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = _scale;
    final opacity = _opacity;
    if (scale == null || opacity == null) return widget.child;
    return FadeTransition(
      opacity: opacity,
      child: AnimatedBuilder(
        animation: scale,
        child: widget.child,
        builder: (context, child) => Transform.scale(
          scale: _startScale + (1 - _startScale) * scale.value,
          alignment: widget.alignment,
          child: child,
        ),
      ),
    );
  }
}
