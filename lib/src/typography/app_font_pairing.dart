import 'package:flutter/foundation.dart';

import 'app_font_family.dart';

/// A heading face, a body face and an optional face for figures, chosen to work together.
///
/// [heading] drives display, headline and `titleLarge`; [body] drives the remaining titles, body and
/// labels; [numbers] is used by `AppTypography.figures` for amounts and timers (falls back to [body]).
@immutable
final class AppFontPairing {
  const AppFontPairing({
    required this.heading,
    required this.body,
    this.numbers,
  });

  final AppFontFamily heading;
  final AppFontFamily body;
  final AppFontFamily? numbers;

  /// The face used for figures: [numbers] when set, otherwise [body].
  AppFontFamily get figures => numbers ?? body;

  /// Manrope throughout with IBM Plex Mono figures: clean, technical, open numbers. The kit's default.
  ///
  /// Fintech, data and utility apps.
  static const AppFontPairing technical = AppFontPairing(
    heading: AppFontFamily.manrope,
    body: AppFontFamily.manrope,
    numbers: AppFontFamily.ibmPlexMono,
  );

  /// Host Grotesk throughout with IBM Plex Mono figures: quiet and exact.
  ///
  /// Dashboards, finance, B2B and pro tools.
  static const AppFontPairing precise = AppFontPairing(
    heading: AppFontFamily.hostGrotesk,
    body: AppFontFamily.hostGrotesk,
    numbers: AppFontFamily.ibmPlexMono,
  );

  /// Besley headlines over Figtree text: a warm serif voice with an easy sans to read.
  ///
  /// Food, hospitality, local shops and services with a human touch.
  static const AppFontPairing warm = AppFontPairing(
    heading: AppFontFamily.besley,
    body: AppFontFamily.figtree,
  );

  /// Bricolage Grotesque headlines over Literata text: magazine character, comfortable reading.
  ///
  /// Articles, newsletters, content and culture apps.
  static const AppFontPairing editorial = AppFontPairing(
    heading: AppFontFamily.bricolageGrotesque,
    body: AppFontFamily.literata,
    numbers: AppFontFamily.ibmPlexMono,
  );

  /// Literata throughout: one calm reading serif for everything.
  ///
  /// Books, notes, journaling and reading-first apps.
  static const AppFontPairing literary = AppFontPairing(
    heading: AppFontFamily.literata,
    body: AppFontFamily.literata,
  );

  /// Fredoka headlines over Figtree text: round and cheerful, still readable.
  ///
  /// Kids, habits, streaks, rewards and casual games.
  static const AppFontPairing friendly = AppFontPairing(
    heading: AppFontFamily.fredoka,
    body: AppFontFamily.figtree,
  );

  /// Bricolage Grotesque headlines over Figtree text: personality up front, friendly body.
  ///
  /// Consumer products and creative tools that want to stand out.
  static const AppFontPairing expressive = AppFontPairing(
    heading: AppFontFamily.bricolageGrotesque,
    body: AppFontFamily.figtree,
  );

  /// Atkinson Hyperlegible Next throughout with IBM Plex Mono figures: plain and easy to read.
  ///
  /// Government, health, education, public services and older audiences.
  static const AppFontPairing institutional = AppFontPairing(
    heading: AppFontFamily.atkinsonHyperlegibleNext,
    body: AppFontFamily.atkinsonHyperlegibleNext,
    numbers: AppFontFamily.ibmPlexMono,
  );

  /// Rubik throughout: one friendly, sturdy sans for everything.
  ///
  /// Practical everyday apps with personality: mobility, habits and personal finance.
  static const AppFontPairing lively = AppFontPairing(
    heading: AppFontFamily.rubik,
    body: AppFontFamily.rubik,
  );

  /// Every curated pairing, for pickers and tests.
  static const List<AppFontPairing> values = [
    technical,
    precise,
    warm,
    editorial,
    literary,
    friendly,
    expressive,
    institutional,
    lively,
  ];
}
