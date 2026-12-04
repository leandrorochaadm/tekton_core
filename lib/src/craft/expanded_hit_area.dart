import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';

/// Grows the tap target of a small control to at least [minSize] without changing layout.
///
/// A 20 px checkbox or close icon keeps its visual size and its place in the row, but a
/// tap up to `(minSize - size) / 2` away from its edge still lands on it. Taps are
/// forwarded to the child's center.
///
/// Limits: the parent only hit-tests inside its own bounds, so give the control room
/// (padding or row height) for the extra area to be reachable. Never let two expanded
/// areas overlap: the one painted last wins and the other becomes hard to hit.
class ExpandedHitArea extends SingleChildRenderObjectWidget {
  const ExpandedHitArea({
    super.key,
    required Widget super.child,
    this.minSize = AppSizes.touchTarget,
  });

  /// Minimum width and height of the tappable area, centered on the child.
  final double minSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderExpandedHitArea(minSize: minSize);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderExpandedHitArea renderObject,
  ) {
    renderObject.minSize = minSize;
  }
}

/// Render object of [ExpandedHitArea]: same size as the child, larger hit area.
class RenderExpandedHitArea extends RenderProxyBox {
  RenderExpandedHitArea({required this.minSize});

  /// Minimum width and height of the tappable area. Read on every hit test.
  double minSize;

  /// The area that accepts taps, in local coordinates.
  Rect get hitRect {
    final dx = math.max(0.0, (minSize - size.width) / 2);
    final dy = math.max(0.0, (minSize - size.height) / 2);
    return Rect.fromLTRB(-dx, -dy, size.width + dx, size.height + dy);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (child == null || !hitRect.contains(position)) return false;
    // Same trick as Material's padded tap target: when the tap is outside the
    // child, force it to the child's center so it reacts as if touched directly.
    final inside = (Offset.zero & size).contains(position)
        ? position
        : size.center(Offset.zero);
    final hit = result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(inside),
      position: inside,
      hitTest: (result, position) => child!.hitTest(result, position: inside),
    );
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}
