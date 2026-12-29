import 'package:flutter/material.dart';

import '../icons/app_icon_view.dart';
import '../icons/app_icons.dart';
import '../screens/auth/app_password_rule.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// Live list of password requirements: each line turns green, with a filled check, as soon as the
/// typed [password] meets it.
///
/// Color and icon changes are animated; with reduce motion on they switch at once. Each line is read
/// by screen readers as "label, [metLabel]" or "label, [unmetLabel]".
class AppPasswordChecklist extends StatelessWidget {
  const AppPasswordChecklist({
    super.key,
    required this.password,
    required this.rules,
    this.metLabel = 'atendido',
    this.unmetLabel = 'não atendido',
  });

  /// The password as typed, without trimming.
  final String password;

  /// In the order shown.
  final List<AppPasswordRule> rules;
  final String metLabel;
  final String unmetLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, rule) in rules.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s4),
          _AppPasswordChecklistRow(
            label: rule.label,
            met: rule.isMet(password),
            metLabel: metLabel,
            unmetLabel: unmetLabel,
          ),
        ],
      ],
    );
  }
}

class _AppPasswordChecklistRow extends StatelessWidget {
  const _AppPasswordChecklistRow({
    required this.label,
    required this.met,
    required this.metLabel,
    required this.unmetLabel,
  });

  final String label;
  final bool met;
  final String metLabel;
  final String unmetLabel;

  @override
  Widget build(BuildContext context) {
    final color = met ? context.status.success : context.colors.onSurfaceVariant;
    final style = (context.text.bodyMedium ?? const TextStyle()).copyWith(color: color);

    return Semantics(
      label: '$label, ${met ? metLabel : unmetLabel}',
      child: ExcludeSemantics(
        child: Row(
          children: [
            AppIconView(AppIcons.check, active: met, size: AppSizes.iconMedium, color: color),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: AnimatedDefaultTextStyle(
                style: style,
                duration: context.duration((m) => m.fast),
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
