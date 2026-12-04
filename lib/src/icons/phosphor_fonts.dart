/// Font families of the Phosphor 2.1 icons bundled with this package (MIT, see
/// `assets/fonts/Phosphor/LICENSE`), one per weight.
///
/// The fonts ship here instead of through `phosphor_flutter` because that package subclasses
/// [IconData], which became a final class in Flutter 3.44: depending on it would break every app
/// on 3.44+. Plain const [IconData] with these families keeps icon tree-shaking on.
abstract final class PhosphorFonts {
  static const package = 'tekton_core';
  static const thin = 'PhosphorThin';
  static const light = 'PhosphorLight';
  static const regular = 'PhosphorRegular';
  static const bold = 'PhosphorBold';
  static const fill = 'PhosphorFill';
}
