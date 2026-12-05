import 'dart:async';

import 'package:flutter/material.dart';

import '../../components/buttons.dart';
import '../../components/feedback.dart';
import '../../components/icons.dart';
import '../../components/tone.dart';
import '../../craft/tabular_text.dart';
import '../../icons/app_icons.dart';
import '../../motion/expand_reveal.dart';
import '../../theme/theme_context.dart';
import '../../theme/tokens.dart';
import 'app_auth_scaffold.dart';
import 'auth_texts.dart';

const _defaultCooldown = Duration(seconds: 60); // ui-lint: ignore UI002 wait

/// Ready-made "check your e-mail" screen, on an [AppAuthScaffold]: an envelope, the address the
/// link went to, and the optional resend and open e-mail actions.
///
/// With [onResend], the resend button waits [resendCooldown] and counts down on its label. It
/// returns `null` on success (a toast is shown and the wait restarts), or the message to show under
/// the button, as is. A thrown error is reported to [FlutterError]. The screen does not navigate nor
/// open the e-mail app: both are callbacks of the app.
class AppCheckEmailScreen extends StatefulWidget {
  const AppCheckEmailScreen({
    super.key,
    required this.email,
    required this.onBackToSignIn,
    this.onResend,
    this.onOpenEmailApp,
    this.resendCooldown = _defaultCooldown,
    this.startCooldownOnOpen = true,
    this.logo,
    this.background,
    this.header,
    this.footer,
    this.illustration,
    this.texts = const AppCheckEmailTexts(),
  }) : assert(resendCooldown >= Duration.zero);

  /// Shown as received.
  final String email;
  final VoidCallback onBackToSignIn;

  /// Null hides the resend button.
  final Future<String?> Function()? onResend;

  /// Null hides the open e-mail button.
  final VoidCallback? onOpenEmailApp;

  /// Wait between two e-mails, counted in one second ticks.
  final Duration resendCooldown;

  /// False leaves the resend button enabled when the screen opens.
  final bool startCooldownOnOpen;
  final Widget? logo;
  final Widget? background;
  final Widget? header;
  final Widget? footer;

  /// Replaces the default envelope.
  final Widget? illustration;
  final AppCheckEmailTexts texts;

  @override
  State<AppCheckEmailScreen> createState() => _AppCheckEmailScreenState();
}

class _AppCheckEmailScreenState extends State<AppCheckEmailScreen> {
  static const _tick = Duration(seconds: 1); // ui-lint: ignore UI002 step

  Timer? _timer;
  Duration _remaining = Duration.zero;
  String? _resendError;

  /// Kept so the text does not vanish while the error section collapses.
  String _lastResendError = '';

  /// Null until the first failed resend; each new value shakes the button.
  int? _failureCount;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    if (widget.onResend != null && widget.startCooldownOnOpen) _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Only sets fields: the caller rebuilds.
  void _startCooldown() {
    _remaining = widget.resendCooldown;
    _timer?.cancel();
    if (_remaining > Duration.zero) {
      _timer = Timer.periodic(_tick, _onTick);
    }
  }

  void _onTick(Timer timer) {
    if (!mounted) return;
    setState(() {
      _remaining -= _tick;
      if (_remaining <= Duration.zero) {
        _remaining = Duration.zero;
        timer.cancel();
      }
    });
  }

  /// Rounded up, so the label never reads zero while still waiting.
  int get _remainingSeconds =>
      (_remaining.inMicroseconds + Duration.microsecondsPerSecond - 1) ~/
      Duration.microsecondsPerSecond;

  Future<void> _resend() async {
    final onResend = widget.onResend;
    if (_resending || onResend == null) return;
    _resending = true;
    setState(() => _resendError = null);
    final unexpectedError = widget.texts.unexpectedError;
    String? message;
    try {
      message = await onResend();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'tekton_core',
          context: ErrorDescription('while resending the e-mail'),
        ),
      );
      message = unexpectedError;
    } finally {
      _resending = false;
    }
    if (!mounted) return;
    if (message == null) {
      showAppToast(context, widget.texts.resent, type: AppFeedbackType.success);
      setState(_startCooldown);
      return;
    }
    final shown = message.trim().isEmpty ? unexpectedError : message;
    setState(() {
      _resendError = shown;
      _lastResendError = shown;
      _failureCount = (_failureCount ?? 0) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;
    final onOpenEmailApp = widget.onOpenEmailApp;

    return AppAuthScaffold(
      logo: widget.logo,
      background: widget.background,
      header: widget.header,
      footer: widget.footer,
      title: texts.title,
      subtitle: texts.message(widget.email),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: widget.illustration ??
                AppIconTile(
                  icon: AppIcons.mail.regular,
                  tone: AppTone.info,
                  size: AppIconSize.xlarge,
                ),
          ),
          const SizedBox(height: AppSpacing.s24),
          if (widget.onResend != null) ...[
            _resendButton(context),
            ExpandReveal(
              expanded: _resendError != null,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _lastResendError,
                    style: context.text.bodyMedium
                        ?.copyWith(color: context.colors.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
          if (onOpenEmailApp != null) ...[
            const SizedBox(height: AppSpacing.s12),
            AppButton(
              label: texts.openEmailApp,
              variant: AppButtonVariant.outline,
              onPressed: onOpenEmailApp,
              expand: true,
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          Center(
            child: AppButton(
              label: texts.backToSignIn,
              variant: AppButtonVariant.text,
              onPressed: widget.onBackToSignIn,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resendButton(BuildContext context) {
    final waiting = _remaining > Duration.zero;
    // Tabular figures keep the countdown label from jumping in width, whatever the app font.
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: context.text.copyWith(
          labelLarge: context.text.labelLarge?.tabular,
        ),
      ),
      child: AppButton(
        label: waiting
            ? widget.texts.resendIn(_remainingSeconds)
            : widget.texts.resend,
        variant: AppButtonVariant.primary,
        onPressed: waiting ? null : _resend,
        errorTrigger: _failureCount,
        expand: true,
      ),
    );
  }
}
