import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// A check mark drawn stroke by stroke inside a circle, for the moment something succeeded.
///
/// The circle fades in scaling from 0.95 (never from 0), then the check is drawn along its path.
/// Runs once when inserted. Pair it with a short text ("Pronto!") so success is not told by motion
/// alone. Under reduce motion it shows the finished check at once.
class SuccessCheck extends StatefulWidget {
  const SuccessCheck({super.key, this.size = 48, this.color, this.duration});

  final double size;

  /// Defaults to the theme's success color (`context.status.success`).
  final Color? color;

  /// Whole sequence; defaults to [AppMotion.slow].
  final Duration? duration;

  @override
  State<SuccessCheck> createState() => _SuccessCheckState();
}

class _SuccessCheckState extends State<SuccessCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reduceMotion) {
      _controller.value = 1;
      return;
    }
    _controller.duration = widget.duration ?? context.motion.slow;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final color = widget.color ?? context.status.success;
    final circle = Interval(0, 0.5, curve: motion.emphasized);
    final stroke = Interval(0.3, 1, curve: motion.emphasized);
    return Semantics(
      label: 'Concluído',
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final appear = circle.transform(t);
            return Opacity(
              opacity: appear,
              child: Transform.scale(
                scale: 0.95 + 0.05 * appear,
                child: CustomPaint(
                  painter: _CheckPainter(
                    color: color,
                    progress: stroke.transform(t),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.color, required this.progress});

  final Color color;

  /// How much of the check stroke is drawn, 0..1.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      s / 2,
      Paint()..color = color.withValues(alpha: 0.14),
    );
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(s * 0.29, s * 0.52)
      ..lineTo(s * 0.44, s * 0.66)
      ..lineTo(s * 0.72, s * 0.37);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final drawn = Path();
    for (final metric in path.computeMetrics()) {
      drawn.addPath(
        metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)),
        Offset.zero,
      );
    }
    canvas.drawPath(drawn, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.color != color || old.progress != progress;
}
