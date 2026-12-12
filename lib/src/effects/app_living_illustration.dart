import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/tone.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// How much the circle grows at the peak of a breath.
const double _breathScale = 0.04;

/// How much the halo grows by the end of a cycle.
const double _haloGrowth = 0.25;

/// Opacity of the halo at its peak.
const double _haloMaxOpacity = 0.5;

/// The halo border width, as a share of the illustration size.
const double _haloBorderShare = 1 / 28;

/// The icon size, as a share of the illustration size.
const double _iconShare = 0.5;

/// A living illustration for empty and error states, drawn in code in the colors of the theme.
///
/// The circle breathes, the icon floats and a halo grows and fades. It plays `AppMotion.ambientCycles` cycles of
/// `AppMotion.ambient` and then stops at rest (never an endless loop). With "reduce motion" on it is still from the
/// first frame. Without [semanticLabel] it is decorative and hidden from screen readers.
class AppLivingIllustration extends StatefulWidget {
  const AppLivingIllustration({
    super.key,
    required this.icon,
    this.tone = AppTone.info,
    this.size = AppSizes.illustration,
    this.semanticLabel,
  });

  final IconData icon;
  final AppTone tone;
  final double size;

  /// Read by screen readers; null makes the illustration decorative.
  final String? semanticLabel;

  @override
  State<AppLivingIllustration> createState() => _AppLivingIllustrationState();
}

class _AppLivingIllustrationState extends State<AppLivingIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    if (context.reduceMotion) {
      if (_controller.isAnimating) _controller.stop();
      _controller.value = 1.0;
      _started = true;
      return;
    }
    // Decided once, on insertion: rebuilding the screen never plays it again.
    if (_started) return;
    _started = true;
    _controller.duration = motion.ambient * motion.ambientCycles;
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
    final colors = context.tone(widget.tone);
    final size = widget.size;
    final cycles = motion.ambientCycles;

    final circle = RepaintBoundary(
      child: DecoratedBox(
        decoration:
            BoxDecoration(color: colors.container, shape: BoxShape.circle),
        child: SizedBox.square(dimension: size),
      ),
    );
    final icon = RepaintBoundary(
      child:
          Icon(widget.icon, size: size * _iconShare, color: colors.onContainer),
    );
    final halo = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border:
            Border.all(color: colors.accent, width: size * _haloBorderShare),
      ),
      child: SizedBox.square(dimension: size),
    );

    Widget art = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final value = _controller.value;
        final cycle = value >= 1.0 ? 1.0 : (value * cycles) % 1.0;
        final p = motion.standard.transform(cycle);
        final wave = math.sin(math.pi * p);
        return SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Opacity(
                opacity: _haloMaxOpacity * wave,
                child: Transform.scale(scale: 1 + _haloGrowth * p, child: halo),
              ),
              Transform.scale(scale: 1 + _breathScale * wave, child: circle),
              Transform.translate(
                offset: Offset(0, -AppSpacing.s4 * math.sin(2 * math.pi * p)),
                child: icon,
              ),
            ],
          ),
        );
      },
    );

    final label = widget.semanticLabel;
    art = ExcludeSemantics(child: art);
    if (label == null) return art;
    return Semantics(label: label, image: true, child: art);
  }
}
