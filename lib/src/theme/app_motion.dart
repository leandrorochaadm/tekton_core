import 'package:flutter/material.dart';

/// Motion tokens: a few durations, a few curves and two springs for the whole app.
///
/// Rules the tokens encode:
/// - maximum effects: everything that can animate does (press, value change, success, error, every
///   section entering, loading), as long as it stays fluid and never holds the tap;
/// - strong ease-out for things that enter, exits faster and softer than enters;
/// - press feedback scales down a little and springs back with a small overshoot ([pressRelease]);
/// - nothing scales from 0;
/// - the only exception: every animation drops to zero under "reduce motion" (see `context.duration`).
@immutable
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({
    this.press = const Duration(milliseconds: 120),
    this.fast = const Duration(milliseconds: 150),
    this.exit = const Duration(milliseconds: 150),
    this.medium = const Duration(milliseconds: 250),
    this.slow = const Duration(milliseconds: 400),
    this.celebration = const Duration(seconds: 3),
    this.ambient = const Duration(milliseconds: 2400),
    this.ambientCycles = 3,
    this.staggerInterval = const Duration(milliseconds: 40),
    this.staggerLimit = 8,
    this.enter = emphasizedCurve,
    this.standard = Curves.fastOutSlowIn,
    this.emphasized = emphasizedCurve,
    this.move = moveCurve,
    this.sheet = sheetCurve,
    this.exitCurve = Curves.easeOut,
    this.swap = swapCurve,
    this.pressScale = 0.96,
    this.pressRelease = Curves.easeOutBack,
    this.springSnappy = snappySpring,
    this.springGentle = gentleSpring,
  }) : assert(ambientCycles >= 1);

  /// Strong ease-out: starts fast (instant response) and lands softly.
  static const Curve emphasizedCurve = Cubic(0.23, 1, 0.32, 1);

  /// Ease-in-out for things that move from one place to another on screen.
  static const Curve moveCurve = Cubic(0.77, 0, 0.175, 1);

  /// iOS-like sheet curve: quick start, long soft landing, no overshoot.
  static const Curve sheetCurve = Cubic(0.32, 0.72, 0, 1);

  /// Quick, flat ease-out for content swaps (icons, labels, values).
  static const Curve swapCurve = Cubic(0.2, 0, 0, 1);

  /// Critically damped (damping = 2 * sqrt(mass * stiffness)): reaches the target fast, no bounce.
  static const SpringDescription snappySpring =
      SpringDescription(mass: 1, stiffness: 400, damping: 40);

  /// Critically damped and slower, for larger surfaces (drag release, sheets).
  static const SpringDescription gentleSpring =
      SpringDescription(mass: 1, stiffness: 196, damping: 28);

  /// Press feedback (scale down on pointer down): must feel instant, so it is the shortest.
  final Duration press;

  /// Small feedback: color, opacity, icon swaps.
  final Duration fast;

  /// Exits: shorter than enters because the user's focus is already moving on.
  final Duration exit;

  /// Default for things that enter or change size.
  final Duration medium;

  /// Sheets, modals and the one hero entrance of a screen (the only cases over 300 ms).
  final Duration slow;

  /// Total duration of one celebration (confetti), played in several bursts.
  final Duration celebration;

  /// Duration of one cycle of ambient motion (breathing, floating).
  final Duration ambient;

  /// How many [ambient] cycles play before the motion stops at rest (never an endless loop:
  /// `pumpAndSettle` ends and the battery is spared).
  final int ambientCycles;

  /// Delay between items of a staggered list entrance.
  final Duration staggerInterval;

  /// Only the first visible items of a list get the staggered entrance.
  final int staggerLimit;

  /// Curve for things that enter. Defaults to the strong ease-out of [emphasized].
  final Curve enter;

  /// Material's standard curve, kept for built-in style transitions.
  final Curve standard;

  /// Strong ease-out `Cubic(0.23, 1, 0.32, 1)`: responsive start, soft landing.
  final Curve emphasized;

  /// Ease-in-out `Cubic(0.77, 0, 0.175, 1)` for on-screen movement between two positions.
  final Curve move;

  /// `Cubic(0.32, 0.72, 0, 1)` for bottom sheets and drawers.
  final Curve sheet;

  /// Soft ease-out for exits: nothing accelerates at the end, nothing grabs attention.
  final Curve exitCurve;

  /// `Cubic(0.2, 0, 0, 1)` for swapping content in place.
  final Curve swap;

  /// Scale applied while a pressable is held down. Subtle on purpose: 0.96, never below 0.9.
  final double pressScale;

  /// Curve for the way back after a press: a small overshoot past 1.0, so the tap feels springy.
  final Curve pressRelease;

  /// Spring with no bounce for small, fast interactions (toggles, drag snap-back).
  final SpringDescription springSnappy;

  /// Spring with no bounce for big surfaces (sheets, cards released after a drag).
  final SpringDescription springGentle;

  @override
  AppMotion copyWith({
    Duration? press,
    Duration? fast,
    Duration? exit,
    Duration? medium,
    Duration? slow,
    Duration? celebration,
    Duration? ambient,
    int? ambientCycles,
    Duration? staggerInterval,
    int? staggerLimit,
    Curve? enter,
    Curve? standard,
    Curve? emphasized,
    Curve? move,
    Curve? sheet,
    Curve? exitCurve,
    Curve? swap,
    double? pressScale,
    Curve? pressRelease,
    SpringDescription? springSnappy,
    SpringDescription? springGentle,
  }) =>
      AppMotion(
        press: press ?? this.press,
        fast: fast ?? this.fast,
        exit: exit ?? this.exit,
        medium: medium ?? this.medium,
        slow: slow ?? this.slow,
        celebration: celebration ?? this.celebration,
        ambient: ambient ?? this.ambient,
        ambientCycles: ambientCycles ?? this.ambientCycles,
        staggerInterval: staggerInterval ?? this.staggerInterval,
        staggerLimit: staggerLimit ?? this.staggerLimit,
        enter: enter ?? this.enter,
        standard: standard ?? this.standard,
        emphasized: emphasized ?? this.emphasized,
        move: move ?? this.move,
        sheet: sheet ?? this.sheet,
        exitCurve: exitCurve ?? this.exitCurve,
        swap: swap ?? this.swap,
        pressScale: pressScale ?? this.pressScale,
        pressRelease: pressRelease ?? this.pressRelease,
        springSnappy: springSnappy ?? this.springSnappy,
        springGentle: springGentle ?? this.springGentle,
      );

  // Durations and curves don't interpolate: switch to the other theme halfway through.
  @override
  AppMotion lerp(ThemeExtension<AppMotion>? other, double t) =>
      other is AppMotion && t >= 0.5 ? other : this;
}

/// Honors the system "reduce motion" setting (built-in widgets and the animations package).
Duration motionDuration(BuildContext context, Duration d) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
