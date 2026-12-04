import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// An outer surface whose inner content gets the concentric radius automatically.
///
/// Nested rounded shapes only look right when `outer = inner + padding`. Pass the outer
/// [radius] and the [padding]; the child is clipped to `AppRadius.nested(radius, padding)`.
/// By default the outer radius is `AppRadius.standard + padding`, so the inner content
/// keeps the theme radius.
///
/// Use [NestedSurface.builder] when the inner content draws its own shape (a filled
/// button, an image with [ImageOutline], a colored panel) and needs the radius value:
///
/// ```dart
/// NestedSurface.builder(
///   padding: AppSpacing.s8,
///   builder: (context, inner) => ImageOutline(radius: inner, child: image),
/// )
/// ```
///
/// Past 24 of padding the two layers read as separate surfaces; pick each radius on its
/// own instead of nesting.
class NestedSurface extends StatelessWidget {
  /// Clips [child] to the inner radius.
  const NestedSurface({
    super.key,
    required Widget this.child,
    this.padding = AppSpacing.s8,
    this.radius,
    this.color,
    this.shadows,
    this.border,
  }) : builder = null;

  /// Hands the inner radius to [builder] and does not clip.
  const NestedSurface.builder({
    super.key,
    required NestedSurfaceBuilder this.builder,
    this.padding = AppSpacing.s8,
    this.radius,
    this.color,
    this.shadows,
    this.border,
  }) : child = null;

  final Widget? child;
  final NestedSurfaceBuilder? builder;

  /// Gap between the outer edge and the inner content, on every side.
  final double padding;

  /// Outer corner radius. Defaults to `AppRadius.standard + padding`.
  final double? radius;

  /// Outer fill. Defaults to the theme surface color.
  final Color? color;

  /// Outer shadows, e.g. `AppShadows.soft(brightness)`.
  final List<BoxShadow>? shadows;

  /// Outer border, e.g. a `Hairline.side(context)`.
  final BoxBorder? border;

  /// The outer radius used for the given [padding] and optional explicit [radius].
  static double outerRadiusFor(double padding, {double? radius}) =>
      radius ?? AppRadius.standard + padding;

  /// The inner radius used for the given [padding] and optional explicit [radius].
  static double innerRadiusFor(double padding, {double? radius}) =>
      AppRadius.nested(outerRadiusFor(padding, radius: radius), padding);

  @override
  Widget build(BuildContext context) {
    final outer = outerRadiusFor(padding, radius: radius);
    final inner =
        BorderRadius.circular(innerRadiusFor(padding, radius: radius));
    final content = builder?.call(context, inner) ??
        ClipRRect(borderRadius: inner, child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(outer),
        boxShadow: shadows,
        border: border,
      ),
      child: Padding(padding: EdgeInsets.all(padding), child: content),
    );
  }
}

/// Builds the inner content of a [NestedSurface] with its concentric [innerRadius].
typedef NestedSurfaceBuilder = Widget Function(
  BuildContext context,
  BorderRadius innerRadius,
);
