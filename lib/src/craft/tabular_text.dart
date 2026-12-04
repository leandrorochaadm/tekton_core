import 'package:flutter/painting.dart';

/// Tabular figures for numbers that change while on screen.
///
/// Every digit gets the same width, so a counter, a timer, a price that updates or a
/// column of amounts does not jiggle sideways as the value changes. Leave static and
/// decorative numbers (a big hero figure, a phone number) with the default proportional
/// figures: they read better.
extension TabularText on TextStyle {
  /// This style with the `tnum` feature on, keeping any other font features already set.
  TextStyle get tabular {
    const feature = FontFeature.tabularFigures();
    final current = fontFeatures ?? const <FontFeature>[];
    if (current.contains(feature)) return this;
    return copyWith(fontFeatures: [...current, feature]);
  }
}
