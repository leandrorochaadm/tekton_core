import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A 1 px inner outline over an image, so its edge holds on any background.
///
/// A photo with a light sky disappears into a white card, and a dark photo melts into a
/// dark screen. The outline is pure black at 10% in light mode and pure white at 10% in
/// dark mode: never tinted with the brand color, which would read as a border, not as an
/// edge. It is drawn inside the image bounds (no layout change) and ignores the pointer.
///
/// ```dart
/// ImageOutline(
///   radius: AppRadius.all,
///   child: Image.network(url, fit: BoxFit.cover),
/// )
/// ```
class ImageOutline extends StatelessWidget {
  const ImageOutline({super.key, required this.child, this.radius});

  final Widget child;

  /// Corner radius of the image; the child is clipped to it. Square corners when null.
  final BorderRadius? radius;

  /// Opacity of the outline color in both modes.
  static const opacity = 0.1;

  /// The outline color: the theme's text color (near black in light, near white in dark) at 10%.
  static Color colorFor(ColorScheme scheme) =>
      scheme.onSurface.withValues(alpha: opacity);

  @override
  Widget build(BuildContext context) {
    final color = colorFor(Theme.of(context).colorScheme);
    final clipped =
        radius == null ? child : ClipRRect(borderRadius: radius!, child: child);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        clipped,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: color, width: AppSizes.imageOutline),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
