import 'package:flutter/material.dart';

@immutable
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({
    this.fast = const Duration(milliseconds: 150),
    this.medium = const Duration(milliseconds: 250),
    this.slow = const Duration(milliseconds: 400),
    this.staggerInterval = const Duration(milliseconds: 40),
    this.staggerLimit = 8,
    this.enter = Curves.easeOutCubic,
    this.standard = Curves.fastOutSlowIn,
  });

  final Duration fast, medium, slow, staggerInterval;

  /// Only the first visible items of a list get the staggered entrance.
  final int staggerLimit;
  final Curve enter, standard;

  @override
  AppMotion copyWith({
    Duration? fast,
    Duration? medium,
    Duration? slow,
    Duration? staggerInterval,
    int? staggerLimit,
    Curve? enter,
    Curve? standard,
  }) =>
      AppMotion(
        fast: fast ?? this.fast,
        medium: medium ?? this.medium,
        slow: slow ?? this.slow,
        staggerInterval: staggerInterval ?? this.staggerInterval,
        staggerLimit: staggerLimit ?? this.staggerLimit,
        enter: enter ?? this.enter,
        standard: standard ?? this.standard,
      );

  // Durations and curves don't interpolate: switch to the other theme halfway through.
  @override
  AppMotion lerp(ThemeExtension<AppMotion>? other, double t) =>
      other is AppMotion && t >= 0.5 ? other : this;
}

/// Honors the system "reduce motion" setting (built-in widgets and the animations package).
Duration motionDuration(BuildContext context, Duration d) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
