/// The font families bundled with tekton_core (weights 400, 500 and 600, Latin and Latin Extended).
///
/// Each value carries the [family] name declared in this package's `pubspec.yaml`. Use it with
/// `package: 'tekton_core'` (or through [AppFontPairing] and `AppTypography`, which do it for you).
/// Screen labels for a font picker live in the app's UI layer, never here.
enum AppFontFamily {
  /// Geometric sans with open, round numbers; the kit's default voice.
  ///
  /// Best for: fintech, data and everyday utility apps. Avoid for: long-form reading or anything that
  /// should feel literary or playful.
  manrope(
    'Manrope',
    isSerif: false,
    isMonospace: false,
    hasTabularFigures: true,
  ),

  /// Quiet, exact grotesk with tight forms and no flourish.
  ///
  /// Best for: dashboards, finance, B2B and pro tools that want calm precision. Avoid for: kids,
  /// lifestyle or warm brands (it reads cool). Has no `tnum` feature: pair it with a mono for
  /// changing figures.
  hostGrotesk(
    'Host Grotesk',
    isSerif: false,
    isMonospace: false,
    hasTabularFigures: false,
  ),

  /// Warm, friendly sans with soft geometric shapes and generous x-height; very readable body text.
  ///
  /// Best for: consumer apps, services, health and lifestyle, body text under a characterful heading.
  /// Avoid for: dense technical tools where a stricter grotesk reads better.
  figtree(
    'Figtree',
    isSerif: false,
    isMonospace: false,
    hasTabularFigures: true,
  ),

  /// Rounded, bouncy sans with soft terminals.
  ///
  /// Best for: kids, habits, games, rewards and celebration headings. Avoid for: body text, finance,
  /// health or anything that needs to feel serious. Has no `tnum` feature.
  fredoka(
    'Fredoka',
    isSerif: false,
    isMonospace: false,
    hasTabularFigures: false,
  ),

  /// Institutional sans designed for low vision: every letter and figure is easy to tell apart.
  ///
  /// Best for: government, health, education, public services and older audiences. Avoid for:
  /// fashion, luxury or expressive brands (it is plain on purpose).
  atkinsonHyperlegibleNext(
    'Atkinson Hyperlegible Next',
    isSerif: false,
    isMonospace: false,
    hasTabularFigures: true,
  ),

  /// Serif made for reading on screens (text optical size), calm and sturdy.
  ///
  /// Best for: articles, books, notes, journaling, long descriptions. Avoid for: small UI labels and
  /// buttons in data-heavy screens.
  literata(
    'Literata',
    isSerif: true,
    isMonospace: false,
    hasTabularFigures: true,
  ),

  /// Warm display serif with a Clarendon, slightly slab character.
  ///
  /// Best for: headlines in food, hospitality, local shops and editorial apps. Avoid for: body text
  /// and dense tables.
  besley('Besley', isSerif: true, isMonospace: false, hasTabularFigures: true),

  /// Friendly sans with slightly rounded corners and sturdy figures.
  ///
  /// Best for: practical everyday apps with personality (mobility, habits, personal finance). Avoid for:
  /// long-form reading or anything that should feel literary or formal.
  rubik('Rubik', isSerif: false, isMonospace: false, hasTabularFigures: true),

  /// Expressive grotesk with ink traps and quirky details (display optical size).
  ///
  /// Best for: headlines in editorial, creative and consumer products with personality. Avoid for:
  /// body text and conservative domains (banking, government).
  bricolageGrotesque(
    'Bricolage Grotesque',
    isSerif: false,
    isMonospace: false,
    hasTabularFigures: true,
  ),

  /// Engineered monospace: every glyph has the same width, so figures always line up.
  ///
  /// Best for: amounts, timers, codes, IDs and small metadata. Avoid for: headings and paragraphs.
  ibmPlexMono(
    'IBM Plex Mono',
    isSerif: false,
    isMonospace: true,
    hasTabularFigures: true,
  );

  const AppFontFamily(
    this.family, {
    required this.isSerif,
    required this.isMonospace,
    required this.hasTabularFigures,
  });

  /// The family name declared in `pubspec.yaml`.
  final String family;

  /// True for serif faces; their body text gets a taller line height.
  final bool isSerif;

  /// True when every glyph has the same width (figures are tabular by design).
  final bool isMonospace;

  /// True when the font ships the OpenType `tnum` feature (or is monospaced), so `.tabular` has an effect.
  final bool hasTabularFigures;

  /// The package that bundles the font files.
  static const String package = 'tekton_core';
}
