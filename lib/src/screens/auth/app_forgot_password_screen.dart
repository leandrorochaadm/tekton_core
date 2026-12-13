import 'package:flutter/material.dart';

import '../../components/buttons.dart';
import '../../motion/expand_reveal.dart';
import '../../motion/app_haptic.dart';
import '../../motion/shake_on_error.dart';
import '../../theme/theme_context.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/autofill_form_reset.dart';
import 'app_auth_scaffold.dart';
import 'auth_texts.dart';
import 'auth_validators.dart';

/// Asks for the password reset link. Returns `null` on success, or the message to show under the
/// field, as is.
typedef AppSendResetCallback = Future<String?> Function(String email);

/// Ready-made forgot password screen: one e-mail field and one main action, on an
/// [AppAuthScaffold].
///
/// The e-mail is checked and trimmed before [onSend] is called. The screen does not navigate: on
/// success it calls [onSent] and the app opens its confirmation screen. A returned message, or a
/// thrown error (reported to [FlutterError]), shakes the form and keeps what was typed.
class AppForgotPasswordScreen extends StatefulWidget {
  const AppForgotPasswordScreen({
    super.key,
    required this.onSend,
    required this.onSent,
    this.onBackToSignIn,
    this.initialEmail,
    this.logo,
    this.background,
    this.header,
    this.footer,
    this.texts = const AppForgotPasswordTexts(),
  });

  final AppSendResetCallback onSend;

  /// Receives the same trimmed e-mail given to [onSend].
  final ValueChanged<String> onSent;

  /// Null hides the sign in link; the back arrow then pops the route.
  final VoidCallback? onBackToSignIn;
  final String? initialEmail;
  final Widget? logo;
  final Widget? background;
  final Widget? header;
  final Widget? footer;
  final AppForgotPasswordTexts texts;

  @override
  State<AppForgotPasswordScreen> createState() =>
      _AppForgotPasswordScreenState();
}

class _AppForgotPasswordScreenState extends State<AppForgotPasswordScreen> {
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail);
  final FocusNode _emailFocus = FocusNode();

  AppAuthFieldError? _emailError;
  String? _submitError;

  /// Kept so the text does not vanish while the error section collapses.
  String _lastSubmitError = '';

  /// Null until the first failed submit; each new value shakes the form.
  int? _failureCount;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  void _onEmailChanged(String value) {
    setState(() {
      _submitError = null;
      if (_emailError != null) _emailError = AppAuthValidators.email(value);
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final email = _emailController.text;
    final emailError = AppAuthValidators.email(email);
    setState(() => _emailError = emailError);
    if (emailError != null) {
      _emailFocus.requestFocus();
      return;
    }

    _submitting = true;
    final trimmedEmail = email.trim();
    final unexpectedError = widget.texts.unexpectedError;
    String? message;
    try {
      message = await widget.onSend(trimmedEmail);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'tekton_core',
          context: ErrorDescription('while sending the reset link'),
        ),
      );
      message = unexpectedError;
    } finally {
      _submitting = false;
    }
    if (!mounted) return;
    if (message == null) {
      widget.onSent(trimmedEmail);
      return;
    }
    _showSubmitError(message.trim().isEmpty ? unexpectedError : message);
  }

  void _showSubmitError(String message) {
    // Web: drops the dormant autofill form so the field can still be edited.
    resetAutofillForm();
    setState(() {
      _submitError = message;
      _lastSubmitError = message;
      _failureCount = (_failureCount ?? 0) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;
    final emailError = _emailError;
    final onBackToSignIn = widget.onBackToSignIn;

    return AppAuthScaffold(
      showBack: true,
      onBack: onBackToSignIn,
      backTooltip: texts.backToSignIn,
      logo: widget.logo,
      background: widget.background,
      header: widget.header,
      footer: widget.footer,
      title: texts.title,
      subtitle: texts.message,
      body: ShakeOnError(
        trigger: _failureCount,
        haptic: AppHaptic.error,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AutofillGroup(
              child: AppTextField(
                controller: _emailController,
                focusNode: _emailFocus,
                labelText: texts.emailLabel,
                hintText: texts.emailHint,
                keyboardType: TextInputType.emailAddress,
                textCapitalization: TextCapitalization.none,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                errorText: emailError == null
                    ? null
                    : texts.fieldErrors.messageFor(emailError),
                onChanged: (value) => _onEmailChanged(value ?? ''),
                onSubmitted: (_) => _submit(),
              ),
            ),
            ExpandReveal(
              expanded: _submitError != null,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _lastSubmitError,
                    style: context.text.bodyMedium
                        ?.copyWith(color: context.colors.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s24),
            AppButton(label: texts.submit, onPressed: _submit, expand: true),
            if (onBackToSignIn != null) ...[
              const SizedBox(height: AppSpacing.s12),
              Center(
                child: AppButton(
                  label: texts.backToSignIn,
                  variant: AppButtonVariant.text,
                  onPressed: onBackToSignIn,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
