import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../components/buttons.dart';
import '../../icons/app_icons.dart';
import '../../widgets/staggered_entrance.dart';
import '../../theme/theme_context.dart';
import '../../theme/tokens.dart';

/// Shared frame of the authentication screens, public so the app can build its own screen with the
/// same look (a verification code, a "complete your profile" step).
///
/// The content is centered vertically, capped at [AppSizes.formMaxWidth], and scrolls when it does
/// not fit. Order: [header], [logo], [title], [subtitle], [body], [footer]; a null item leaves no gap.
/// The [logo] shrinks while the keyboard is open. With a [background], the content sits on a surface
/// above a veiled image. Logo, title, subtitle, form and footer enter in cascade
/// ([StaggeredEntrance]), once per visit.
class AppAuthScaffold extends StatelessWidget {
  const AppAuthScaffold({
    super.key,
    this.logo,
    this.background,
    this.header,
    this.title,
    this.subtitle,
    required this.body,
    this.footer,
    this.showBack = false,
    this.onBack,
    this.backTooltip = 'Voltar',
  });

  /// Brand mark, scaled to fit the logo height. The package ships no default.
  final Widget? logo;

  /// Full-screen image behind the form.
  final Widget? background;
  final Widget? header;
  final String? title;
  final String? subtitle;

  /// The form.
  final Widget body;
  final Widget? footer;
  final bool showBack;

  /// Defaults to [Navigator.maybePop].
  final VoidCallback? onBack;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    final background = this.background;
    // Read above the Scaffold: its body gets the bottom inset removed.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final content = Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(
                  0,
                  constraints.maxHeight - 2 * AppSpacing.s24,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.formMaxWidth,
                  ),
                  child: background == null
                      ? _column(context, keyboardOpen)
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: AppRadius.all,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.s24),
                            child: _column(context, keyboardOpen),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        if (showBack)
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s8),
              child: AppIconButton(
                icon: AppIcons.back.regular,
                tooltip: backTooltip,
                onPressed: onBack ?? () => Navigator.maybePop(context),
              ),
            ),
          ),
      ],
    );
    final safeContent = SafeArea(child: content);
    return Scaffold(
      body: background == null
          ? safeContent
          : Stack(
              children: [
                Positioned.fill(child: background),
                Positioned.fill(
                  child: ColoredBox(
                    color: context.colors.scrim.withValues(
                      alpha: AppOpacity.veil,
                    ),
                  ),
                ),
                Positioned.fill(child: safeContent),
              ],
            ),
    );
  }

  Widget _column(BuildContext context, bool keyboardOpen) {
    final header = this.header;
    final logo = this.logo;
    final title = this.title;
    final subtitle = this.subtitle;
    final footer = this.footer;
    final hasTitles = title != null || subtitle != null;

    Widget? titleText;
    if (title != null) {
      titleText = Semantics(
        header: true,
        child: Text(
          title,
          style: context.text.headlineSmall,
          textAlign: TextAlign.center,
        ),
      );
    }

    // Every part enters in cascade (logo, title, subtitle, form, footer), once per visit.
    var order = 0;
    Widget enter(Widget child) =>
        StaggeredEntrance(index: order++, child: child);

    return StaggerScope(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null) ...[
            enter(header),
            const SizedBox(height: AppSpacing.s16),
          ],
          if (logo != null) ...[
            enter(
              AnimatedContainer(
                height: keyboardOpen ? AppSizes.logoSmall : AppSizes.logoLarge,
                duration: context.duration((m) => m.medium),
                curve: context.motion.enter,
                alignment: Alignment.center,
                child: FittedBox(fit: BoxFit.contain, child: logo),
              ),
            ),
            if (hasTitles) const SizedBox(height: AppSpacing.s24),
          ],
          if (titleText != null) enter(titleText),
          if (title != null && subtitle != null)
            const SizedBox(height: AppSpacing.s8),
          if (subtitle != null)
            enter(
              Text(
                subtitle,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          if (logo != null || hasTitles) const SizedBox(height: AppSpacing.s24),
          enter(body),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.s16),
            enter(footer),
          ],
        ],
      ),
    );
  }
}
