import 'package:flutter/material.dart';

/// Motion tokens: a few durations, a few curves and three springs for the whole app.
///
/// Two personalities, pick one per app and keep it:
/// - `AppMotion()` (default) is playful and bouncy, like Duolingo: a deeper press, a springy way back with a
///   clear overshoot and a pop on wins;
/// - `AppMotion.calm()` is smooth and fluid, like Headspace: a subtle press and a short, small overshoot.
///
/// Rules the tokens encode:
/// - maximum effects: everything that can animate does (press, value change, success, error, every
///   section entering, loading), as long as it stays fluid and never holds the tap;
/// - strong ease-out for things that enter, exits faster and softer than enters;
/// - press feedback springs back with a small overshoot ([pressRelease]): buttons squash ([buttonPress],
///   wider and shorter, then a little stretch on the way back), cards and rows scale down evenly;
/// - nothing scales from 0;
/// - the only exception: every animation drops to zero under "reduce motion" (see `context.duration`).
/// How a pressable reacts to the finger.
enum PressStyle {
  /// Scales down evenly to [AppMotion.pressScale]: cards, rows and tiles.
  shrink,

  /// Flattens to [AppMotion.pressSquashWidth] x [AppMotion.pressSquashHeight] and stretches a little on the
  /// way back (the overshoot of [AppMotion.pressRelease]), like jelly: buttons.
  squash,
}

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
    this.pressBack = const Duration(milliseconds: 300),
    this.pop = const Duration(milliseconds: 600),
    this.hold = const Duration(milliseconds: 1600),
    this.pressScale = 0.92,
    this.pressSquashWidth = 1.06,
    this.pressSquashHeight = 0.88,
    this.buttonPress = PressStyle.squash,
    this.pressRelease = playfulReleaseCurve,
    this.springSnappy = snappySpring,
    this.springGentle = gentleSpring,
    this.springBouncy = bouncySpring,
  }) : assert(ambientCycles >= 1);

  /// Smooth and fluid personality: subtle press, short way back with a small overshoot.
  const AppMotion.calm()
      : this(
          pressBack: const Duration(milliseconds: 150),
          pressScale: 0.96,
          pressSquashWidth: 1.02,
          pressSquashHeight: 0.96,
          pressRelease: Curves.easeOutBack,
        );

  /// Ease-out that overshoots well past the end and settles: the springy way back of a playful press.
  static const Curve playfulReleaseCurve = Cubic(0.34, 1.8, 0.64, 1);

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

  /// Underdamped (damping ratio ~0.43): overshoots and wobbles before resting. For playful moments only
  /// (a card dropped in place, a badge landing), never for sheets or anything the user reads while it moves.
  static const SpringDescription bouncySpring =
      SpringDescription(mass: 1, stiffness: 300, damping: 15);

  /// Press feedback (scale down on pointer down): must feel instant, so it is the shortest.
  final Duration press;

  /// Small feedback: color, opacity, icon swaps.
  final Duration fast;

  /// The way back after a press: longer than [press], so the overshoot of [pressRelease] reads as a spring.
  final Duration pressBack;

  /// One pop of an element that celebrates (squash, jump, wiggle and settle).
  final Duration pop;

  /// How long a hold-to-confirm takes to fill: long enough to be deliberate, short enough not to tire.
  final Duration hold;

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

  /// Scale applied while a pressable is held down: 0.92 when playful, 0.96 when calm, never below 0.9.
  final double pressScale;

  /// Width of a squashed button while held, as a share of its own: 1.06 when playful, 1.02 when calm.
  final double pressSquashWidth;

  /// Height of a squashed button while held: 0.88 when playful, 0.96 when calm, never below 0.85.
  final double pressSquashHeight;

  /// How every kit button reacts to the press ([PressStyle.squash] by default); a button's own `press`
  /// overrides it.
  final PressStyle buttonPress;

  /// Curve for the way back after a press: an overshoot past 1.0, so the tap feels springy.
  final Curve pressRelease;

  /// Spring with no bounce for small, fast interactions (toggles, drag snap-back).
  final SpringDescription springSnappy;

  /// Spring with no bounce for big surfaces (sheets, cards released after a drag).
  final SpringDescription springGentle;

  /// Spring that bounces, for playful moments (see [bouncySpring]).
  final SpringDescription springBouncy;

  @override
  AppMotion copyWith({
    Duration? press,
    Duration? fast,
    Duration? pressBack,
    Duration? pop,
    Duration? hold,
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
    double? pressSquashWidth,
    double? pressSquashHeight,
    PressStyle? buttonPress,
    Curve? pressRelease,
    SpringDescription? springSnappy,
    SpringDescription? springGentle,
    SpringDescription? springBouncy,
  }) =>
      AppMotion(
        press: press ?? this.press,
        fast: fast ?? this.fast,
        pressBack: pressBack ?? this.pressBack,
        pop: pop ?? this.pop,
        hold: hold ?? this.hold,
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
        pressSquashWidth: pressSquashWidth ?? this.pressSquashWidth,
        pressSquashHeight: pressSquashHeight ?? this.pressSquashHeight,
        buttonPress: buttonPress ?? this.buttonPress,
        pressRelease: pressRelease ?? this.pressRelease,
        springSnappy: springSnappy ?? this.springSnappy,
        springGentle: springGentle ?? this.springGentle,
        springBouncy: springBouncy ?? this.springBouncy,
      );

  // Durations and curves don't interpolate: switch to the other theme halfway through.
  @override
  AppMotion lerp(ThemeExtension<AppMotion>? other, double t) =>
      other is AppMotion && t >= 0.5 ? other : this;
}

/// Honors the system "reduce motion" setting (built-in widgets and the animations package).
Duration motionDuration(BuildContext context, Duration d) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
