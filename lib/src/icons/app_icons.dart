// GENERATED from Phosphor 2.1 code points. Concept list mirrors references/library/icons.md
// in the flutter-ui-design skill; keep both in sync.
import 'package:flutter/widgets.dart';

import 'app_icon_pair.dart';
import 'phosphor_fonts.dart';

const _package = PhosphorFonts.package;
const _thin = PhosphorFonts.thin;
const _light = PhosphorFonts.light;
const _regular = PhosphorFonts.regular;
const _bold = PhosphorFonts.bold;
const _fill = PhosphorFonts.fill;

/// Semantic icon catalog on Phosphor: one name per concept, every weight plus the filled variant.
///
/// Use the concept, not the drawing: `AppIcons.delete`, not "trash". Each entry is a const
/// [AppIconPair] and the class is a [staticIconProvider], so only the glyphs an app actually
/// references reach the subset icon font (an app that uses no icon ships almost none of them;
/// `--no-tree-shake-icons` is never needed). Keep every member `static const`.
///
/// No sparkle/magic-wand concept on purpose: the sparkle is the cliche mark of generated UI
/// (anti-slop I3) and explains nothing about what a button does.
@staticIconProvider
abstract final class AppIcons {
  // --- Navigation ---

  static const home = AppIconPair(
    thin: IconData(0xe2c2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2c2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2c2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2c2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2c2, fontFamily: _fill, fontPackage: _package),
  );

  static const menu = AppIconPair(
    thin: IconData(0xe2f0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2f0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2f0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2f0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2f0, fontFamily: _fill, fontPackage: _package),
  );

  static const back = AppIconPair(
    thin: IconData(0xe058, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe058, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe058, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe058, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe058, fontFamily: _fill, fontPackage: _package),
  );

  static const forward = AppIconPair(
    thin: IconData(0xe06c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe06c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe06c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe06c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe06c, fontFamily: _fill, fontPackage: _package),
  );

  static const arrowUp = AppIconPair(
    thin: IconData(0xe08e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe08e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe08e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe08e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe08e, fontFamily: _fill, fontPackage: _package),
  );

  static const arrowDown = AppIconPair(
    thin: IconData(0xe03e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe03e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe03e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe03e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe03e, fontFamily: _fill, fontPackage: _package),
  );

  static const chevronLeft = AppIconPair(
    thin: IconData(0xe138, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe138, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe138, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe138, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe138, fontFamily: _fill, fontPackage: _package),
  );

  static const chevronRight = AppIconPair(
    thin: IconData(0xe13a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe13a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe13a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe13a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe13a, fontFamily: _fill, fontPackage: _package),
  );

  static const chevronDown = AppIconPair(
    thin: IconData(0xe136, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe136, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe136, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe136, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe136, fontFamily: _fill, fontPackage: _package),
  );

  static const chevronUp = AppIconPair(
    thin: IconData(0xe13c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe13c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe13c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe13c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe13c, fontFamily: _fill, fontPackage: _package),
  );

  static const externalLink = AppIconPair(
    thin: IconData(0xe5de, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe5de, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe5de, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe5de, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe5de, fontFamily: _fill, fontPackage: _package),
  );

  static const dashboard = AppIconPair(
    thin: IconData(0xe464, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe464, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe464, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe464, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe464, fontFamily: _fill, fontPackage: _package),
  );

  static const apps = AppIconPair(
    thin: IconData(0xe1fc, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1fc, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1fc, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1fc, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1fc, fontFamily: _fill, fontPackage: _package),
  );

  static const sidebar = AppIconPair(
    thin: IconData(0xeab6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeab6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeab6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeab6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeab6, fontFamily: _fill, fontPackage: _package),
  );

  static const explore = AppIconPair(
    thin: IconData(0xe1c8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1c8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1c8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1c8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1c8, fontFamily: _fill, fontPackage: _package),
  );

  static const signIn = AppIconPair(
    thin: IconData(0xe428, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe428, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe428, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe428, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe428, fontFamily: _fill, fontPackage: _package),
  );

  // --- Actions ---

  static const add = AppIconPair(
    thin: IconData(0xe3d4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3d4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3d4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3d4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3d4, fontFamily: _fill, fontPackage: _package),
  );

  static const addCircle = AppIconPair(
    thin: IconData(0xe3d6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3d6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3d6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3d6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3d6, fontFamily: _fill, fontPackage: _package),
  );

  static const remove = AppIconPair(
    thin: IconData(0xe32a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe32a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe32a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe32a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe32a, fontFamily: _fill, fontPackage: _package),
  );

  static const removeCircle = AppIconPair(
    thin: IconData(0xe32c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe32c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe32c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe32c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe32c, fontFamily: _fill, fontPackage: _package),
  );

  static const edit = AppIconPair(
    thin: IconData(0xe3b4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3b4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3b4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3b4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3b4, fontFamily: _fill, fontPackage: _package),
  );

  static const delete = AppIconPair(
    thin: IconData(0xe4a6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4a6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4a6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4a6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4a6, fontFamily: _fill, fontPackage: _package),
  );

  static const archive = AppIconPair(
    thin: IconData(0xe00c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe00c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe00c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe00c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe00c, fontFamily: _fill, fontPackage: _package),
  );

  static const share = AppIconPair(
    thin: IconData(0xe408, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe408, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe408, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe408, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe408, fontFamily: _fill, fontPackage: _package),
  );

  static const shareIos = AppIconPair(
    thin: IconData(0xeaf0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeaf0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeaf0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeaf0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeaf0, fontFamily: _fill, fontPackage: _package),
  );

  static const search = AppIconPair(
    thin: IconData(0xe30c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe30c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe30c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe30c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe30c, fontFamily: _fill, fontPackage: _package),
  );

  static const filter = AppIconPair(
    thin: IconData(0xe266, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe266, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe266, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe266, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe266, fontFamily: _fill, fontPackage: _package),
  );

  static const sort = AppIconPair(
    thin: IconData(0xe098, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe098, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe098, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe098, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe098, fontFamily: _fill, fontPackage: _package),
  );

  static const sortAscending = AppIconPair(
    thin: IconData(0xe444, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe444, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe444, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe444, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe444, fontFamily: _fill, fontPackage: _package),
  );

  static const sortDescending = AppIconPair(
    thin: IconData(0xe446, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe446, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe446, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe446, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe446, fontFamily: _fill, fontPackage: _package),
  );

  static const more = AppIconPair(
    thin: IconData(0xe1fe, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1fe, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1fe, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1fe, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1fe, fontFamily: _fill, fontPackage: _package),
  );

  static const moreVertical = AppIconPair(
    thin: IconData(0xe208, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe208, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe208, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe208, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe208, fontFamily: _fill, fontPackage: _package),
  );

  static const close = AppIconPair(
    thin: IconData(0xe4f6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4f6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4f6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4f6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4f6, fontFamily: _fill, fontPackage: _package),
  );

  static const check = AppIconPair(
    thin: IconData(0xe182, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe182, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe182, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe182, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe182, fontFamily: _fill, fontPackage: _package),
  );

  static const refresh = AppIconPair(
    thin: IconData(0xe036, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe036, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe036, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe036, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe036, fontFamily: _fill, fontPackage: _package),
  );

  static const download = AppIconPair(
    thin: IconData(0xe20c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe20c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe20c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe20c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe20c, fontFamily: _fill, fontPackage: _package),
  );

  static const upload = AppIconPair(
    thin: IconData(0xe4c0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4c0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4c0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4c0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4c0, fontFamily: _fill, fontPackage: _package),
  );

  static const copy = AppIconPair(
    thin: IconData(0xe1ca, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1ca, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1ca, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1ca, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1ca, fontFamily: _fill, fontPackage: _package),
  );

  static const paste = AppIconPair(
    thin: IconData(0xe196, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe196, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe196, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe196, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe196, fontFamily: _fill, fontPackage: _package),
  );

  static const undo = AppIconPair(
    thin: IconData(0xe08a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe08a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe08a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe08a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe08a, fontFamily: _fill, fontPackage: _package),
  );

  static const redo = AppIconPair(
    thin: IconData(0xe08c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe08c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe08c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe08c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe08c, fontFamily: _fill, fontPackage: _package),
  );

  static const save = AppIconPair(
    thin: IconData(0xe248, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe248, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe248, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe248, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe248, fontFamily: _fill, fontPackage: _package),
  );

  static const send = AppIconPair(
    thin: IconData(0xe396, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe396, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe396, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe396, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe396, fontFamily: _fill, fontPackage: _package),
  );

  static const printer = AppIconPair(
    thin: IconData(0xe3dc, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3dc, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3dc, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3dc, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3dc, fontFamily: _fill, fontPackage: _package),
  );

  static const link = AppIconPair(
    thin: IconData(0xe2e2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2e2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2e2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2e2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2e2, fontFamily: _fill, fontPackage: _package),
  );

  static const attach = AppIconPair(
    thin: IconData(0xe39a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe39a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe39a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe39a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe39a, fontFamily: _fill, fontPackage: _package),
  );

  static const pin = AppIconPair(
    thin: IconData(0xe3e2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3e2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3e2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3e2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3e2, fontFamily: _fill, fontPackage: _package),
  );

  static const expand = AppIconPair(
    thin: IconData(0xe0a2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0a2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0a2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0a2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0a2, fontFamily: _fill, fontPackage: _package),
  );

  static const collapse = AppIconPair(
    thin: IconData(0xe09a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe09a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe09a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe09a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe09a, fontFamily: _fill, fontPackage: _package),
  );

  static const dragHandle = AppIconPair(
    thin: IconData(0xeae2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeae2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeae2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeae2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeae2, fontFamily: _fill, fontPackage: _package),
  );

  static const swap = AppIconPair(
    thin: IconData(0xe83c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe83c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe83c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe83c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe83c, fontFamily: _fill, fontPackage: _package),
  );

  static const scan = AppIconPair(
    thin: IconData(0xebb6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xebb6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xebb6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xebb6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xebb6, fontFamily: _fill, fontPackage: _package),
  );

  static const qrCode = AppIconPair(
    thin: IconData(0xe3e6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3e6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3e6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3e6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3e6, fontFamily: _fill, fontPackage: _package),
  );

  static const barcode = AppIconPair(
    thin: IconData(0xe0b8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0b8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0b8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0b8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0b8, fontFamily: _fill, fontPackage: _package),
  );

  static const play = AppIconPair(
    thin: IconData(0xe3d0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3d0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3d0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3d0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3d0, fontFamily: _fill, fontPackage: _package),
  );

  static const pause = AppIconPair(
    thin: IconData(0xe39e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe39e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe39e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe39e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe39e, fontFamily: _fill, fontPackage: _package),
  );

  static const stop = AppIconPair(
    thin: IconData(0xe46c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe46c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe46c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe46c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe46c, fontFamily: _fill, fontPackage: _package),
  );

  static const microphone = AppIconPair(
    thin: IconData(0xe326, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe326, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe326, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe326, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe326, fontFamily: _fill, fontPackage: _package),
  );

  // --- Status and feedback ---

  static const success = AppIconPair(
    thin: IconData(0xe184, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe184, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe184, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe184, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe184, fontFamily: _fill, fontPackage: _package),
  );

  static const warning = AppIconPair(
    thin: IconData(0xe4e0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4e0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4e0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4e0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4e0, fontFamily: _fill, fontPackage: _package),
  );

  static const error = AppIconPair(
    thin: IconData(0xe4e2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4e2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4e2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4e2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4e2, fontFamily: _fill, fontPackage: _package),
  );

  static const cancelled = AppIconPair(
    thin: IconData(0xe4f8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4f8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4f8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4f8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4f8, fontFamily: _fill, fontPackage: _package),
  );

  static const info = AppIconPair(
    thin: IconData(0xe2ce, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2ce, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2ce, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2ce, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2ce, fontFamily: _fill, fontPackage: _package),
  );

  static const help = AppIconPair(
    thin: IconData(0xe3e8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3e8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3e8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3e8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3e8, fontFamily: _fill, fontPackage: _package),
  );

  static const loading = AppIconPair(
    thin: IconData(0xeb44, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeb44, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeb44, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeb44, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeb44, fontFamily: _fill, fontPackage: _package),
  );

  static const pending = AppIconPair(
    thin: IconData(0xe2b8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2b8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2b8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2b8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2b8, fontFamily: _fill, fontPackage: _package),
  );

  static const offline = AppIconPair(
    thin: IconData(0xe4f2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4f2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4f2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4f2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4f2, fontFamily: _fill, fontPackage: _package),
  );

  static const online = AppIconPair(
    thin: IconData(0xe4ea, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4ea, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4ea, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4ea, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4ea, fontFamily: _fill, fontPackage: _package),
  );

  static const cloudOff = AppIconPair(
    thin: IconData(0xe1b6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1b6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1b6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1b6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1b6, fontFamily: _fill, fontPackage: _package),
  );

  static const cloudDone = AppIconPair(
    thin: IconData(0xe1b0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1b0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1b0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1b0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1b0, fontFamily: _fill, fontPackage: _package),
  );

  static const syncing = AppIconPair(
    thin: IconData(0xe094, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe094, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe094, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe094, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe094, fontFamily: _fill, fontPackage: _package),
  );

  static const blocked = AppIconPair(
    thin: IconData(0xe3de, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3de, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3de, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3de, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3de, fontFamily: _fill, fontPackage: _package),
  );

  static const verified = AppIconPair(
    thin: IconData(0xe606, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe606, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe606, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe606, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe606, fontFamily: _fill, fontPackage: _package),
  );

  static const alert = AppIconPair(
    thin: IconData(0xe60c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe60c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe60c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe60c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe60c, fontFamily: _fill, fontPackage: _package),
  );

  // --- Money and finance ---

  static const wallet = AppIconPair(
    thin: IconData(0xe68a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe68a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe68a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe68a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe68a, fontFamily: _fill, fontPackage: _package),
  );

  static const card = AppIconPair(
    thin: IconData(0xe1d2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1d2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1d2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1d2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1d2, fontFamily: _fill, fontPackage: _package),
  );

  static const transfer = AppIconPair(
    thin: IconData(0xe0a0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0a0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0a0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0a0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0a0, fontFamily: _fill, fontPackage: _package),
  );

  static const bank = AppIconPair(
    thin: IconData(0xe0b4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0b4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0b4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0b4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0b4, fontFamily: _fill, fontPackage: _package),
  );

  static const receipt = AppIconPair(
    thin: IconData(0xe3ec, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3ec, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3ec, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3ec, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3ec, fontFamily: _fill, fontPackage: _package),
  );

  static const invoice = AppIconPair(
    thin: IconData(0xee42, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xee42, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xee42, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xee42, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xee42, fontFamily: _fill, fontPackage: _package),
  );

  static const coins = AppIconPair(
    thin: IconData(0xe78e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe78e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe78e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe78e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe78e, fontFamily: _fill, fontPackage: _package),
  );

  static const money = AppIconPair(
    thin: IconData(0xe588, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe588, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe588, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe588, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe588, fontFamily: _fill, fontPackage: _package),
  );

  static const payment = AppIconPair(
    thin: IconData(0xea8c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xea8c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xea8c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xea8c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xea8c, fontFamily: _fill, fontPackage: _package),
  );

  static const chartUp = AppIconPair(
    thin: IconData(0xe156, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe156, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe156, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe156, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe156, fontFamily: _fill, fontPackage: _package),
  );

  static const chartDown = AppIconPair(
    thin: IconData(0xe8b6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe8b6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe8b6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe8b6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe8b6, fontFamily: _fill, fontPackage: _package),
  );

  static const goal = AppIconPair(
    thin: IconData(0xe47c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe47c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe47c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe47c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe47c, fontFamily: _fill, fontPackage: _package),
  );

  static const budget = AppIconPair(
    thin: IconData(0xea04, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xea04, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xea04, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xea04, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xea04, fontFamily: _fill, fontPackage: _package),
  );

  static const calculator = AppIconPair(
    thin: IconData(0xe538, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe538, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe538, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe538, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe538, fontFamily: _fill, fontPackage: _package),
  );

  static const discount = AppIconPair(
    thin: IconData(0xe60a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe60a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe60a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe60a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe60a, fontFamily: _fill, fontPackage: _package),
  );

  static const vault = AppIconPair(
    thin: IconData(0xe76e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe76e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe76e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe76e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe76e, fontFamily: _fill, fontPackage: _package),
  );

  static const cashback = AppIconPair(
    thin: IconData(0xed40, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xed40, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xed40, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xed40, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xed40, fontFamily: _fill, fontPackage: _package),
  );

  // --- Time ---

  static const clock = AppIconPair(
    thin: IconData(0xe19a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe19a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe19a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe19a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe19a, fontFamily: _fill, fontPackage: _package),
  );

  static const timer = AppIconPair(
    thin: IconData(0xed2c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xed2c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xed2c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xed2c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xed2c, fontFamily: _fill, fontPackage: _package),
  );

  static const stopwatch = AppIconPair(
    thin: IconData(0xe492, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe492, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe492, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe492, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe492, fontFamily: _fill, fontPackage: _package),
  );

  static const calendar = AppIconPair(
    thin: IconData(0xe10a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe10a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe10a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe10a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe10a, fontFamily: _fill, fontPackage: _package),
  );

  static const calendarCheck = AppIconPair(
    thin: IconData(0xe712, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe712, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe712, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe712, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe712, fontFamily: _fill, fontPackage: _package),
  );

  static const calendarAdd = AppIconPair(
    thin: IconData(0xe714, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe714, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe714, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe714, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe714, fontFamily: _fill, fontPackage: _package),
  );

  static const alarm = AppIconPair(
    thin: IconData(0xe006, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe006, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe006, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe006, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe006, fontFamily: _fill, fontPackage: _package),
  );

  static const history = AppIconPair(
    thin: IconData(0xe1a0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1a0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1a0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1a0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1a0, fontFamily: _fill, fontPackage: _package),
  );

  static const repeat = AppIconPair(
    thin: IconData(0xe3f6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3f6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3f6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3f6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3f6, fontFamily: _fill, fontPackage: _package),
  );

  static const hourglass = AppIconPair(
    thin: IconData(0xe2b2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2b2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2b2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2b2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2b2, fontFamily: _fill, fontPackage: _package),
  );

  // --- Vehicle and fuel ---

  static const car = AppIconPair(
    thin: IconData(0xe112, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe112, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe112, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe112, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe112, fontFamily: _fill, fontPackage: _package),
  );

  static const carSide = AppIconPair(
    thin: IconData(0xe8cc, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe8cc, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe8cc, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe8cc, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe8cc, fontFamily: _fill, fontPackage: _package),
  );

  static const motorcycle = AppIconPair(
    thin: IconData(0xe80a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe80a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe80a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe80a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe80a, fontFamily: _fill, fontPackage: _package),
  );

  static const bicycle = AppIconPair(
    thin: IconData(0xe0d6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0d6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0d6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0d6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0d6, fontFamily: _fill, fontPackage: _package),
  );

  static const bus = AppIconPair(
    thin: IconData(0xe106, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe106, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe106, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe106, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe106, fontFamily: _fill, fontPackage: _package),
  );

  static const truck = AppIconPair(
    thin: IconData(0xe4b4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4b4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4b4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4b4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4b4, fontFamily: _fill, fontPackage: _package),
  );

  static const gasPump = AppIconPair(
    thin: IconData(0xe768, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe768, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe768, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe768, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe768, fontFamily: _fill, fontPackage: _package),
  );

  static const chargingStation = AppIconPair(
    thin: IconData(0xe8d0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe8d0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe8d0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe8d0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe8d0, fontFamily: _fill, fontPackage: _package),
  );

  static const gauge = AppIconPair(
    thin: IconData(0xe628, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe628, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe628, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe628, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe628, fontFamily: _fill, fontPackage: _package),
  );

  static const odometer = AppIconPair(
    thin: IconData(0xee74, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xee74, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xee74, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xee74, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xee74, fontFamily: _fill, fontPackage: _package),
  );

  static const wrench = AppIconPair(
    thin: IconData(0xe5d4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe5d4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe5d4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe5d4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe5d4, fontFamily: _fill, fontPackage: _package),
  );

  static const toolbox = AppIconPair(
    thin: IconData(0xeca0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeca0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeca0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeca0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeca0, fontFamily: _fill, fontPackage: _package),
  );

  static const engine = AppIconPair(
    thin: IconData(0xea80, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xea80, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xea80, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xea80, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xea80, fontFamily: _fill, fontPackage: _package),
  );

  static const tire = AppIconPair(
    thin: IconData(0xedd2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xedd2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xedd2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xedd2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xedd2, fontFamily: _fill, fontPackage: _package),
  );

  static const steeringWheel = AppIconPair(
    thin: IconData(0xe9ac, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe9ac, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe9ac, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe9ac, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe9ac, fontFamily: _fill, fontPackage: _package),
  );

  static const oil = AppIconPair(
    thin: IconData(0xe210, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe210, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe210, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe210, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe210, fontFamily: _fill, fontPackage: _package),
  );

  static const battery = AppIconPair(
    thin: IconData(0xe0c2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0c2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0c2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0c2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0c2, fontFamily: _fill, fontPackage: _package),
  );

  static const road = AppIconPair(
    thin: IconData(0xe838, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe838, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe838, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe838, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe838, fontFamily: _fill, fontPackage: _package),
  );

  static const route = AppIconPair(
    thin: IconData(0xe39c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe39c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe39c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe39c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe39c, fontFamily: _fill, fontPackage: _package),
  );

  static const navigation = AppIconPair(
    thin: IconData(0xeade, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeade, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeade, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeade, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeade, fontFamily: _fill, fontPackage: _package),
  );

  static const garage = AppIconPair(
    thin: IconData(0xecd6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xecd6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xecd6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xecd6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xecd6, fontFamily: _fill, fontPackage: _package),
  );

  static const trafficCone = AppIconPair(
    thin: IconData(0xe9a8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe9a8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe9a8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe9a8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe9a8, fontFamily: _fill, fontPackage: _package),
  );

  // --- Pets and shop ---

  static const dog = AppIconPair(
    thin: IconData(0xe74a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe74a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe74a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe74a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe74a, fontFamily: _fill, fontPackage: _package),
  );

  static const cat = AppIconPair(
    thin: IconData(0xe748, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe748, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe748, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe748, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe748, fontFamily: _fill, fontPackage: _package),
  );

  static const paw = AppIconPair(
    thin: IconData(0xe648, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe648, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe648, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe648, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe648, fontFamily: _fill, fontPackage: _package),
  );

  static const bath = AppIconPair(
    thin: IconData(0xe81e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe81e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe81e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe81e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe81e, fontFamily: _fill, fontPackage: _package),
  );

  static const shower = AppIconPair(
    thin: IconData(0xe776, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe776, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe776, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe776, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe776, fontFamily: _fill, fontPackage: _package),
  );

  static const grooming = AppIconPair(
    thin: IconData(0xeae0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeae0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeae0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeae0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeae0, fontFamily: _fill, fontPackage: _package),
  );

  static const bone = AppIconPair(
    thin: IconData(0xe7f2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe7f2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe7f2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe7f2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe7f2, fontFamily: _fill, fontPackage: _package),
  );

  static const food = AppIconPair(
    thin: IconData(0xeaa4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeaa4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeaa4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeaa4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeaa4, fontFamily: _fill, fontPackage: _package),
  );

  static const restaurant = AppIconPair(
    thin: IconData(0xe262, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe262, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe262, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe262, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe262, fontFamily: _fill, fontPackage: _package),
  );

  static const vaccine = AppIconPair(
    thin: IconData(0xe968, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe968, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe968, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe968, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe968, fontFamily: _fill, fontPackage: _package),
  );

  static const medicine = AppIconPair(
    thin: IconData(0xe700, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe700, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe700, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe700, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe700, fontFamily: _fill, fontPackage: _package),
  );

  static const firstAid = AppIconPair(
    thin: IconData(0xe570, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe570, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe570, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe570, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe570, fontFamily: _fill, fontPackage: _package),
  );

  static const vet = AppIconPair(
    thin: IconData(0xe7ea, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe7ea, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe7ea, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe7ea, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe7ea, fontFamily: _fill, fontPackage: _package),
  );

  static const sprayBottle = AppIconPair(
    thin: IconData(0xe7e4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe7e4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe7e4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe7e4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe7e4, fontFamily: _fill, fontPackage: _package),
  );

  static const cleaning = AppIconPair(
    thin: IconData(0xec54, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xec54, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xec54, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xec54, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xec54, fontFamily: _fill, fontPackage: _package),
  );

  static const scale = AppIconPair(
    thin: IconData(0xe750, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe750, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe750, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe750, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe750, fontFamily: _fill, fontPackage: _package),
  );

  static const shoppingBag = AppIconPair(
    thin: IconData(0xe416, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe416, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe416, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe416, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe416, fontFamily: _fill, fontPackage: _package),
  );

  static const handbag = AppIconPair(
    thin: IconData(0xe29c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe29c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe29c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe29c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe29c, fontFamily: _fill, fontPackage: _package),
  );

  static const cart = AppIconPair(
    thin: IconData(0xe41e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe41e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe41e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe41e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe41e, fontFamily: _fill, fontPackage: _package),
  );

  static const basket = AppIconPair(
    thin: IconData(0xe964, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe964, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe964, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe964, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe964, fontFamily: _fill, fontPackage: _package),
  );

  static const store = AppIconPair(
    thin: IconData(0xe470, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe470, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe470, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe470, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe470, fontFamily: _fill, fontPackage: _package),
  );

  static const tag = AppIconPair(
    thin: IconData(0xe478, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe478, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe478, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe478, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe478, fontFamily: _fill, fontPackage: _package),
  );

  static const package = AppIconPair(
    thin: IconData(0xe390, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe390, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe390, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe390, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe390, fontFamily: _fill, fontPackage: _package),
  );

  // --- People and account ---

  static const user = AppIconPair(
    thin: IconData(0xe4c2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4c2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4c2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4c2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4c2, fontFamily: _fill, fontPackage: _package),
  );

  static const userCircle = AppIconPair(
    thin: IconData(0xe4c4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4c4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4c4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4c4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4c4, fontFamily: _fill, fontPackage: _package),
  );

  static const users = AppIconPair(
    thin: IconData(0xe4d6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4d6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4d6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4d6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4d6, fontFamily: _fill, fontPackage: _package),
  );

  static const group = AppIconPair(
    thin: IconData(0xe68e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe68e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe68e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe68e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe68e, fontFamily: _fill, fontPackage: _package),
  );

  static const userAdd = AppIconPair(
    thin: IconData(0xe4d0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4d0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4d0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4d0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4d0, fontFamily: _fill, fontPackage: _package),
  );

  static const userRemove = AppIconPair(
    thin: IconData(0xe4ce, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4ce, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4ce, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4ce, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4ce, fontFamily: _fill, fontPackage: _package),
  );

  static const userCheck = AppIconPair(
    thin: IconData(0xeafa, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeafa, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeafa, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeafa, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeafa, fontFamily: _fill, fontPackage: _package),
  );

  static const userSettings = AppIconPair(
    thin: IconData(0xe4cc, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4cc, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4cc, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4cc, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4cc, fontFamily: _fill, fontPackage: _package),
  );

  static const idCard = AppIconPair(
    thin: IconData(0xe2c8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2c8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2c8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2c8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2c8, fontFamily: _fill, fontPackage: _package),
  );

  static const crown = AppIconPair(
    thin: IconData(0xe614, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe614, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe614, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe614, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe614, fontFamily: _fill, fontPackage: _package),
  );

  static const points = AppIconPair(
    thin: IconData(0xe60e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe60e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe60e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe60e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe60e, fontFamily: _fill, fontPackage: _package),
  );

  static const trophy = AppIconPair(
    thin: IconData(0xe67e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe67e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe67e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe67e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe67e, fontFamily: _fill, fontPackage: _package),
  );

  static const medal = AppIconPair(
    thin: IconData(0xe320, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe320, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe320, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe320, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe320, fontFamily: _fill, fontPackage: _package),
  );

  static const medalMilitary = AppIconPair(
    thin: IconData(0xecfc, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xecfc, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xecfc, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xecfc, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xecfc, fontFamily: _fill, fontPackage: _package),
  );

  static const ranking = AppIconPair(
    thin: IconData(0xed62, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xed62, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xed62, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xed62, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xed62, fontFamily: _fill, fontPackage: _package),
  );

  static const star = AppIconPair(
    thin: IconData(0xe46a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe46a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe46a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe46a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe46a, fontFamily: _fill, fontPackage: _package),
  );

  static const heart = AppIconPair(
    thin: IconData(0xe2a8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2a8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2a8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2a8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2a8, fontFamily: _fill, fontPackage: _package),
  );

  static const gift = AppIconPair(
    thin: IconData(0xe276, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe276, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe276, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe276, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe276, fontFamily: _fill, fontPackage: _package),
  );

  static const handshake = AppIconPair(
    thin: IconData(0xe582, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe582, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe582, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe582, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe582, fontFamily: _fill, fontPackage: _package),
  );

  static const thumbsUp = AppIconPair(
    thin: IconData(0xe48e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe48e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe48e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe48e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe48e, fontFamily: _fill, fontPackage: _package),
  );

  static const smiley = AppIconPair(
    thin: IconData(0xe436, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe436, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe436, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe436, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe436, fontFamily: _fill, fontPackage: _package),
  );

  static const baby = AppIconPair(
    thin: IconData(0xe774, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe774, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe774, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe774, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe774, fontFamily: _fill, fontPackage: _package),
  );

  static const cake = AppIconPair(
    thin: IconData(0xe780, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe780, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe780, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe780, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe780, fontFamily: _fill, fontPackage: _package),
  );

  static const flag = AppIconPair(
    thin: IconData(0xe244, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe244, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe244, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe244, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe244, fontFamily: _fill, fontPackage: _package),
  );

  // --- Communication ---

  static const chat = AppIconPair(
    thin: IconData(0xe168, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe168, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe168, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe168, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe168, fontFamily: _fill, fontPackage: _package),
  );

  static const chats = AppIconPair(
    thin: IconData(0xe17e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe17e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe17e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe17e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe17e, fontFamily: _fill, fontPackage: _package),
  );

  static const chatText = AppIconPair(
    thin: IconData(0xe16e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe16e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe16e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe16e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe16e, fontFamily: _fill, fontPackage: _package),
  );

  static const chatDots = AppIconPair(
    thin: IconData(0xe16c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe16c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe16c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe16c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe16c, fontFamily: _fill, fontPackage: _package),
  );

  static const bell = AppIconPair(
    thin: IconData(0xe0ce, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0ce, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0ce, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0ce, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0ce, fontFamily: _fill, fontPackage: _package),
  );

  static const bellRinging = AppIconPair(
    thin: IconData(0xe5e8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe5e8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe5e8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe5e8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe5e8, fontFamily: _fill, fontPackage: _package),
  );

  static const bellOff = AppIconPair(
    thin: IconData(0xe0d4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0d4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0d4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0d4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0d4, fontFamily: _fill, fontPackage: _package),
  );

  static const mail = AppIconPair(
    thin: IconData(0xe214, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe214, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe214, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe214, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe214, fontFamily: _fill, fontPackage: _package),
  );

  static const mailOpen = AppIconPair(
    thin: IconData(0xe216, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe216, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe216, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe216, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe216, fontFamily: _fill, fontPackage: _package),
  );

  static const phone = AppIconPair(
    thin: IconData(0xe3b8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3b8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3b8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3b8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3b8, fontFamily: _fill, fontPackage: _package),
  );

  static const phoneCall = AppIconPair(
    thin: IconData(0xe3ba, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3ba, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3ba, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3ba, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3ba, fontFamily: _fill, fontPackage: _package),
  );

  static const megaphone = AppIconPair(
    thin: IconData(0xe324, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe324, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe324, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe324, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe324, fontFamily: _fill, fontPackage: _package),
  );

  static const at = AppIconPair(
    thin: IconData(0xe0ac, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0ac, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0ac, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0ac, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0ac, fontFamily: _fill, fontPackage: _package),
  );

  static const video = AppIconPair(
    thin: IconData(0xe4da, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4da, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4da, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4da, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4da, fontFamily: _fill, fontPackage: _package),
  );

  static const inbox = AppIconPair(
    thin: IconData(0xe4aa, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4aa, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4aa, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4aa, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4aa, fontFamily: _fill, fontPackage: _package),
  );

  // --- Content ---

  static const image = AppIconPair(
    thin: IconData(0xe2ca, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2ca, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2ca, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2ca, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2ca, fontFamily: _fill, fontPackage: _package),
  );

  static const images = AppIconPair(
    thin: IconData(0xe836, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe836, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe836, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe836, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe836, fontFamily: _fill, fontPackage: _package),
  );

  static const camera = AppIconPair(
    thin: IconData(0xe10e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe10e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe10e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe10e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe10e, fontFamily: _fill, fontPackage: _package),
  );

  static const file = AppIconPair(
    thin: IconData(0xe230, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe230, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe230, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe230, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe230, fontFamily: _fill, fontPackage: _package),
  );

  static const fileText = AppIconPair(
    thin: IconData(0xe23a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe23a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe23a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe23a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe23a, fontFamily: _fill, fontPackage: _package),
  );

  static const filePdf = AppIconPair(
    thin: IconData(0xe702, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe702, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe702, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe702, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe702, fontFamily: _fill, fontPackage: _package),
  );

  static const folder = AppIconPair(
    thin: IconData(0xe24a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe24a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe24a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe24a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe24a, fontFamily: _fill, fontPackage: _package),
  );

  static const folderOpen = AppIconPair(
    thin: IconData(0xe256, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe256, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe256, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe256, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe256, fontFamily: _fill, fontPackage: _package),
  );

  static const note = AppIconPair(
    thin: IconData(0xe348, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe348, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe348, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe348, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe348, fontFamily: _fill, fontPackage: _package),
  );

  static const notePencil = AppIconPair(
    thin: IconData(0xe34c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe34c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe34c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe34c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe34c, fontFamily: _fill, fontPackage: _package),
  );

  static const list = AppIconPair(
    thin: IconData(0xe2f2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2f2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2f2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2f2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2f2, fontFamily: _fill, fontPackage: _package),
  );

  static const checklist = AppIconPair(
    thin: IconData(0xeadc, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeadc, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeadc, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeadc, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeadc, fontFamily: _fill, fontPackage: _package),
  );

  static const numberedList = AppIconPair(
    thin: IconData(0xe2f6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2f6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2f6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2f6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2f6, fontFamily: _fill, fontPackage: _package),
  );

  static const clipboard = AppIconPair(
    thin: IconData(0xe198, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe198, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe198, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe198, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe198, fontFamily: _fill, fontPackage: _package),
  );

  static const book = AppIconPair(
    thin: IconData(0xe0e2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0e2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0e2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0e2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0e2, fontFamily: _fill, fontPackage: _package),
  );

  static const bookOpen = AppIconPair(
    thin: IconData(0xe0e6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0e6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0e6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0e6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0e6, fontFamily: _fill, fontPackage: _package),
  );

  static const bookmark = AppIconPair(
    thin: IconData(0xe0ea, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0ea, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0ea, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0ea, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0ea, fontFamily: _fill, fontPackage: _package),
  );

  static const article = AppIconPair(
    thin: IconData(0xe0a8, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe0a8, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe0a8, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe0a8, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe0a8, fontFamily: _fill, fontPackage: _package),
  );

  static const table = AppIconPair(
    thin: IconData(0xe476, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe476, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe476, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe476, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe476, fontFamily: _fill, fontPackage: _package),
  );

  // --- Settings and security ---

  static const settings = AppIconPair(
    thin: IconData(0xe270, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe270, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe270, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe270, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe270, fontFamily: _fill, fontPackage: _package),
  );

  static const sliders = AppIconPair(
    thin: IconData(0xe434, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe434, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe434, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe434, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe434, fontFamily: _fill, fontPackage: _package),
  );

  static const lock = AppIconPair(
    thin: IconData(0xe2fa, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2fa, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2fa, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2fa, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2fa, fontFamily: _fill, fontPackage: _package),
  );

  static const lockOpen = AppIconPair(
    thin: IconData(0xe306, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe306, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe306, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe306, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe306, fontFamily: _fill, fontPackage: _package),
  );

  static const lockKey = AppIconPair(
    thin: IconData(0xe2fe, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2fe, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2fe, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2fe, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2fe, fontFamily: _fill, fontPackage: _package),
  );

  static const key = AppIconPair(
    thin: IconData(0xe2d6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2d6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2d6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2d6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2d6, fontFamily: _fill, fontPackage: _package),
  );

  static const password = AppIconPair(
    thin: IconData(0xe752, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe752, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe752, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe752, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe752, fontFamily: _fill, fontPackage: _package),
  );

  static const eye = AppIconPair(
    thin: IconData(0xe220, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe220, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe220, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe220, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe220, fontFamily: _fill, fontPackage: _package),
  );

  static const eyeOff = AppIconPair(
    thin: IconData(0xe224, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe224, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe224, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe224, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe224, fontFamily: _fill, fontPackage: _package),
  );

  static const shield = AppIconPair(
    thin: IconData(0xe40a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe40a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe40a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe40a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe40a, fontFamily: _fill, fontPackage: _package),
  );

  static const shieldCheck = AppIconPair(
    thin: IconData(0xe40c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe40c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe40c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe40c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe40c, fontFamily: _fill, fontPackage: _package),
  );

  static const fingerprint = AppIconPair(
    thin: IconData(0xe23e, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe23e, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe23e, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe23e, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe23e, fontFamily: _fill, fontPackage: _package),
  );

  static const logout = AppIconPair(
    thin: IconData(0xe42a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe42a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe42a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe42a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe42a, fontFamily: _fill, fontPackage: _package),
  );

  static const themeLight = AppIconPair(
    thin: IconData(0xe472, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe472, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe472, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe472, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe472, fontFamily: _fill, fontPackage: _package),
  );

  static const themeDark = AppIconPair(
    thin: IconData(0xe330, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe330, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe330, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe330, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe330, fontFamily: _fill, fontPackage: _package),
  );

  static const themeAuto = AppIconPair(
    thin: IconData(0xe18c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe18c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe18c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe18c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe18c, fontFamily: _fill, fontPackage: _package),
  );

  static const language = AppIconPair(
    thin: IconData(0xe4a2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4a2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4a2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4a2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4a2, fontFamily: _fill, fontPackage: _package),
  );

  static const textSize = AppIconPair(
    thin: IconData(0xe6ee, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe6ee, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe6ee, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe6ee, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe6ee, fontFamily: _fill, fontPackage: _package),
  );

  static const bug = AppIconPair(
    thin: IconData(0xe5f4, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe5f4, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe5f4, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe5f4, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe5f4, fontFamily: _fill, fontPackage: _package),
  );

  static const power = AppIconPair(
    thin: IconData(0xe3da, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3da, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3da, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3da, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3da, fontFamily: _fill, fontPackage: _package),
  );

  static const phoneDevice = AppIconPair(
    thin: IconData(0xe1e0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1e0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1e0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1e0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1e0, fontFamily: _fill, fontPackage: _package),
  );

  static const desktop = AppIconPair(
    thin: IconData(0xe560, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe560, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe560, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe560, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe560, fontFamily: _fill, fontPackage: _package),
  );

  // --- Data ---

  static const chartBar = AppIconPair(
    thin: IconData(0xe150, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe150, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe150, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe150, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe150, fontFamily: _fill, fontPackage: _package),
  );

  static const chartLine = AppIconPair(
    thin: IconData(0xe154, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe154, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe154, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe154, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe154, fontFamily: _fill, fontPackage: _package),
  );

  static const chartPie = AppIconPair(
    thin: IconData(0xe158, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe158, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe158, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe158, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe158, fontFamily: _fill, fontPackage: _package),
  );

  static const chartDonut = AppIconPair(
    thin: IconData(0xeaa6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xeaa6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xeaa6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xeaa6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xeaa6, fontFamily: _fill, fontPackage: _package),
  );

  static const trendUp = AppIconPair(
    thin: IconData(0xe4ae, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4ae, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4ae, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4ae, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4ae, fontFamily: _fill, fontPackage: _package),
  );

  static const trendDown = AppIconPair(
    thin: IconData(0xe4ac, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe4ac, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe4ac, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe4ac, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe4ac, fontFamily: _fill, fontPackage: _package),
  );

  static const percent = AppIconPair(
    thin: IconData(0xe3b6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe3b6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe3b6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe3b6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe3b6, fontFamily: _fill, fontPackage: _package),
  );

  static const hash = AppIconPair(
    thin: IconData(0xe2a2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2a2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2a2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2a2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2a2, fontFamily: _fill, fontPackage: _package),
  );

  static const database = AppIconPair(
    thin: IconData(0xe1de, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1de, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1de, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1de, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1de, fontFamily: _fill, fontPackage: _package),
  );

  static const activity = AppIconPair(
    thin: IconData(0xe000, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe000, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe000, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe000, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe000, fontFamily: _fill, fontPackage: _package),
  );

  static const heartbeat = AppIconPair(
    thin: IconData(0xe2ac, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2ac, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2ac, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2ac, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2ac, fontFamily: _fill, fontPackage: _package),
  );

  static const presentation = AppIconPair(
    thin: IconData(0xe656, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe656, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe656, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe656, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe656, fontFamily: _fill, fontPackage: _package),
  );

  // --- Places ---

  static const mapPin = AppIconPair(
    thin: IconData(0xe316, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe316, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe316, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe316, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe316, fontFamily: _fill, fontPackage: _package),
  );

  static const map = AppIconPair(
    thin: IconData(0xe31a, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe31a, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe31a, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe31a, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe31a, fontFamily: _fill, fontPackage: _package),
  );

  static const globe = AppIconPair(
    thin: IconData(0xe288, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe288, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe288, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe288, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe288, fontFamily: _fill, fontPackage: _package),
  );

  static const building = AppIconPair(
    thin: IconData(0xe102, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe102, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe102, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe102, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe102, fontFamily: _fill, fontPackage: _package),
  );

  static const myLocation = AppIconPair(
    thin: IconData(0xe1d6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1d6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1d6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1d6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1d6, fontFamily: _fill, fontPackage: _package),
  );

  static const airplane = AppIconPair(
    thin: IconData(0xe002, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe002, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe002, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe002, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe002, fontFamily: _fill, fontPackage: _package),
  );

  static const signpost = AppIconPair(
    thin: IconData(0xe89c, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe89c, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe89c, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe89c, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe89c, fontFamily: _fill, fontPackage: _package),
  );

  // --- Misc ---

  static const lightbulb = AppIconPair(
    thin: IconData(0xe2dc, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2dc, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2dc, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2dc, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2dc, fontFamily: _fill, fontPackage: _package),
  );

  static const fire = AppIconPair(
    thin: IconData(0xe242, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe242, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe242, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe242, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe242, fontFamily: _fill, fontPackage: _package),
  );

  static const leaf = AppIconPair(
    thin: IconData(0xe2da, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2da, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2da, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2da, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2da, fontFamily: _fill, fontPackage: _package),
  );

  static const thermometer = AppIconPair(
    thin: IconData(0xe5c6, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe5c6, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe5c6, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe5c6, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe5c6, fontFamily: _fill, fontPackage: _package),
  );

  static const lightning = AppIconPair(
    thin: IconData(0xe2de, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2de, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2de, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2de, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2de, fontFamily: _fill, fontPackage: _package),
  );

  static const cloud = AppIconPair(
    thin: IconData(0xe1aa, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe1aa, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe1aa, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe1aa, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe1aa, fontFamily: _fill, fontPackage: _package),
  );

  static const seal = AppIconPair(
    thin: IconData(0xe604, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe604, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe604, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe604, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe604, fontFamily: _fill, fontPackage: _package),
  );

  // --- Brands ---

  static const apple = AppIconPair(
    thin: IconData(0xe516, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe516, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe516, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe516, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe516, fontFamily: _fill, fontPackage: _package),
  );

  static const google = AppIconPair(
    thin: IconData(0xe292, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe292, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe292, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe292, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe292, fontFamily: _fill, fontPackage: _package),
  );

  static const whatsapp = AppIconPair(
    thin: IconData(0xe5d0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe5d0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe5d0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe5d0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe5d0, fontFamily: _fill, fontPackage: _package),
  );

  static const pix = AppIconPair(
    thin: IconData(0xecc2, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xecc2, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xecc2, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xecc2, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xecc2, fontFamily: _fill, fontPackage: _package),
  );

  static const instagram = AppIconPair(
    thin: IconData(0xe2d0, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe2d0, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe2d0, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe2d0, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe2d0, fontFamily: _fill, fontPackage: _package),
  );

  static const facebook = AppIconPair(
    thin: IconData(0xe226, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe226, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe226, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe226, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe226, fontFamily: _fill, fontPackage: _package),
  );

  static const android = AppIconPair(
    thin: IconData(0xe008, fontFamily: _thin, fontPackage: _package),
    light: IconData(0xe008, fontFamily: _light, fontPackage: _package),
    regular: IconData(0xe008, fontFamily: _regular, fontPackage: _package),
    bold: IconData(0xe008, fontFamily: _bold, fontPackage: _package),
    fill: IconData(0xe008, fontFamily: _fill, fontPackage: _package),
  );
}
