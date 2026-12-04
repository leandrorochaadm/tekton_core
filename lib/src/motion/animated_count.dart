import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// A number that tweens from its previous value to the new one when [value] changes.
///
/// The first build shows the value as is (nothing changed yet). Digits use tabular figures so the
/// text does not wobble while counting. Screen readers only get the final value. Under reduce
/// motion the final value appears at once.
///
/// Integer values stay integers while counting; [format] receives a `double` otherwise.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration,
    this.textScaler,
  });

  final num value;

  /// Turns the (tweening) number into display text, e.g. a pt-BR currency formatter.
  final String Function(num) format;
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
          tween: Tween<double>(end: value.toDouble()),
          duration: motionDuration(context, duration ?? motion.slow),
          curve: motion.emphasized,
          builder: (context, current, _) => Text(
            format(isInt ? current.round() : current),
            style: effective,
            textScaler: textScaler,
          ),
        ),
      ),
    );
  }
}
