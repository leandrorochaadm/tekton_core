import 'dart:async';

import '../icons/app_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../motion/app_haptic.dart';
import '../motion/hold_to_confirm.dart';
import '../motion/reveal.dart';
import '../motion/shake_on_error.dart';
import '../motion/success_check.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'buttons.dart';
import 'tone.dart';

/// Opens a modal bottom sheet with a drag handle, the iOS-like sheet curve on enter and a
/// shorter, softer exit.
///
/// The content sits inside the safe area and the sheet can grow to fit it ([isScrollControlled]).
/// On iOS the Material sheet is kept (it already drags to dismiss like an iOS sheet); pair it
/// with [AppSheetHeader], which switches to the iOS text close button there. Under reduce motion
/// the sheet appears and leaves at once.
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool isDismissible = true,
}) {
  final motion = context.motion;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.standard),
      ),
    ),
    sheetAnimationStyle: AnimationStyle(
      duration: context.duration((m) => m.slow),
      reverseDuration: context.duration((m) => m.medium),
      curve: motion.sheet,
      reverseCurve: motion.exitCurve,
    ),
    builder: (context) => SafeArea(top: false, child: builder(context)),
  );
}

/// Title row of a sheet: title, optional subtitle and a close control.
///
/// The close control is an icon button on Android and the text button "Fechar" on iOS, where
/// sheets close with words, not icons.
class AppSheetHeader extends StatelessWidget {
  const AppSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showClose = true,
    this.onClose,
  });

  final String title;
  final String? subtitle;
  final bool showClose;

  /// Defaults to closing the sheet (`Navigator.maybePop`).
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final colors = context.colors;
    final close = onClose ?? () => Navigator.maybePop(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s24,
        0,
        AppSpacing.s8,
        AppSpacing.s8,
      ),
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: text.titleLarge?.copyWith(color: colors.onSurface),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (showClose)
            context.isCupertino
                ? CupertinoButton(
                    onPressed: close,
                    minimumSize: const Size.square(AppSizes.touchTarget),
                    child: const Text('Fechar'),
                  )
                : IconButton(
                    tooltip: 'Fechar',
                    icon: Icon(AppIcons.close.regular),
                    onPressed: close,
                  ),
        ],
      ),
    );
  }
}

/// Asks the user to confirm an action and returns true when confirmed.
///
/// [confirmLabel] is the verb of the action ("Apagar"), never "OK" or "Sim"; [doneLabel] is the
/// same verb done ("Apagado"), shown with a check before the dialog closes. With [onConfirm]
/// the dialog stays open while it runs (the confirm button shows a spinner and locks, cancel is
/// disabled); if it throws, [errorMessage] shows inside the dialog and the user can try again.
/// [destructive] paints the action in the error color. On iOS it is the iOS alert (no check).
///
/// With [holdLabel] ("Segure para apagar"), for actions that cannot be undone, the confirm button
/// becomes a [HoldToConfirm]: it confirms only when held until it fills, then follows the same path as
/// a tap (spinner, error inside the dialog, [doneLabel]). The screen shows only [holdLabel]; a screen
/// reader reads [confirmLabel] and confirms with a double tap. If [onConfirm] fails after a hold, the
/// dialog content shakes and vibrates with [AppHaptic.error]. On iOS the hold button sits in the alert
/// content, under the message, and the alert keeps only the cancel action.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String? holdLabel,
  String? message,
  String cancelLabel = 'Cancelar',
  String? doneLabel,
  bool destructive = false,
  AppAsyncCallback? onConfirm,
  String errorMessage = 'Não foi possível concluir. Tente de novo.',
}) async {
  Widget dialog(BuildContext _) => _ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        holdLabel: holdLabel,
        cancelLabel: cancelLabel,
        doneLabel: doneLabel,
        destructive: destructive,
        onConfirm: onConfirm,
        errorMessage: errorMessage,
      );
  final bool? result;
  if (context.isCupertino) {
    result = await showCupertinoDialog<bool>(context: context, builder: dialog);
  } else {
    result = await showDialog<bool>(
      context: context,
      builder: dialog,
      animationStyle: AnimationStyle(
        duration: context.duration((m) => m.medium),
        reverseDuration: context.duration((m) => m.exit),
      ),
    );
  }
  return result ?? false;
}

class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.holdLabel,
    required this.cancelLabel,
    required this.doneLabel,
    required this.destructive,
    required this.onConfirm,
    required this.errorMessage,
  });

  final String title;
  final String? message;
  final String confirmLabel;
  final String? holdLabel;
  final String cancelLabel;
  final String? doneLabel;
  final bool destructive;
  final AppAsyncCallback? onConfirm;
  final String errorMessage;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

/// How long the done verb stays after a hold succeeds, matching the success moment of [AppButton].
/// Reading time, not motion: it does not shrink under reduce motion.
const Duration _doneHold =
    Duration(milliseconds: 1200); // ui-lint: ignore UI002 reading time

/// The hold action states swap in growing from this scale, never from nothing.
const double _swapScaleBegin = 0.95;

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _busy = false;
  String? _error;

  /// The hold path succeeded and shows the done verb until the dialog closes.
  bool _done = false;
  Timer? _doneTimer;

  /// Failed confirms where the confirm control has no shake of its own (the iOS action, the hold
  /// button): each one shakes the content.
  int _contentFailures = 0;

  @override
  void dispose() {
    _doneTimer?.cancel();
    super.dispose();
  }

  void _close(bool confirmed) {
    if (mounted) Navigator.of(context).pop(confirmed);
  }

  /// Runs [onConfirm] keeping the dialog locked; the error is shown here, inside the dialog.
  Future<void> _run() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    var succeeded = false;
    try {
      await widget.onConfirm!();
      succeeded = true;
    } finally {
      if (mounted && !succeeded) setState(() => _busy = false);
    }
  }

  void _showError(Object error, StackTrace stackTrace) {
    if (mounted) setState(() => _error = widget.errorMessage);
  }

  Future<void> _runCupertino() async {
    if (_busy) return;
    if (widget.onConfirm == null) return _close(true);
    try {
      await _run();
      _close(true);
    } catch (error, stackTrace) {
      _showError(error, stackTrace);
      if (mounted) setState(() => _contentFailures++);
    }
  }

  /// Called when the hold button fills (or on a screen reader double tap).
  Future<void> _runHold() async {
    if (_busy) return;
    if (widget.onConfirm == null) return _close(true);
    try {
      await _run();
    } catch (error, stackTrace) {
      _showError(error, stackTrace);
      if (mounted) setState(() => _contentFailures++);
      return;
    }
    if (!mounted) return;
    if (widget.doneLabel == null || context.isCupertino) return _close(true);
    setState(() => _done = true);
    _doneTimer = Timer(_doneHold, () => _close(true));
  }

  /// The hold button, swapped for a spinner while [onConfirm] runs and for the done verb after it.
  Widget _holdAction(BuildContext context, String holdLabel) {
    final tone = widget.destructive ? AppTone.danger : AppTone.info;
    final colors = context.tone(tone);
    final Widget child;
    if (_done) {
      child = Row(
        key: const ValueKey('done'),
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s8,
        children: [
          SuccessCheck(size: AppSizes.iconMedium, color: colors.accent),
          Flexible(
            child: Text(
              widget.doneLabel!,
              style: context.text.labelLarge?.copyWith(color: colors.accent),
            ),
          ),
        ],
      );
    } else if (_busy) {
      child = Semantics(
        key: const ValueKey('busy'),
        label: 'Carregando',
        child: SizedBox.square(
          dimension: AppSizes.iconMedium,
          child: CircularProgressIndicator.adaptive(
            strokeWidth: AppSizes.borderFocus,
            valueColor: AlwaysStoppedAnimation(colors.accent),
          ),
        ),
      );
    } else {
      // One node: the screen reader reads the verb and its double tap reaches the hold button.
      child = MergeSemantics(
        key: const ValueKey('idle'),
        child: Semantics(
          label: widget.confirmLabel,
          button: true,
          child: HoldToConfirm(
            label: holdLabel,
            tone: tone,
            onConfirmed: _runHold,
          ),
        ),
      );
    }
    final motion = context.motion;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.buttonMedium),
      child: AnimatedSwitcher(
        duration: context.duration((m) => m.fast),
        reverseDuration: context.duration((m) => m.exit),
        switchInCurve: motion.swap,
        switchOutCurve: motion.exitCurve,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.center,
          children: [
            // Keyed like the entries, so the button keeps its state (and the finger on it) when it leaves.
            for (final old in previous)
              ExcludeSemantics(key: old.key, child: old),
            if (current != null)
              ExcludeSemantics(
                key: current.key,
                excluding: false,
                child: current,
              ),
          ],
        ),
        // Fades in growing from 0.95, never from nothing.
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: _swapScaleBegin, end: 1)
                .animate(animation),
            child: child,
          ),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final error = _error;
    final holdLabel = widget.holdLabel;
    final cupertino = context.isCupertino;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        if (message != null) Text(message),
        if (error != null)
          // Rises in each time it appears; the confirm control (or the content around it) shakes and vibrates.
          Reveal(
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: context.colors.error),
              ),
            ),
          ),
        // The iOS alert actions are plain text rows: the hold button lives in the content instead.
        if (cupertino && holdLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s8),
            child: Center(child: _holdAction(context, holdLabel)),
          ),
      ],
    );
    final shakingContent = ShakeOnError(
      trigger: _contentFailures == 0 ? null : _contentFailures,
      haptic: AppHaptic.error,
      child: content,
    );
    final Widget dialog;
    if (cupertino) {
      dialog = CupertinoAlertDialog(
        title: Text(widget.title),
        content: shakingContent,
        actions: [
          CupertinoDialogAction(
            onPressed: _busy ? null : () => _close(false),
            child: Text(widget.cancelLabel),
          ),
          if (holdLabel == null)
            CupertinoDialogAction(
              isDestructiveAction: widget.destructive,
              isDefaultAction: !widget.destructive,
              onPressed: _busy ? null : _runCupertino,
              child: _busy
                  ? const CupertinoActivityIndicator()
                  : Text(widget.confirmLabel),
            ),
        ],
      );
    } else {
      final onConfirm = widget.onConfirm;
      dialog = AlertDialog(
        title: Text(widget.title),
        content: shakingContent,
        actions: [
          AppButton(
            label: widget.cancelLabel,
            variant: AppButtonVariant.text,
            onPressed: _busy ? null : () => _close(false),
          ),
          if (holdLabel != null)
            _holdAction(context, holdLabel)
          else
            AppButton(
              label: widget.confirmLabel,
              variant: widget.destructive
                  ? AppButtonVariant.danger
                  : AppButtonVariant.primary,
              onPressed: onConfirm == null ? () => _close(true) : _run,
              showSuccess: onConfirm != null && widget.doneLabel != null,
              successLabel: widget.doneLabel,
              onSuccessDone: onConfirm == null ? null : () => _close(true),
              onError: _showError,
            ),
        ],
      );
    }
    return PopScope(canPop: !_busy, child: dialog);
  }
}
