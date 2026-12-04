import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// The meaning a colored surface carries. Components take a tone, never a raw color, so the
/// same meaning gets the same colors on every screen and in both modes.
enum AppTone { neutral, info, success, warning, danger }

/// Colors of one [AppTone], all taken from the theme.
@immutable
class AppToneColors {
  const AppToneColors({
    required this.container,
    required this.onContainer,
    required this.accent,
    required this.onAccent,
  });

  /// Soft background (banner, icon tile).
  final Color container;

  /// Text on [container].
  final Color onContainer;

  /// Strong color: icons, dots, the filled background of a swipe action.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;
}

/// Alpha of an [AppTone] accent blended over the surface when the scheme has no container role
/// for it (success, warning): enough to read as tinted, not enough to compete with content.
const double _tintAlpha = 0.16;

/// The theme color ([ColorScheme.surface] or [ColorScheme.onSurface]) that reads best on [background].
Color _readableOn(Color background, ColorScheme c) {
  final bg = background.computeLuminance();
  double contrast(Color fg) {
    final l = fg.computeLuminance();
    return (math.max(l, bg) + 0.05) / (math.min(l, bg) + 0.05);
  }

  return contrast(c.onSurface) >= contrast(c.surface) ? c.onSurface : c.surface;
}

/// Resolves an [AppTone] against the current theme.
extension AppToneContext on BuildContext {
  /// Success and warning come from [AppStatusColors]; always paired with an icon or text so the
  /// meaning is not told by color alone.
  AppToneColors tone(AppTone tone) {
    final c = colors;
    Color tint(Color accent) => Color.alphaBlend(
          accent.withValues(alpha: _tintAlpha),
          c.surface,
        );
    return switch (tone) {
      AppTone.neutral => AppToneColors(
          container: c.surfaceContainerHighest,
          onContainer: c.onSurface,
          accent: c.onSurfaceVariant,
          onAccent: c.surface,
        ),
      AppTone.info => AppToneColors(
          container: c.primaryContainer,
          onContainer: c.onPrimaryContainer,
          accent: c.primary,
          onAccent: c.onPrimary,
        ),
      AppTone.success => AppToneColors(
          container: tint(status.success),
          onContainer: c.onSurface,
          accent: status.success,
          onAccent: c.surface,
        ),
      AppTone.warning => AppToneColors(
          container: tint(status.warning),
          onContainer: c.onSurface,
          accent: status.warning,
          onAccent: _readableOn(status.warning, c),
        ),
      AppTone.danger => AppToneColors(
          container: c.errorContainer,
          onContainer: c.onErrorContainer,
          accent: c.error,
          onAccent: c.onError,
        ),
    };
  }
}
