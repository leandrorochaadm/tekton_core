import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// How much wider than a dot the current step is.
const double _activeWidthFactor = 3;

/// Dots for the steps of an onboarding or a form: the current one stretches into a pill and slides along.
///
/// The change takes [AppMotion.medium] with [AppMotion.move]; done steps keep the brand color. The screen
/// reader reads "Passo X de Y". Under reduce motion the dots change at once.
class AppStepIndicator extends StatelessWidget {
  const AppStepIndicator({
    super.key,
    required this.count,
    required this.current,
  }) : assert(count > 0);

  final int count;

  /// Zero-based index of the current step.
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = context.duration((m) => m.medium);
    final curve = context.motion.move;
    const dot = AppSizes.badgeDot;
    return Semantics(
      label: 'Passo ${current + 1} de $count',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                child: AnimatedContainer(
                  duration: duration,
                  curve: curve,
                  width: i == current ? dot * _activeWidthFactor : dot,
                  height: dot,
                  decoration: BoxDecoration(
                    color:
                        i <= current ? colors.primary : colors.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
