import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/tone.dart';
import '../theme/app_motion.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// Ring thickness, as a share of its size.
const double _strokeShare = 0.1;

/// A circular progress (daily goal, lesson, level) that fills smoothly from the old value to the new one.
///
/// Put the number or an icon in [child], at the center. Changes take [AppMotion.slow] with
/// [AppMotion.move]; pair the moment the goal is hit with `CelebratePop` and `CelebrationBurst`. Colors come
/// from [tone]. The screen reader reads the percentage. Under reduce motion the ring jumps to the value.
class AnimatedProgressRing extends StatelessWidget {
  const AnimatedProgressRing({
    super.key,
    required this.value,
    this.size = AppSizes.illustration,
    this.tone = AppTone.success,
    this.child,
    this.semanticLabel,
  });

  /// Progress from 0 to 1 (clamped).
  final double value;
  final double size;
  final AppTone tone;
  final Widget? child;

  /// What the ring measures, read before the percentage ("Meta do dia").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.tone(tone);
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(target * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: target),
        duration: context.duration((m) => m.slow),
        curve: context.motion.move,
        builder: (context, progress, child) => CustomPaint(
          painter: _RingPainter(
            progress: progress,
            track: colors.container,
            fill: colors.accent,
          ),
          child: child,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.fill,
  });

  final double progress;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * _strokeShare;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = track);
    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint..color = fill,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.track != track || old.fill != fill;
}
