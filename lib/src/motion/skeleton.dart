import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// A placeholder block with the rough shape of content that is still loading.
///
/// Wrap a group of these in [Skeleton] to get the shimmer. The color comes from the theme
/// ([ColorScheme.surfaceContainerHighest]).
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height, this.radius});

  final double? width;
  final double? height;

  /// Defaults to [AppRadius.small].
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height ?? AppSpacing.s16,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: radius ?? BorderRadius.circular(AppRadius.small),
      ),
    );
  }
}

/// Runs a subtle shimmer across its [SkeletonBox] children while content loads.
///
/// Loading is a real ongoing state, so this loop is allowed; remove the skeleton as soon as the
/// content arrives (a `StateSwitcher` does the swap). Screen readers hear "Carregando" once
/// instead of the placeholder shapes. Under reduce motion the blocks stay still.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// When false, shows [child] as is (no shimmer, normal semantics).
  final bool enabled;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  /// Slow sweep: a fast shimmer looks anxious.
  static const Duration _period = Duration(milliseconds: 1400);

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _period);

  bool get _shimmer => widget.enabled && !context.reduceMotion;

  void _sync() {
    if (_shimmer) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Skeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final highlight = context.colors.surface.withValues(alpha: 0.55);
    Widget content = widget.child;
    if (_shimmer) {
      content = AnimatedBuilder(
        animation: _controller,
        child: content,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              highlight.withValues(alpha: 0),
              highlight,
              highlight.withValues(alpha: 0),
            ],
            stops: const [0.35, 0.5, 0.65],
            transform: _SlideGradient(_controller.value),
          ).createShader(bounds),
          child: child,
        ),
      );
    }
    return Semantics(
      label: 'Carregando',
      child: ExcludeSemantics(child: content),
    );
  }
}

/// Moves the gradient from fully left of the bounds to fully right as [t] goes 0 -> 1.
class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.t);

  final double t;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (2 * t - 1), 0, 0);
}
