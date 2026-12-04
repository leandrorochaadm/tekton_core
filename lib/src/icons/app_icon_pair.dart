import 'package:flutter/widgets.dart';

import 'app_icon_weight.dart';

/// One icon concept in every outline weight plus its filled variant.
///
/// Outline by default, filled when active or selected (navigation tab, favorite, chosen chip):
/// filling everything erases the active state. All fields are const [IconData] from the
/// per-style Phosphor classes, which keeps icon tree-shaking working.
@immutable
final class AppIconPair {
  const AppIconPair({
    required this.thin,
    required this.light,
    required this.regular,
    required this.bold,
    required this.fill,
  });

  final IconData thin;
  final IconData light;
  final IconData regular;
  final IconData bold;

  /// The filled variant, for the active/selected state only.
  final IconData fill;

  /// The outline in [weight] (follows the adjacent text weight).
  IconData outline(AppIconWeight weight) => switch (weight) {
        AppIconWeight.thin => thin,
        AppIconWeight.light => light,
        AppIconWeight.regular => regular,
        AppIconWeight.bold => bold,
      };

  /// [fill] when [active], otherwise the outline in [weight].
  IconData of({
    required bool active,
    AppIconWeight weight = AppIconWeight.regular,
  }) =>
      active ? fill : outline(weight);
}
