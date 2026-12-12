import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'app_haptic.dart';

/// How many confetti pieces a burst throws: few, so it stays light.
const int _particleCount = 24;

/// Base seed: the burst looks the same every time, and tests are stable. Each burst adds its index.
const int _seed = 80;

/// Consecutive bursts that fill the duration of the celebration.
const int _burstCount = 4;

/// Size of a confetti piece, as a share of the shortest side of the area.
const double _pieceShare = 0.018;

/// How far a piece flies from the center, as a share of the shortest side of the area.
const double _reachShare = 0.45;

/// How far a piece falls by the end, as a share of the height of the area.
const double _fallShare = 0.35;

/// A light confetti that plays once when it is inserted and then draws nothing.
///
/// Few pieces in the colors of the `ColorScheme`, thrown in 4 bursts in a row over `AppMotion.celebration`. It never
/// takes touches nor is read by the screen reader. With "reduce motion" on, it draws nothing at all. [onDone] is
/// called once, at the end of the last burst (at once when there is nothing to play). A strong vibration
/// ([haptic], [AppHaptic.achievement] by default) marks the win when it plays, also under reduce motion.
class CelebrationBurst extends StatefulWidget {
  const CelebrationBurst({
    super.key,
    this.play = true,
    this.onDone,
    this.particlesKey,
    this.haptic = AppHaptic.achievement,
  });

  /// Whether the confetti plays when it is inserted.
  final bool play;

  /// Called once when the celebration ends.
  final VoidCallback? onDone;

  /// Key put on the widget that paints the pieces (drawn only while it plays).
  final Key? particlesKey;

  /// Vibration played once when the celebration starts; null for none.
  final AppHaptic? haptic;

  /// Which burst is playing and how far along it is, for the controller [value] (0..1).
  @visibleForTesting
  static ({int index, double progress}) burstPhase(double value) {
    final index = math.min((value * _burstCount).floor(), _burstCount - 1);
    return (index: index, progress: value * _burstCount - index);
  }

  @override
  State<CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  // Created up front: creating it lazily in dispose would look up the context after it is gone.
  late final AnimationController _controller;
  late final List<List<_Particle>> _particles;
  bool _started = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decided once, on insertion: rebuilding the screen never plays it again.
    if (_started) return;
    _started = true;
    if (widget.play) widget.haptic?.play();
    if (!widget.play || context.reduceMotion) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone?.call();
      });
      return;
    }
    final colors = context.colors;
    final palette = [
      colors.primary,
      colors.secondary,
      colors.tertiary,
      colors.primaryContainer,
    ];
    _particles = [
      for (var i = 0; i < _burstCount; i++)
        _Particle.scatter(palette, seed: _seed + i),
    ];
    _playing = true;
    _controller.duration = context.motion.celebration;
    _controller.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _playing = false);
      widget.onDone?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_playing) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          key: widget.particlesKey,
          size: Size.infinite,
          painter: _BurstPainter(_particles, _controller),
        ),
      ),
    );
  }
}

/// One confetti piece: where it flies to, how it spins and its color.
class _Particle {
  const _Particle({
    required this.angle,
    required this.reach,
    required this.spin,
    required this.color,
  });

  /// Scatters [_particleCount] pieces around the circle, colors taken in turn from [palette].
  static List<_Particle> scatter(List<Color> palette, {required int seed}) {
    final random = math.Random(seed);
    return [
      for (var i = 0; i < _particleCount; i++)
        _Particle(
          angle: (i / _particleCount) * 2 * math.pi + random.nextDouble() * 0.4,
          reach: 0.5 + random.nextDouble() * 0.5,
          spin: (random.nextDouble() - 0.5) * 4 * math.pi,
          color: palette[i % palette.length],
        ),
    ];
  }

  final double angle;

  /// Share of the full reach this piece flies.
  final double reach;

  /// Turns over the whole burst, in radians.
  final double spin;

  final Color color;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.bursts, this.progress) : super(repaint: progress);

  final List<List<_Particle>> bursts;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = CelebrationBurst.burstPhase(progress.value);
    final t = phase.progress;
    // Flies out fast and slows down, then fades away in the second half.
    final out = Curves.easeOutCubic.transform(t);
    final opacity = t < 0.5 ? 1.0 : 1 - (t - 0.5) * 2;
    final shortest = size.shortestSide;
    final piece = shortest * _pieceShare;
    final center = size.center(Offset.zero);
    final paint = Paint();
    for (final particle in bursts[phase.index]) {
      final distance = shortest * _reachShare * particle.reach * out;
      final position = center +
          Offset(
            math.cos(particle.angle) * distance,
            math.sin(particle.angle) * distance +
                size.height * _fallShare * t * t,
          );
      paint.color =
          particle.color.withValues(alpha: particle.color.a * opacity);
      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(particle.spin * t)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece,
            height: piece * 0.5,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) => oldDelegate.bursts != bursts;
}
