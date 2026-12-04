import 'package:flutter/material.dart';

import '../craft/hairline.dart';
import '../theme/tokens.dart';

/// A card whose border and surface light up softly around the mouse pointer.
///
/// When it fits: a grid of feature or plan cards on web and desktop, where a hover
/// response makes the grid feel alive. Use it on a few cards per screen, not on every
/// list row. On touch there is no hover, so the card is a plain card with a hairline
/// border: nothing to turn off. The glow fades in and out with the motion tokens and
/// appears instantly (no fade) under reduce motion.
class SpotlightCard extends StatefulWidget {
  const SpotlightCard({
    super.key,
    required this.child,
    this.glowColor,
    this.color,
    this.borderRadius = AppRadius.all,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.glowRadius = 220,
  });

  final Widget child;

  /// Color of the glow. Defaults to the theme primary color.
  final Color? glowColor;

  /// Card fill. Defaults to the theme surface color.
  final Color? color;

  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  /// Radius of the lit area around the pointer, in logical pixels.
  final double glowRadius;

  /// Fade duration of the glow when the pointer enters or leaves.
  static const fade = Duration(milliseconds: 200);

  @override
  State<SpotlightCard> createState() => _SpotlightCardState();
}

class _SpotlightCardState extends State<SpotlightCard>
    with SingleTickerProviderStateMixin {
  final _pointer = ValueNotifier<Offset?>(null);
  late final AnimationController _intensity =
      AnimationController(vsync: this, duration: SpotlightCard.fade);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _intensity.duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : SpotlightCard.fade;
  }

  @override
  void dispose() {
    _pointer.dispose();
    _intensity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (event) {
        _pointer.value = event.localPosition;
        _intensity.forward();
      },
      onHover: (event) => _pointer.value = event.localPosition,
      onExit: (_) => _intensity.reverse(),
      child: CustomPaint(
        foregroundPainter: _SpotlightPainter(
          pointer: _pointer,
          intensity: _intensity,
          glow: widget.glowColor ?? scheme.primary,
          borderRadius: widget.borderRadius,
          radius: widget.glowRadius,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.color ?? scheme.surface,
            borderRadius: widget.borderRadius,
            border: Border.fromBorderSide(Hairline.side(context)),
          ),
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({
    required this.pointer,
    required this.intensity,
    required this.glow,
    required this.borderRadius,
    required this.radius,
  }) : super(repaint: Listenable.merge([pointer, intensity]));

  final ValueNotifier<Offset?> pointer;
  final Animation<double> intensity;
  final Color glow;
  final BorderRadius borderRadius;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final at = pointer.value;
    final t = intensity.value;
    if (at == null || t == 0) return;
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    final light = Rect.fromCircle(center: at, radius: radius);
    // A faint wash on the surface...
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [glow.withValues(alpha: 0.08 * t), glow.withValues(alpha: 0)],
        ).createShader(light),
    );
    canvas.restore();
    // ...and a brighter border near the pointer.
    canvas.drawRRect(
      rrect.deflate(AppSizes.borderThin / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.borderThin
        ..shader = RadialGradient(
          colors: [glow.withValues(alpha: 0.6 * t), glow.withValues(alpha: 0)],
        ).createShader(light),
    );
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.glow != glow ||
      old.borderRadius != borderRadius ||
      old.radius != radius ||
      old.pointer != pointer ||
      old.intensity != intensity;
}
