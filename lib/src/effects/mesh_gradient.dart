import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A soft multi-point gradient: blurred color blobs over a base color.
///
/// When it fits: the background of a hero, onboarding, a marketing or "about" page of a
/// tech product, a premium upsell. Not app chrome: never behind lists, forms, app bars or
/// navigation, where it fights with content. Keep the colors close in hue (the brand
/// color and two neighbors) and put text on it only with a contrast check.
///
/// [animate] adds a very slow drift (one loop every [period], at least 20 s) that reads
/// as calm, not as motion. The drift does not run when the user asked to reduce motion.
/// Each blob is a radial gradient that fades to transparent, so no blur filter is used.
class MeshGradient extends StatefulWidget {
  const MeshGradient({
    super.key,
    required this.colors,
    this.background,
    this.animate = false,
    this.period = const Duration(seconds: 30),
    this.spread = 0.75,
    this.child,
  });

  /// Shortest drift loop allowed.
  static const minPeriod = Duration(seconds: 20);

  /// Blob colors, placed around the area in order. Two to five work best.
  final List<Color> colors;

  /// Base color under the blobs. Defaults to the first color.
  final Color? background;

  /// Whether the blobs drift slowly. Ignored under reduce motion.
  final bool animate;

  /// Duration of one full drift loop, at least [minPeriod].
  final Duration period;

  /// Blob radius as a fraction of the longest side.
  final double spread;

  /// Content on top of the gradient.
  final Widget? child;

  @override
  State<MeshGradient> createState() => _MeshGradientState();
}

class _MeshGradientState extends State<MeshGradient>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.period);

  @override
  void initState() {
    super.initState();
    assert(widget.colors.length >= 2, 'A mesh needs at least two colors.');
    assert(
      widget.period >= MeshGradient.minPeriod,
      'Faster drift reads as motion, not atmosphere.',
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncDrift();
  }

  @override
  void didUpdateWidget(MeshGradient oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.period;
    _syncDrift();
  }

  void _syncDrift() {
    final drift = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (drift && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!drift && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _MeshPainter(
          colors: widget.colors,
          background: widget.background ?? widget.colors.first,
          spread: widget.spread,
          drift: _controller,
        ),
        child: widget.child ?? const SizedBox.expand(),
      ),
    );
  }
}

class _MeshPainter extends CustomPainter {
  _MeshPainter({
    required this.colors,
    required this.background,
    required this.spread,
    required this.drift,
  }) : super(repaint: drift);

  final List<Color> colors;
  final Color background;
  final double spread;
  final Animation<double> drift;

  // Anchors spread around the area so blobs overlap without stacking in one corner.
  static const _anchors = [
    Offset(0.15, 0.2),
    Offset(0.85, 0.15),
    Offset(0.75, 0.85),
    Offset(0.2, 0.8),
    Offset(0.5, 0.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = background);
    final radius = size.longestSide * spread;
    final turn = drift.value * 2 * math.pi;
    for (var i = 0; i < colors.length; i++) {
      final anchor = _anchors[i % _anchors.length];
      final phase = i * 1.7;
      final center = Offset(
        (anchor.dx + 0.08 * math.sin(turn + phase)) * size.width,
        (anchor.dy + 0.08 * math.cos(turn + phase)) * size.height,
      );
      final color = colors[i];
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color,
            color.withValues(alpha: color.a * 0.5),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(_MeshPainter old) =>
      old.background != background ||
      old.spread != spread ||
      old.drift != drift ||
      !_sameColors(old.colors, colors);

  static bool _sameColors(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
