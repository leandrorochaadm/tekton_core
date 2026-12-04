import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Static film grain over a surface: a tile of procedural noise painted once and cached.
///
/// When it fits: a hero, an onboarding page, a poster-like empty state or a flat brand
/// color block that looks too digital. One texture per screen, never animated, never over
/// a list or a form. Keep [opacity] at 0.08 or less across a whole screen, up to 0.15
/// inside a single card, and 0.05 or less (or nothing) over running text.
///
/// The noise tile (dark specks in light mode, light specks in dark mode) is generated
/// once per text color and reused by every instance. It ignores the pointer and is
/// excluded from semantics.
class GrainOverlay extends StatelessWidget {
  const GrainOverlay({super.key, this.opacity = 0.04, this.child})
      : assert(
          opacity >= 0 && opacity <= 0.15,
          'Grain past 0.15 stops being texture and becomes dirt.',
        );

  /// Strength of the grain, 0 to 0.15.
  final double opacity;

  /// Content under the grain. When null, the grain fills the available space (use it
  /// as a layer in a Stack).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final grain = Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _GrainPainter(
                tile: GrainTile.of(Theme.of(context).colorScheme.onSurface),
                opacity: opacity,
              ),
            ),
          ),
        ),
      ),
    );
    if (child == null) {
      return SizedBox.expand(child: Stack(children: [grain]));
    }
    return Stack(fit: StackFit.passthrough, children: [child!, grain]);
  }
}

/// The cached noise tile behind [GrainOverlay].
abstract final class GrainTile {
  /// Side of the square tile in logical pixels.
  static const size = 128;

  static final Map<Color, ui.Image> _cache = {};

  /// The tile tinted with [base] (the theme's text color), generated on first use.
  static ui.Image of(Color base) => _cache[base] ??= _generate(base);

  static ui.Image _generate(Color base) {
    // Fixed seed: the grain looks the same on every run and every screen.
    final random = math.Random(7);
    // Three alpha buckets give the specks some depth without one draw call each.
    final buckets = List.generate(3, (_) => <double>[]);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final n = random.nextDouble();
        if (n < 0.45) continue;
        buckets[((n - 0.45) / 0.55 * 3).floor().clamp(0, 2)]
          ..add(x + 0.5)
          ..add(y + 0.5);
      }
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (var i = 0; i < buckets.length; i++) {
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(buckets[i]),
        Paint()
          ..color = base.withValues(alpha: 0.35 + 0.3 * i)
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.square,
      );
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(size, size);
    picture.dispose();
    return image;
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter({required this.tile, required this.opacity});

  final ui.Image tile;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity == 0 || size.isEmpty) return;
    final paint = Paint()
      ..shader = ImageShader(
        tile,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      )
      ..color = Color.fromRGBO(0, 0, 0, opacity);
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_GrainPainter old) =>
      old.tile != tile || old.opacity != opacity;
}
