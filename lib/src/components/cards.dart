import 'package:flutter/material.dart';

import '../craft/app_shadows.dart';
import '../craft/image_outline.dart';
import '../craft/nested_surface.dart';
import '../motion/animated_count.dart';
import '../motion/ken_burns.dart';
import '../motion/press_scale.dart';
import '../motion/tilt_on_touch.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'list_tiles.dart';

/// Card fill per mode: the surface in light mode; one step up in dark mode, where depth comes from
/// lighter surfaces, not from shadows.
Color _cardColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? context.colors.surfaceContainerHigh
        : context.colors.surface;

/// Wraps [child] with the card press (scale) and button semantics when [onTap] is set.
Widget _pressable({
  required Widget child,
  required VoidCallback? onTap,
  String? semanticLabel,
}) {
  if (onTap == null) {
    return Semantics(label: semanticLabel, container: true, child: child);
  }
  return Semantics(
    button: true,
    label: semanticLabel,
    container: true,
    child: PressScale(onTap: onTap, child: child),
  );
}

/// A surface for a group of content, optionally tappable, optionally led by a media header.
///
/// Depth is [AppShadows.soft] (a faint ring in dark mode), never a solid gray border. The
/// [media] header sits flush with the top corners and gets an [ImageOutline] so a light photo
/// does not melt into the card. Tapping scales the whole card a little ([PressScale]).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.media,
    this.mediaAspectRatio = 16 / 9,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Image or illustration above the content, clipped to the card's top corners.
  final Widget? media;
  final double mediaAspectRatio;
  final EdgeInsetsGeometry padding;

  /// Read by screen readers before the content (useful when the card is a single tap target).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    const top = BorderRadius.vertical(
      top: Radius.circular(AppRadius.standard),
    );
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: _cardColor(context),
        borderRadius: AppRadius.all,
        boxShadow: AppShadows.soft(Theme.of(context).colorScheme),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.all,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (media != null)
              ImageOutline(
                radius: top,
                child: AspectRatio(
                  aspectRatio: mediaAspectRatio,
                  child: media,
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
    return _pressable(
      child: card,
      onTap: onTap,
      semanticLabel: semanticLabel,
    );
  }
}

/// A key figure: label, a big tabular number that counts to each new value, and the change
/// against a [baseline] ("+R$ 120,00 em relação a outubro"). No sparkline or decoration: the
/// number is the content.
class AppStatCard extends StatelessWidget {
  const AppStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.format,
    this.baseline,
    this.comparison,
    this.formatChange,
    this.higherIsBetter = true,
    this.onTap,
  });

  final String label;
  final num value;
  final String Function(num) format;

  /// Previous value; null hides the change line.
  final num? baseline;

  /// What [baseline] is ("em relação a outubro"). Say it: a change without a reference is noise.
  final String? comparison;

  /// Formats the absolute change; defaults to [format].
  final String Function(num)? formatChange;
  final bool higherIsBetter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final colors = context.colors;
    final baseline = this.baseline;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s4,
        children: [
          Text(
            label,
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          AnimatedCount(
            value: value,
            format: format,
            style: text.headlineMedium?.copyWith(
              color: colors.onSurface,
            ),
          ),
          if (baseline != null)
            AppChangeIndicator(
              change: value - baseline,
              format: formatChange ?? format,
              higherIsBetter: higherIsBetter,
              comparison: comparison,
            ),
        ],
      ),
    );
  }
}

/// An image card: the picture inset by 8 with the concentric radius and an [ImageOutline], then
/// a title and subtitle.
///
/// Alive by default: the picture slowly comes closer once ([KenBurns]) and, when tappable, the card
/// leans toward the finger ([TiltOnTouch]) and shrinks with a spring ([PressScale]).
///
/// Pass [heroTag] (e.g. `HeroScope.list.tagFor(id)`) to fly the image to the detail screen. With a
/// hero the picture stays still, so it lands on the detail screen without a jump in size.
class AppMediaCard extends StatelessWidget {
  const AppMediaCard({
    super.key,
    required this.image,
    required this.title,
    this.subtitle,
    this.onTap,
    this.heroTag,
    this.aspectRatio = 4 / 3,
  });

  final Widget image;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Object? heroTag;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final colors = context.colors;
    const inset = AppSpacing.s8;
    final card = NestedSurface.builder(
      padding: inset,
      radius: AppRadius.standard + inset,
      color: _cardColor(context),
      shadows: AppShadows.soft(Theme.of(context).colorScheme),
      builder: (context, inner) {
        Widget picture = ImageOutline(
          radius: inner,
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: heroTag == null ? KenBurns(child: image) : image,
          ),
        );
        if (heroTag != null) picture = Hero(tag: heroTag!, child: picture);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            picture,
            Padding(
              padding: const EdgeInsets.fromLTRB(
                inset,
                AppSpacing.s12,
                inset,
                inset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: text.titleMedium?.copyWith(color: colors.onSurface),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
    return _pressable(
      child: onTap == null ? card : TiltOnTouch(child: card),
      onTap: onTap,
    );
  }
}
