import 'package:flutter/painting.dart';

/// Stroke weight of a Phosphor icon in its outline form.
///
/// Craft rule: the icon stroke matches the weight of the text beside it, so the two read as one
/// line. A thin icon next to a 600 label looks faded; a bold icon next to 400 body text shouts.
/// The filled variant is not a weight: it marks the active/selected state (see `AppIconPair.of`).
enum AppIconWeight {
  thin,
  light,
  regular,
  bold;

  /// The weight that matches text drawn with [fontWeight] (null counts as 400).
  ///
  /// - 100–200 -> [thin]
  /// - 300 -> [light]
  /// - 400–500 -> [regular] (body text and labels: the kit's common case)
  /// - 600 and up -> [bold] (the kit's emphasis weight)
  static AppIconWeight forText(FontWeight? fontWeight) {
    final value = (fontWeight ?? FontWeight.w400).value;
    if (value <= 200) return thin;
    if (value <= 300) return light;
    if (value <= 500) return regular;
    return bold;
  }
}
