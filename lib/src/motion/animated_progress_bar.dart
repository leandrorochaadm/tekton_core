import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// A rounded progress bar that glides to each new [value] instead of jumping.
///
/// Only paint changes (no layout per frame). Colors come from the theme: [ColorScheme.primary] on
/// [ColorScheme.surfaceContainerHighest]. Screen readers get the percentage. Under reduce motion
/// the bar jumps straight to the new value.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.height = 6,
    this.color,
    this.backgroundColor,
    this.duration,
    this.semanticsLabel,
  });

  /// Progress from 0 to 1 (clamped).
  final double value;
  final double height;

  /// Fill color; defaults to [ColorScheme.primary].
  final Color? color;

  /// Track color; defaults to [ColorScheme.surfaceContainerHighest].
  final Color? backgroundColor;

  /// Defaults to [AppMotion.medium].
  final Duration? duration;

  /// What is progressing, read before the percentage (e.g. "Meta do mês").
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticsLabel,
      value: '${(target * 100).round()}%',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: target),
          duration: motionDuration(context, duration ?? motion.medium),
          curve: motion.emphasized,
          builder: (context, current, _) => CustomPaint(
            painter: _BarPainter(
              value: current,
              fill: color ?? colors.primary,
              track: backgroundColor ?? colors.surfaceContainerHighest,
              textDirection: Directionality.of(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.value,
    required this.fill,
    required this.track,
    required this.textDirection,
  });

  final double value;
  final Color fill, track;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, radius),
      Paint()..color = track,
    );
    if (value <= 0) return;
    final width = size.width * value;
    final left = textDirection == TextDirection.rtl ? size.width - width : 0.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 0, width, size.height),
        radius,
      ),
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value ||
      old.fill != fill ||
      old.track != track ||
      old.textDirection != textDirection;
}
