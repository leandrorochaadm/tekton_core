import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../components/buttons.dart';
import '../../components/feedback_type.dart';
import '../../components/icons.dart';
import '../../icons/app_icons.dart';
import '../../motion/reveal.dart';
import '../../motion/success_check.dart';
import '../../theme/theme_context.dart';
import '../../theme/tokens.dart';

/// Full screen telling how an action ended: success, error, warning or information.
///
/// Shows the icon of [type] (or the app's [illustration]), the [title], an optional [message] and
/// [details] (a receipt), and at the bottom the main action, an optional secondary one and an
/// optional close button. The app decides where each action leads. When the content does not fit,
/// the screen scrolls.
///
/// On success the check is drawn and the phone gives one light vibration, when the screen opens.
/// Errors and warnings are announced by screen readers.
class AppResultScreen extends StatefulWidget {
  const AppResultScreen({
    super.key,
    required this.type,
    required this.title,
    this.message,
    this.illustration,
    this.details,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.onClose,
    this.closeTooltip = 'Fechar',
  });

  final AppFeedbackType type;
  final String title;
  final String? message;

  /// Replaces the icon of [type] (an image, an SVG). The package ships no default.
  final Widget? illustration;

  /// Extra content of the app, below the message.
  final Widget? details;
  final String primaryLabel;

  /// The button shows a spinner and ignores taps while the future runs.
  final AppAsyncCallback onPrimary;

  /// The secondary action shows only when both this and [onSecondary] are given.
  final String? secondaryLabel;
  final AppAsyncCallback? onSecondary;

  /// Shows a close button at the top when given.
  final VoidCallback? onClose;
  final String closeTooltip;

  @override
  State<AppResultScreen> createState() => _AppResultScreenState();
}

class _AppResultScreenState extends State<AppResultScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.type == AppFeedbackType.success) HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final onClose = widget.onClose;
    final details = widget.details;
    final secondaryLabel = widget.secondaryLabel;
    final onSecondary = widget.onSecondary;
    final minHeightPadding = 2 * AppSpacing.s24;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      math.max(0, constraints.maxHeight - minHeightPadding),
                  maxWidth: AppSizes.formMaxWidth,
                ),
                // The minimum height pushes the actions to the bottom; taller content just scrolls.
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (onClose != null)
                      Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: AppIconButton(
                          icon: AppIcons.close.regular,
                          tooltip: widget.closeTooltip,
                          onPressed: onClose,
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _icon(),
                        const SizedBox(height: AppSpacing.s24),
                        Reveal(child: _texts(context)),
                        if (details != null) ...[
                          const SizedBox(height: AppSpacing.s24),
                          details,
                        ],
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.s24),
                        AppButton(
                          label: widget.primaryLabel,
                          onPressed: widget.onPrimary,
                          expand: true,
                        ),
                        if (secondaryLabel != null && onSecondary != null) ...[
                          const SizedBox(height: AppSpacing.s12),
                          Center(
                            child: AppButton(
                              label: secondaryLabel,
                              onPressed: onSecondary,
                              variant: AppButtonVariant.text,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _icon() {
    final illustration = widget.illustration;
    if (illustration != null) return illustration;
    return switch (widget.type) {
      AppFeedbackType.success => const SuccessCheck(size: AppSizes.logoLarge),
      AppFeedbackType.error ||
      AppFeedbackType.warning ||
      AppFeedbackType.info =>
        AppIconTile(
          icon: feedbackIconOf(widget.type),
          tone: feedbackToneOf(widget.type),
          size: AppIconSize.xlarge,
        ),
    };
  }

  Widget _texts(BuildContext context) {
    final message = widget.message;
    Widget title = Text(
      widget.title,
      style:
          context.text.headlineSmall?.copyWith(color: context.colors.onSurface),
      textAlign: TextAlign.center,
    );
    final announced = switch (widget.type) {
      AppFeedbackType.error || AppFeedbackType.warning => true,
      AppFeedbackType.success || AppFeedbackType.info => false,
    };
    if (announced) title = Semantics(liveRegion: true, child: title);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        if (message != null) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            message,
            style: context.text.bodyLarge
                ?.copyWith(color: context.colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
