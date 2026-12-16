import 'package:flutter/material.dart';

/// Colors of the highlight call to action ([AppButtonVariant.highlight]): a flat [base] with a
/// lighter [shine] band sweeping across it and a colored [shadow] under it.
///
/// Optional: when the theme does not register it, [AppHighlightTheme.of] derives the colors from
/// the [ColorScheme] (primary as base), so apps that never heard of it look the same as before.
/// Register it in `ThemeData.extensions` to give the highlight its own color (an amber call to
/// action on a blue app, say).
@immutable
class AppHighlightTheme extends ThemeExtension<AppHighlightTheme> {
  const AppHighlightTheme({
    required this.base,
    required this.shine,
    required this.onBase,
    required this.shadow,
    required this.focusRing,
  });

  /// Derives the colors from [scheme]: primary as base, a lighter primary as shine.
  factory AppHighlightTheme.fromColorScheme(ColorScheme scheme) => AppHighlightTheme(
        base: scheme.primary,
        shine: Color.alphaBlend(
          scheme.onPrimary.withValues(alpha: 0.28),
          scheme.primary,
        ),
        onBase: scheme.onPrimary,
        shadow: scheme.primary,
        focusRing: scheme.onSurface,
      );

  /// The theme's registered highlight colors, or the ones derived from its [ColorScheme].
  static AppHighlightTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppHighlightTheme>() ?? AppHighlightTheme.fromColorScheme(theme.colorScheme);
  }

  /// Flat fill of the button.
  final Color base;

  /// Lighter band that sweeps across the [base].
  final Color shine;

  /// Label and icon color over the [base].
  final Color onBase;

  /// Color of the glow under the button (painted with partial opacity).
  final Color shadow;

  /// Outline drawn while the button has keyboard focus.
  final Color focusRing;

  @override
  AppHighlightTheme copyWith({
    Color? base,
    Color? shine,
    Color? onBase,
    Color? shadow,
    Color? focusRing,
  }) =>
      AppHighlightTheme(
        base: base ?? this.base,
        shine: shine ?? this.shine,
        onBase: onBase ?? this.onBase,
        shadow: shadow ?? this.shadow,
        focusRing: focusRing ?? this.focusRing,
      );

  @override
  AppHighlightTheme lerp(
    covariant ThemeExtension<AppHighlightTheme>? other,
    double t,
  ) {
    if (other is! AppHighlightTheme) return this;
    return AppHighlightTheme(
      base: Color.lerp(base, other.base, t)!,
      shine: Color.lerp(shine, other.shine, t)!,
      onBase: Color.lerp(onBase, other.onBase, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
    );
  }
}
