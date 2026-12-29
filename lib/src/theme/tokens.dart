import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// 4 pt spacing scale. Widgets never use loose numbers for padding or gaps.
abstract final class AppSpacing {
  static const s4 = 4.0, s8 = 8.0, s12 = 12.0, s16 = 16.0, s24 = 24.0, s32 = 32.0, s48 = 48.0;
}

/// The single radius chosen in the visual direction, plus the pill shape for chips.
abstract final class AppRadius {
  static const standard = 12.0;

  /// Small pieces inside a surface: skeleton lines, tags.
  static const small = 8.0;
  static const pill = 999.0;
  static const all = BorderRadius.all(Radius.circular(standard));

  /// Smallest inner radius [nested] returns: below this a corner reads as a mistake, not a curve.
  static const nestedMin = 4.0;

  /// Concentric radius rule: the inner radius of a surface placed [padding] inside an [outer] one.
  ///
  /// `inner = outer - padding`, floored at [nestedMin]. Same radius on both layers makes the
  /// gap look thicker at the corners. Past 24 of padding the two layers read as separate
  /// surfaces: pick each radius on its own instead.
  static double nested(double outer, double padding) => math.max(outer - padding, nestedMin);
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

  /// Widest the app gets on a wide screen (desktop browser): a large phone / small tablet column.
  static const appMaxWidth = 480.0;

  /// Soft shadow of the app column on a wide screen (see AppWidthFrame).
  static const frameShadowAlpha = 0.33;
  static const frameShadowBlur = 40.0;
  static const frameShadowSpread = -4.0;

  /// Illustration for empty and error states.
  static const illustration = 112.0;
  static const borderThin = 1.0;
  static const borderFocus = 2.0;

  /// Glow around a focused text field.
  static const focusGlowBlur = 12.0;
  static const focusGlowSpread = 1.0;

  /// Inner outline drawn over images so their edge holds on any background (see ImageOutline).
  static const imageOutline = 1.0;

  /// Display titles stop growing past this system font scale (they are already large): no word breaks at 200%.
  static const displayMaxTextScale = 1.5;

  /// From this system font scale on, side-by-side content stacks and segmented controls become chips.
  static const largeTextScale = 1.5;

  /// Icon sizes: 16 beside small text, 20 beside body text, 24 alone (Material default), 32 for
  /// empty states and tiles that lead a section. One size per surface keeps the stroke weight even.
  static const iconSmall = 16.0;
  static const iconMedium = 20.0;
  static const iconLarge = 24.0;
  static const iconXLarge = 32.0;

  /// Button heights. Small is 40 to sit in dense rows; its tap target is still padded to
  /// [touchTarget]. Large is the one main action at the bottom of a screen.
  static const buttonSmall = 40.0;
  static const buttonMedium = 48.0;
  static const buttonLarge = 56.0;

  /// List rows: one line of text sits in 56, a dense row in 48 (never below [touchTarget]).
  static const listTile = 56.0;
  static const listTileDense = 48.0;

  /// Leading slot of a list row (avatar, icon tile), so titles line up in one column.
  static const listTileLeading = 40.0;

  /// Count badge: smallest pill that still fits one digit at the label-small size.
  static const badge = 16.0;

  /// Badge digits stop growing past this font scale (the navigation bar caps its labels the same
  /// way): a badge that grows with the text ends up covering the icon it counts for.
  static const badgeMaxTextScale = 1.3;

  /// Dot of a badge with no number (something new, nothing to count).
  static const badgeDot = 8.0;

  /// Status dot beside a label: large enough to read the color, small enough not to compete.
  static const statusDot = 8.0;

  /// Floating action button: the Material default, kept here so the extended FAB collapses to it.
  static const fab = 56.0;

  /// Toasts stop growing past this width on tablets and desktop: a sentence should not span a screen.
  static const toastMaxWidth = 560.0;

  /// Forms (login, sign-up, a single-column editor) stop growing past this width: short lines read faster.
  static const formMaxWidth = 440.0;

  /// Brand logo above a form with room to spare (keyboard closed).
  static const logoLarge = 96.0;

  /// Brand logo when space is short (keyboard open), so the form stays above the fold.
  static const logoSmall = 48.0;

  /// Profile photo at the top of a profile or detail screen (list rows use [listTileLeading]).
  static const avatarLarge = 80.0;

  /// Default height of a bar or line chart on a phone: the main chart of a dashboard (200–280).
  static const chartHeight = 240.0;

  /// Widest a chart bar gets: wider bars read as blocks, not as values.
  static const chartBarMaxWidth = 24.0;

  /// Rounded corner at the data end of a bar (the base stays square).
  static const chartBarRadius = 4.0;

  /// Stroke of a line chart.
  static const chartStroke = 2.0;

  /// Diameter of the marker on the highlighted point of a line chart.
  static const chartPoint = 10.0;

  /// Least room between two grid lines (the axis picks round steps that keep at least this much).
  static const chartTickSpacing = 40.0;

  /// Diameter of a donut chart.
  static const chartDonut = 200.0;

  /// Height of the thin bar under each row of a ranking.
  static const chartRankingBar = 6.0;
}

/// Aspect ratios (width / height) for images, so every photo slot keeps the same shape.
abstract final class AppAspectRatio {
  /// Classic camera photo: product, pet, place.
  static const photo = 4 / 3;

  /// Wide banner or cover at the top of a detail screen.
  static const wide = 16 / 9;

  /// Avatar, thumbnail, grid tile.
  static const square = 1.0;
}

/// Fixed opacities shared by the widgets.
abstract final class AppOpacity {
  /// `scrim` veil over a background image: keeps the form readable over any photo.
  static const veil = 0.55;

  /// Glow around a focused text field.
  static const focusGlow = 0.22;

  /// Chart items that are not highlighted while another one is.
  static const chartMuted = 0.45;

  /// Top of the soft fill under a line chart (it fades to transparent at the base).
  static const chartArea = 0.24;
}
