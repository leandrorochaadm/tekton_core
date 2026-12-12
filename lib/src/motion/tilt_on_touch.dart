import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// Strongest tilt, in radians (about 7 degrees): the card leans, it does not flip.
const double _maxTilt = 0.12;

/// Perspective depth of the 3D tilt.
const double _perspective = 0.0015;

/// Makes a card lean toward the finger while it is touched and spring back when released.
///
/// For a hero card, a reward, a collectible, a plan card in a paywall: the card reacts to the finger like
/// a physical object. Taps still reach the child. The way back uses [AppMotion.springBouncy], so it wobbles
/// once and rests. Under reduce motion the card does not tilt.
class TiltOnTouch extends StatefulWidget {
  const TiltOnTouch({super.key, required this.child});

  final Widget child;

  @override
  State<TiltOnTouch> createState() => _TiltOnTouchState();
}

class _TiltOnTouchState extends State<TiltOnTouch>
    with SingleTickerProviderStateMixin {
  /// Tilt target from the finger: x leans around the vertical axis, y around the horizontal one (-1..1).
  Offset _tilt = Offset.zero;

  /// Share of [_tilt] applied: 1 while touched, springs to 0 on release.
  late final AnimationController _amount =
      AnimationController.unbounded(vsync: this, value: 0);

  @override
  void initState() {
    super.initState();
    // Created up front: creating it lazily in dispose would look up the context after it is gone.
    _amount;
  }

  void _follow(Offset local, Size size) {
    if (context.reduceMotion || size.isEmpty) return;
    final x = (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0);
    final y = (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0);
    setState(() => _tilt = Offset(x, y));
    _amount
      ..stop()
      ..value = 1;
  }

  void _release() {
    if (_amount.value == 0) return;
    _amount.animateWith(
      SpringSimulation(context.motion.springBouncy, _amount.value, 0, 0),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        Size sizeOf() => context.size ?? Size.zero;
        return Listener(
          onPointerDown: (e) => _follow(e.localPosition, sizeOf()),
          onPointerMove: (e) => _follow(e.localPosition, sizeOf()),
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: AnimatedBuilder(
            animation: _amount,
            child: widget.child,
            builder: (context, child) {
              final a = _amount.value;
              if (a == 0) return child!;
              final transform = Matrix4.identity()
                ..setEntry(3, 2, _perspective)
                ..rotateX(-_tilt.dy * _maxTilt * a)
                ..rotateY(_tilt.dx * _maxTilt * a);
              return Transform(
                transform: transform,
                alignment: Alignment.center,
                child: child,
              );
            },
          ),
        );
      },
    );
  }
}
