import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme_context.dart';

/// Scales its child down a little while it is pressed and springs it back, so a tap feels physical.
///
/// Goes to [AppMotion.pressScale] (0.96) on pointer down and back on up or cancel, with the small
/// overshoot of [AppMotion.pressRelease]. A light haptic tick confirms each tap (also when the child
/// handles the tap itself); a scroll or drag that starts on it does not vibrate. The scale is
/// retargeted from wherever it is, so a quick tap or a drag-away never jumps. Under reduce motion
/// the scale changes instantly (no animation), and the tap and the haptic still work.
///
/// Use it on custom pressables (cards, tiles, big buttons). Do not stack it on Material buttons
/// that already have their own press feedback.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.scale,
    this.haptic = true,
  });

  final Widget child;

  /// Called on tap. When null, only the press feedback is shown (the child handles the tap).
  final VoidCallback? onTap;

  /// When false there is no scale and [onTap] is not called.
  final bool enabled;

  /// Overrides [AppMotion.pressScale] for this widget.
  final double? scale;

  /// Light haptic tick on tap, on by default (mobile only; ignored elsewhere by the platform).
  final bool haptic;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  /// Where the pointer went down; null once it moved past the touch slop (a scroll, not a tap).
  Offset? _tapOrigin;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _onPointerDown(PointerDownEvent event) {
    _tapOrigin = event.position;
    _setPressed(true);
  }

  void _onPointerMove(PointerMoveEvent event) {
    final origin = _tapOrigin;
    if (origin != null && (event.position - origin).distance > kTouchSlop) {
      _tapOrigin = null;
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    // With onTap the haptic fires in _handleTap; without it the child owns the tap, so a pointer
    // that went up without moving counts as one.
    if (widget.haptic && widget.onTap == null && _tapOrigin != null) {
      HapticFeedback.lightImpact();
    }
    _tapOrigin = null;
    _setPressed(false);
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _tapOrigin = null;
    _setPressed(false);
  }

  void _handleTap() {
    if (widget.haptic) HapticFeedback.lightImpact();
    widget.onTap?.call();
  }

  @override
  void didUpdateWidget(PressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final down = _pressed && widget.enabled;
    Widget result = AnimatedScale(
      scale: down ? (widget.scale ?? motion.pressScale) : 1.0,
      // Down is instant-feeling; the way back is a touch longer so the overshoot reads as a spring.
      duration: context.duration((m) => down ? m.press : m.fast),
      curve: down ? motion.emphasized : motion.pressRelease,
      child: widget.child,
    );
    if (!widget.enabled) return result;
    result = Listener(
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerCancel,
      child: result,
    );
    if (widget.onTap == null) return result;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: result,
    );
  }
}
