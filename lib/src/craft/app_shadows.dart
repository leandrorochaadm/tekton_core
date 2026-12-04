import 'package:flutter/material.dart';

/// Layered, neutral, transparent shadows for cards, buttons and floating surfaces.
///
/// Each list stacks a 1 px ring (it works as the border), a tight contact shadow and a
/// wider ambient one. Colors come from the [ColorScheme] (`shadow` for depth, `onSurface` for the
/// dark-mode ring) with low alpha, so a white-label theme can retint them and they still adapt to
/// any background, image or brand color under them. Use them instead of a solid
/// border on surfaces that need depth; dividers and layout separators stay as borders
/// (see `Hairline`).
///
/// Dark mode: shadows barely show on a dark background, so depth there comes from
/// surface steps (a raised surface is a lighter one, e.g. `colorScheme.surfaceContainerHigh`).
/// The dark lists are only a faint white ring plus a deep shadow that separates the
/// surface from busy content behind it.
abstract final class AppShadows {
  /// Resting depth: cards, list groups, inputs on a tinted background.
  static List<BoxShadow> soft(ColorScheme scheme) {
    final shadow = scheme.shadow;
    return switch (scheme.brightness) {
      Brightness.light => [
          BoxShadow(color: shadow.withValues(alpha: 0.06), spreadRadius: 1),
          BoxShadow(
            color: shadow.withValues(alpha: 0.06),
            offset: const Offset(0, 1),
            blurRadius: 2,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: shadow.withValues(alpha: 0.04),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      Brightness.dark => [
          BoxShadow(
            color: scheme.onSurface.withValues(alpha: 0.08),
            spreadRadius: 1,
          ),
        ],
    };
  }

  /// Lifted depth: menus, popovers, a dragged item, a card on hover.
  static List<BoxShadow> raised(ColorScheme scheme) {
    final shadow = scheme.shadow;
    return switch (scheme.brightness) {
      Brightness.light => [
          BoxShadow(color: shadow.withValues(alpha: 0.08), spreadRadius: 1),
          BoxShadow(
            color: shadow.withValues(alpha: 0.08),
            offset: const Offset(0, 4),
            blurRadius: 8,
            spreadRadius: -2,
          ),
          BoxShadow(
            color: shadow.withValues(alpha: 0.08),
            offset: const Offset(0, 12),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
      Brightness.dark => [
          BoxShadow(
            color: scheme.onSurface.withValues(alpha: 0.13),
            spreadRadius: 1,
          ),
          BoxShadow(
            color: shadow.withValues(alpha: 0.4),
            offset: const Offset(0, 12),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
    };
  }
}
