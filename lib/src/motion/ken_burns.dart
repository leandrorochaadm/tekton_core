import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// Zoom reached at the end of the pass: small, the photo only "comes closer".
const double _endScale = 1.08;

/// How many [AppMotion.ambient] cycles one slow pass lasts.
const int _ambientsPerPass = 4;

/// A slow zoom and drift over a still photo (Ken Burns), played once and kept at the end.
///
/// For a cover photo, the hero image of a detail screen or onboarding art: the picture gently comes
/// closer. Clipped to its box. One pass of 4 × [AppMotion.ambient], then it stays still. Under reduce
/// motion the photo is still.
class KenBurns extends StatefulWidget {
  const KenBurns({
    super.key,
    required this.child,
    this.focus = Alignment.center,
  });

  /// Usually an `Image` with `fit: BoxFit.cover`.
  final Widget child;

  /// Point the zoom moves toward (a face, the subject of the photo).
  final Alignment focus;

  @override
  State<KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<KenBurns>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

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
    if (context.reduceMotion) return;
    final motion = context.motion;
    _controller.duration = motion.ambient * _ambientsPerPass;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final move = context.motion.move;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        child: RepaintBoundary(child: widget.child),
        builder: (context, child) => Transform.scale(
          scale: 1 + (_endScale - 1) * move.transform(_controller.value),
          alignment: widget.focus,
          child: child,
        ),
      ),
    );
  }
}
