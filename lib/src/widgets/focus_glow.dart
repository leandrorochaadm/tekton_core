import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// Soft glow in the primary color that fades in around a text field while it has the focus.
///
/// Skipped while [enabled] is false (an error shows, or the field is disabled). With "reduce
/// motion" on, the glow appears at once.
class FocusGlow extends StatelessWidget {
  const FocusGlow({
    super.key,
    required this.focusNode,
    required this.child,
    this.enabled = true,
  });

  final FocusNode focusNode;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primary;
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) {
        final glowing = enabled && focusNode.hasFocus;
        return AnimatedContainer(
          duration: context.duration((m) => m.fast),
          curve: context.motion.standard,
          decoration: BoxDecoration(
            borderRadius: AppRadius.all,
            boxShadow: [
              BoxShadow(
                color: glowing ? color.withValues(alpha: AppOpacity.focusGlow) : color.withValues(alpha: 0),
                blurRadius: AppSizes.focusGlowBlur,
                spreadRadius: AppSizes.focusGlowSpread,
              ),
            ],
          ),
          child: child,
        );
      },
      child: child,
    );
  }
}
