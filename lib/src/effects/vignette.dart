import 'package:flutter/material.dart';

/// Darkens the edges of a surface so the eye settles on the center.
///
/// When it fits: over a full-bleed photo, a hero image with text on it, a media viewer
/// or a splash. Not on lists, cards with data or forms: it hides content at the edges.
/// Keep [strength] low (0.15–0.35); a heavy vignette looks like a filter, not light.
class Vignette extends StatelessWidget {
  const Vignette({
    super.key,
    this.child,
    this.strength = 0.25,
    this.color,
  }) : assert(strength >= 0 && strength <= 1, 'strength goes from 0 to 1.');

  /// Content under the vignette. When null, it fills the available space.
  final Widget? child;

  /// Opacity of [color] at the corners, 0 to 1.
  final double strength;

  /// Edge color. Defaults to the theme's `scrim`; a light color works over very light photos.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.scrim;
    final overlay = Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 0.9,
              colors: [
                color.withValues(alpha: 0),
                color.withValues(alpha: 0),
                color.withValues(alpha: strength),
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
        ),
      ),
    );
    if (child == null) {
      return SizedBox.expand(child: Stack(children: [overlay]));
    }
    return Stack(fit: StackFit.passthrough, children: [child!, overlay]);
  }
}
