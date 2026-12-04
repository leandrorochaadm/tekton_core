import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme_context.dart';

/// Scales its child down a little while it is pressed, so a tap feels physical.
///
/// Goes to [AppMotion.pressScale] (0.96) on pointer down and back on up or cancel. The scale is
/// retargeted from wherever it is, so a quick tap or a drag-away never jumps. Under reduce motion
/// the scale changes instantly (no animation), and the tap still works.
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
    this.haptic = false,
  });

  final Widget child;

  /// Called on tap. When null, only the press feedback is shown (the child handles the tap).
  final VoidCallback? onTap;

  /// When false there is no scale and [onTap] is not called.
  final bool enabled;

  /// Overrides [AppMotion.pressScale] for this widget.
  final double? scale;

  /// Light haptic tick on tap (mobile only; ignored elsewhere by the platform).
  final bool haptic;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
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
    final target =
        _pressed && widget.enabled ? (widget.scale ?? motion.pressScale) : 1.0;
    Widget result = AnimatedScale(
      scale: target,
      duration: context.duration((m) => m.press),
      curve: motion.emphasized,
      child: widget.child,
    );
    if (!widget.enabled) return result;
    result = Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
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
