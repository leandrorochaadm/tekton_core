import '../icons/app_icons.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../craft/app_shadows.dart';
import '../motion/expand_reveal.dart';
import '../motion/icon_swap.dart';
import '../motion/press_scale.dart';
import '../motion/reveal.dart';
import '../motion/skeleton.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'buttons.dart';
import 'feedback_type.dart';
import 'icons.dart';
import 'tone.dart';

export 'feedback_type.dart' show AppFeedbackType;

/// What a screen shows when there is nothing yet: an icon (or [illustration]), a title that says
/// what is missing, an optional [message] and the one action that fixes it.
///
/// Rises in once when it first appears ([Reveal]); under reduce motion it is shown at once.
///
/// Centered in the space it gets. When that space is short (large font, landscape, keyboard
/// open) it scrolls instead of overflowing, so it can go straight into a screen body.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.illustration,
    this.tone = AppTone.neutral,
    this.actionLabel,
    this.onAction,
  });

  /// Short and specific ("Nenhuma despesa em outubro").
  final String title;
  final String? message;

  /// Defaults to [AppIcons.inbox].
  final IconData? icon;

  /// Replaces the icon tile (an image, an SVG).
  final Widget? illustration;
  final AppTone tone;
  final String? actionLabel;
  final AppAsyncCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final colors = context.colors;
    final content = Reveal(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            illustration ??
                AppIconTile(
                  icon: icon ?? AppIcons.inbox.regular,
                  tone: tone,
                  size: AppIconSize.xlarge,
                ),
            const SizedBox(height: AppSpacing.s16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(color: colors.onSurface),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.s24),
              AppButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Inside a parent that already scrolls (unbounded) there is nothing to fill.
        if (!constraints.hasBoundedHeight || !constraints.hasBoundedWidth) {
          return content;
        }
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
              minWidth: constraints.maxWidth,
            ),
            child: Center(child: content),
          ),
        );
      },
    );
  }
}

/// What a screen shows when loading failed: a plain message and a retry button.
///
/// [onRetry] may return a Future: the button locks and shows a spinner while it runs.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.onRetry,
    this.title = 'Não foi possível carregar',
    this.message = 'Confira a sua internet e tente de novo.',
    this.retryLabel = 'Tentar de novo',
    this.illustration,
  });

  final AppAsyncCallback? onRetry;
  final String title;
  final String? message;
  final String retryLabel;

  /// Replaces the error icon (for example an `AppLivingIllustration`).
  final Widget? illustration;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: AppEmptyState(
          title: title,
          message: message,
          icon: illustration == null ? AppIcons.cloudOff.regular : null,
          illustration: illustration,
          tone: AppTone.danger,
          actionLabel: retryLabel,
          onAction: onRetry,
        ),
      );
}

/// A message that stays on the screen until dealt with (offline, plan ending, sync error).
///
/// Grows in and out with [ExpandReveal] when [visible] changes or the user closes it. With
/// [onDismiss] it has a close button. Screen readers announce it when it appears, unless
/// [announce] is false.
///
/// [tone] and [icon] override the ones that come from [type] (for example a neutral notice, which
/// [AppFeedbackType] has no value for). A new [icon] cross-fades in with [IconSwap], and an action
/// that arrives after the first build grows in with [ExpandReveal]. Under reduce motion both
/// changes show at once.
class AppBanner extends StatefulWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.type = AppFeedbackType.info,
    this.tone,
    this.icon,
    this.title,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.onDismiss,
    this.visible = true,
    this.announce = true,
  });

  final String message;
  final AppFeedbackType type;

  /// Wins over the tone of [type] (e.g. [AppTone.neutral]).
  final AppTone? tone;

  /// Wins over the icon of [type].
  final IconData? icon;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Goes on the action button, so tests and apps can find it.
  final Key? actionKey;

  /// Shows the close button; called when the user closes the banner.
  final VoidCallback? onDismiss;
  final bool visible;

  /// When false the banner is not a live region: a fixed notice of the screen, or one repeated in
  /// a list, is not read aloud when it appears.
  final bool announce;

  @override
  State<AppBanner> createState() => _AppBannerState();
}

class _AppBannerState extends State<AppBanner> {
  bool _dismissed = false;

  /// The last action label shown, kept so the button can collapse after the label goes away.
  String? _shownActionLabel;

  bool get _hasAction => widget.actionLabel != null && widget.onAction != null;

  @override
  void didUpdateWidget(AppBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) _dismissed = false;
  }

  void _dismiss() {
    setState(() => _dismissed = true);
    widget.onDismiss?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tone = context.tone(widget.tone ?? feedbackToneOf(widget.type));
    final icon = widget.icon ?? feedbackIconOf(widget.type);
    final text = context.text;
    final title = widget.title;
    if (_hasAction) _shownActionLabel = widget.actionLabel;
    final actionLabel = _shownActionLabel;
    final body = Semantics(
      liveRegion: widget.announce,
      container: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          AppSpacing.s12,
          AppSpacing.s4,
          AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: tone.container,
          borderRadius: AppRadius.all,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s4),
              child: IconSwap(
                child: Icon(
                  icon,
                  key: ValueKey(icon),
                  color: tone.accent,
                  size: AppSizes.iconMedium,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null) ...[
                      Text(
                        title,
                        style: text.titleSmall?.copyWith(
                          color: tone.onContainer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                    ],
                    Text(
                      widget.message,
                      style: text.bodyMedium?.copyWith(
                        color: tone.onContainer,
                      ),
                    ),
                    // Always in the tree, so an action that arrives later grows in.
                    ExpandReveal(
                      expanded: _hasAction,
                      child: actionLabel == null
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.s4,
                              ),
                              child: AppButton(
                                key: widget.actionKey,
                                label: actionLabel,
                                onPressed: widget.onAction,
                                variant: AppButtonVariant.text,
                                size: AppButtonSize.small,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.onDismiss != null)
              PressScale(
                child: IconButton(
                  tooltip: 'Fechar aviso',
                  icon: Icon(AppIcons.close.regular, color: tone.onContainer),
                  onPressed: _dismiss,
                ),
              ),
          ],
        ),
      ),
    );
    return ExpandReveal(
      expanded: widget.visible && !_dismissed,
      child: body,
    );
  }
}

/// How long a toast stays: enough to read one sentence; longer when it offers an action.
///
/// Reading time, so it comes from [AppMotion.hold] and does not drop to zero under reduce motion.
Duration _toastDuration(BuildContext context) => context.motion.hold * 2.5;
Duration _toastWithActionDuration(BuildContext context) => context.motion.hold * 3.75;

/// The toast on screen, if any: only one at a time.
_ToastHandle? _activeToast;

class _ToastHandle {
  _ToastHandle();

  final GlobalKey<_ToastViewState> key = GlobalKey<_ToastViewState>();
  OverlayEntry? entry;
  bool _removed = false;

  void remove() {
    if (_removed) return;
    _removed = true;
    entry?.remove();
    if (identical(_activeToast, this)) _activeToast = null;
  }

  void dismiss() {
    final state = key.currentState;
    if (state == null) {
      remove();
    } else {
      state.dismiss();
    }
  }
}

/// Shows a short message at the bottom of the screen, above the keyboard and system bars.
///
/// It slides up and fades in, leaves faster, closes by itself after a few seconds (longer with an
/// [actionLabel]) and can be swiped down. Only one toast shows at a time: a new one replaces the
/// current one at once. Screen readers announce it. For "Desfazer" after a delete, pass the
/// label and [onAction]. Under reduce motion it appears and leaves at once.
void showAppToast(
  BuildContext context,
  String message, {
  AppFeedbackType type = AppFeedbackType.info,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  _activeToast?.remove();
  final handle = _ToastHandle();
  handle.entry = OverlayEntry(
    builder: (context) => _ToastView(
      key: handle.key,
      message: message,
      type: type,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration ?? (actionLabel == null ? _toastDuration(context) : _toastWithActionDuration(context)),
      onRemoved: handle.remove,
    ),
  );
  _activeToast = handle;
  overlay.insert(handle.entry!);
}

/// Closes the current toast, if any, with its exit animation.
void hideAppToast() => _activeToast?.dismiss();

class _ToastView extends StatefulWidget {
  const _ToastView({
    super.key,
    required this.message,
    required this.type,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.onRemoved,
  });

  final String message;
  final AppFeedbackType type;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final VoidCallback onRemoved;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with SingleTickerProviderStateMixin {
  /// How far below its place the toast starts, as a fraction of its height.
  static const double _slideFrom = 0.5;

  late final AnimationController _controller = AnimationController(
    vsync: this,
  );
  CurvedAnimation? _curve;
  Timer? _timer;
  bool _leaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    _controller
      ..duration = context.duration((m) => m.medium)
      ..reverseDuration = context.duration((m) => m.exit);
    if (_curve == null) {
      _curve = CurvedAnimation(
        parent: _controller,
        curve: motion.enter,
        reverseCurve: motion.exitCurve,
      );
      _controller.forward();
      _timer = Timer(widget.duration, dismiss);
    }
  }

  void dismiss() {
    if (_leaving) return;
    _leaving = true;
    _timer?.cancel();
    _controller.reverse().whenCompleteOrCancel(widget.onRemoved);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _curve?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final curve = _curve!;
    final actionLabel = widget.actionLabel;
    final onAction = widget.onAction;
    final toast = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.inverseSurface,
        borderRadius: AppRadius.all,
        boxShadow: AppShadows.raised(Theme.of(context).colorScheme),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          AppSpacing.s4,
          AppSpacing.s8,
          AppSpacing.s4,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.touchTarget,
          ),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              Icon(
                feedbackIconOf(widget.type),
                color: colors.onInverseSurface,
                size: AppSizes.iconMedium,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  child: Text(
                    widget.message,
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.onInverseSurface,
                    ),
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null)
                PressScale(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: colors.inversePrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                      ),
                    ),
                    onPressed: () {
                      onAction();
                      dismiss();
                    },
                    child: Text(actionLabel),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Positioned(
      left: 0,
      right: 0,
      bottom: MediaQuery.viewInsetsOf(context).bottom,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.toastMaxWidth),
              child: FadeTransition(
                opacity: curve,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, _slideFrom),
                    end: Offset.zero,
                  ).animate(curve),
                  child: Dismissible(
                    key: const ValueKey('app-toast'),
                    direction: DismissDirection.down,
                    onDismissed: (_) {
                      _timer?.cancel();
                      widget.onRemoved();
                    },
                    child: Semantics(
                      liveRegion: true,
                      container: true,
                      child: Material(
                        type: MaterialType.transparency,
                        child: toast,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Placeholder rows with the same geometry as [AppListTile] (padding, leading size, line
/// heights), shimmering while a list loads. Swap it for the real list with a `StateSwitcher`.
class AppLoadingList extends StatelessWidget {
  const AppLoadingList({
    super.key,
    this.itemCount = 5,
    this.showLeading = true,
    this.showSubtitle = true,
  });

  final int itemCount;
  final bool showLeading;
  final bool showSubtitle;

  /// Title widths cycle through these, so the rows do not look stamped.
  static const List<double> _titleWidths = [0.6, 0.45, 0.7, 0.5];

  /// Height of a title and subtitle placeholder: close to one line of body text.
  static const double _titleHeight = 14;
  static const double _subtitleHeight = 12;

  @override
  Widget build(BuildContext context) {
    final leadingRadius = BorderRadius.circular(
      AppRadius.nested(AppRadius.standard, AppSpacing.s4),
    );
    return Skeleton(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < itemCount; i++)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.listTile),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s12,
                ),
                child: Row(
                  spacing: AppSpacing.s16,
                  children: [
                    if (showLeading)
                      SkeletonBox(
                        width: AppSizes.listTileLeading,
                        height: AppSizes.listTileLeading,
                        radius: leadingRadius,
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppSpacing.s8,
                        children: [
                          FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: _titleWidths[i % _titleWidths.length],
                            child: const SkeletonBox(height: _titleHeight),
                          ),
                          if (showSubtitle)
                            const FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: 0.35,
                              child: SkeletonBox(height: _subtitleHeight),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
