import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// A dot with a soft ring that keeps pulsing, ONLY for something genuinely live right now
/// ("Ao vivo", "Gravando", "Online", a sync in progress).
///
/// Not for decoration: a loop on something that is not live is noise and drains attention. Always
/// pair it with a text label, so the state is not told by motion alone. Under reduce motion it is
/// a static dot.
class LivePulse extends StatefulWidget {
  const LivePulse({super.key, this.color, this.size = 8});

  /// Defaults to the theme's success color (`context.status.success`).
  final Color? color;

  /// Diameter of the dot. The ring is painted around it without taking layout space.
  final double size;

  @override
  State<LivePulse> createState() => _LivePulseState();
}

class _LivePulseState extends State<LivePulse>
    with SingleTickerProviderStateMixin {
  /// One calm beat; faster would read as an alarm.
  static const Duration _period = Duration(milliseconds: 1600);

  /// How far the ring grows, as a multiple of the dot radius.
  static const double _ringGrowth = 1.5;

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.status.success;
    final reduce = context.reduceMotion;
    return SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: _PulsePainter(
          color: color,
          progress: _controller,
          showRing: !reduce,
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter({
    required this.color,
    required this.progress,
    required this.showRing,
  }) : super(repaint: progress);

  final Color color;
  final Animation<double> progress;
  final bool showRing;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    if (showRing) {
      final t = Curves.easeOut.transform(progress.value);
      final ringRadius = radius * (1 + _LivePulseState._ringGrowth * t);
      canvas.drawCircle(
        center,
        ringRadius,
        Paint()..color = color.withValues(alpha: 0.45 * (1 - t)),
      );
    }
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PulsePainter old) =>
      old.color != color ||
      old.showRing != showRing ||
      old.progress != progress;
}
