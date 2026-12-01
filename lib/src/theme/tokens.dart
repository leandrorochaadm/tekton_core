import 'package:flutter/painting.dart';

/// 4 pt spacing scale. Widgets never use loose numbers for padding or gaps.
abstract final class AppSpacing {
  static const s4 = 4.0,
      s8 = 8.0,
      s12 = 12.0,
      s16 = 16.0,
      s24 = 24.0,
      s32 = 32.0,
      s48 = 48.0;
}

/// The single radius chosen in the visual direction, plus the pill shape for chips.
abstract final class AppRadius {
  static const standard = 12.0;
  static const pill = 999.0;
  static const all = BorderRadius.all(Radius.circular(standard));
}

/// Fixed paddings shared by the theme.
abstract final class AppInsets {
  /// Buttons: vertical room so a label wrapped at 200% font does not touch the border.
  static const button = EdgeInsets.symmetric(
    horizontal: AppSpacing.s24,
    vertical: AppSpacing.s12,
  );
}

/// Fixed sizes that do not change between light and dark. Screen-specific sizes are added here too.
abstract final class AppSizes {
  static const touchTarget = 48.0;
  static const borderThin = 1.0;
  static const borderFocus = 2.0;

  /// Display titles stop growing past this system font scale (they are already large): no word breaks at 200%.
  static const displayMaxTextScale = 1.5;

  /// From this system font scale on, side-by-side content stacks and segmented controls become chips.
  static const largeTextScale = 1.5;
}
