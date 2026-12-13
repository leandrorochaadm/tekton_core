import 'package:flutter/material.dart';

import '../motion/celebrate_pop.dart';
import '../motion/value_switcher.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'icons.dart';
import 'tone.dart';

/// A status pill: tinted background, an icon (or a status dot) and a short label ("Pago", "Ao vivo").
///
/// Colors come from [tone] ([AppToneColors.container] behind, [AppToneColors.onContainer] for text and
/// icon). Without [icon] it shows an [AppStatusDot], pulsing when [live]. When [tone] or [label] changes
/// the new pill slides in ([ValueSwitcher]) and pops ([CelebratePop]) with no vibration: the change
/// usually comes from the server, not from a tap. The first build never pops. Under reduce motion the
/// new pill shows at once. Not tappable. Screen readers read [label] as one node.
class AppStatusPill extends StatelessWidget {
  const AppStatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.live = false,
  });

  final String label;
  final AppTone tone;

  /// Leading icon; null shows an [AppStatusDot] in the tone instead.
  final IconData? icon;

  /// Makes the status dot pulse (only when there is no [icon]).
  final bool live;

  @override
  Widget build(BuildContext context) {
    final colors = context.tone(tone);
    final style = context.text.labelLarge?.copyWith(color: colors.onContainer);
    final icon = this.icon;
    final Widget leading = icon == null
        ? AppStatusDot(tone: tone, live: live)
        : Icon(
            icon,
            // The icon follows the label size, scaled with the text so it keeps up at large text.
            size: MediaQuery.textScalerOf(context)
                .scale(style?.fontSize ?? AppSizes.iconSmall),
            color: colors.onContainer,
          );
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.container,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leading,
            const SizedBox(width: AppSpacing.s4),
            Flexible(child: Text(label, style: style)),
          ],
        ),
      ),
    );
    final value = (tone, label);
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: CelebratePop(
          trigger: value,
          haptic: null,
          child: ValueSwitcher(valueKey: value, child: pill),
        ),
      ),
    );
  }
}
