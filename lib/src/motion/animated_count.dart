import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// A number that tweens from its previous value to the new one when [value] changes.
///
/// The first build shows the value as is (nothing changed yet), unless [from] is given: then it
/// counts from [from] up (or down) to [value]. Digits use tabular figures so the text does not
/// wobble while counting. Screen readers only get the final value. Under reduce motion the final
/// value appears at once.
///
/// [onDone] runs once per count, in the frame the shown number reaches [value] (the moment for
/// the app to vibrate and celebrate). Under reduce motion it runs right after the frame that
/// shows the final value. When nothing counts (no [from], or [from] equal to [value]) it does
/// not run.
///
/// Integer values stay integers while counting; [format] receives a `double` otherwise.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    super.key,
    required this.value,
    required this.format,
    this.from,
    this.onDone,
    this.style,
    this.duration,
    this.textScaler,
  });

  final num value;

  /// Turns the (tweening) number into display text, e.g. a pt-BR currency formatter.
  final String Function(num) format;

  /// Read only on the first build: the count starts here and runs to [value]. `null` shows
  /// [value] at once.
  final num? from;

  /// Called once each time a count ends on [value].
  final VoidCallback? onDone;
  final TextStyle? style;

  /// Defaults to [AppMotion.slow]: a counter needs a little time to be read as "changing".
  final Duration? duration;

  /// Scale of the digits. When `null`, the text follows the system font scale (the [Text]
  /// default). Pass a clamped scaler for a hero number (`MediaQuery.textScalerOf(context)
  /// .clamp(maxScaleFactor: AppSizes.displayMaxTextScale)`), so it grows with the user's font
  /// without breaking the layout.
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final effective = (style ?? const TextStyle()).copyWith(
      fontFeatures: [
        ...?style?.fontFeatures,
        const FontFeature.tabularFigures(),
      ],
    );
    final isInt = value is int;
    return Semantics(
      label: format(value),
      liveRegion: true,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: from?.toDouble(), end: value.toDouble()),
          duration: motionDuration(context, duration ?? motion.slow),
          curve: motion.emphasized,
          onEnd: onDone == null ? null : () => _done(context),
          builder: (context, current, _) => Text(
            format(isInt ? current.round() : current),
            style: effective,
            textScaler: textScaler,
          ),
        ),
      ),
    );
  }

  void _done(BuildContext context) {
    final done = onDone!;
    if (!context.reduceMotion) {
      done();
      return;
    }
    // With no animation the count "ends" while building: report it after that frame instead.
    WidgetsBinding.instance.addPostFrameCallback((_) => done());
  }
}
