import 'package:flutter/material.dart';

import '../../components/buttons.dart';
import '../../components/selection.dart';
import '../../motion/expand_reveal.dart';
import '../../motion/app_haptic.dart';
import '../../motion/shake_on_error.dart';
import '../../theme/theme_context.dart';
import '../../theme/tokens.dart';
import '../../widgets/app_password_field.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/autofill_form_reset.dart';
import 'app_auth_scaffold.dart';
import 'auth_texts.dart';
import 'auth_validators.dart';

/// Signs the user in. Returns `null` on success, or the message to show under the form, as is.
typedef AppSignInCallback = Future<String?> Function(
  String email,
  String password,
);

/// Ready-made login screen: e-mail, password, one main action and optional links, on an
/// [AppAuthScaffold].
///
/// The fields are checked before [onSignIn] is called; the e-mail goes trimmed and the password as
/// typed. The screen does not navigate: on success the app does. A returned message, or a thrown
/// error (reported to [FlutterError]), shakes the form and keeps what was typed.
class AppLoginScreen extends StatefulWidget {
  const AppLoginScreen({
    super.key,
    required this.onSignIn,
    this.onForgotPassword,
    this.onSignUp,
    this.logo,
    this.background,
    this.header,
    this.footer,
    this.extraActions = const [],
    this.initialEmail,
    this.onRememberMeChanged,
    this.initialRememberMe = false,
    this.texts = const AppLoginTexts(),
  });

  final AppSignInCallback onSignIn;

  /// Null hides the "forgot password" link.
  final VoidCallback? onForgotPassword;

  /// Null hides the sign up prompt and link.
  final VoidCallback? onSignUp;
  final Widget? logo;
  final Widget? background;
  final Widget? header;
  final Widget? footer;

  /// The app's own actions (social sign in), shown below the main button.
  final List<Widget> extraActions;
  final String? initialEmail;

  /// Shows the "remember me" check box when not null; called with the new value on each toggle.
  ///
  /// The screen only reports the choice: the app keeps it and decides what remembering means
  /// (session lifetime, saved e-mail) when [onSignIn] runs.
  final ValueChanged<bool>? onRememberMeChanged;

  /// Starting value of the "remember me" check box.
  final bool initialRememberMe;
  final AppLoginTexts texts;

  @override
  State<AppLoginScreen> createState() => _AppLoginScreenState();
}

class _AppLoginScreenState extends State<AppLoginScreen> {
  late final TextEditingController _emailController = TextEditingController(text: widget.initialEmail);
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  AppAuthFieldError? _emailError;
  AppAuthFieldError? _passwordError;
  String? _submitError;

  /// Kept so the text does not vanish while the error section collapses.
  String _lastSubmitError = '';

  /// Null until the first failed submit; each new value shakes the form.
  int? _failureCount;
  bool _submitting = false;
  late bool _rememberMe = widget.initialRememberMe;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onRememberMeChanged(bool value) {
    setState(() => _rememberMe = value);
    widget.onRememberMeChanged?.call(value);
  }

  void _onEmailChanged(String value) {
    setState(() {
      _submitError = null;
      if (_emailError != null) _emailError = AppAuthValidators.email(value);
    });
  }

  void _onPasswordChanged(String value) {
    setState(() {
      _submitError = null;
      if (_passwordError != null) {
        _passwordError = AppAuthValidators.requiredText(value);
      }
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final email = _emailController.text;
    final password = _passwordController.text;
    final emailError = AppAuthValidators.email(email);
    final passwordError = AppAuthValidators.requiredText(password);
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError != null || passwordError != null) {
      (emailError != null ? _emailFocus : _passwordFocus).requestFocus();
      return;
    }

    _submitting = true;
    final unexpectedError = widget.texts.unexpectedError;
    String? message;
    try {
      message = await widget.onSignIn(email.trim(), password);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'tekton_core',
          context: ErrorDescription('while signing in'),
        ),
      );
      message = unexpectedError;
    } finally {
      _submitting = false;
    }
    if (!mounted || message == null) return;
    _showSubmitError(message.trim().isEmpty ? unexpectedError : message);
  }

  void _showSubmitError(String message) {
    // Web: drops the dormant autofill form so the password field can still be edited.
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
    final passwordError = _passwordError;
    final onForgotPassword = widget.onForgotPassword;
    final onSignUp = widget.onSignUp;
    final onRememberMeChanged = widget.onRememberMeChanged;

    return AppAuthScaffold(
      logo: widget.logo,
      background: widget.background,
      header: widget.header,
      footer: widget.footer,
      title: texts.title,
      subtitle: texts.subtitle,
      body: ShakeOnError(
        trigger: _failureCount,
        haptic: AppHaptic.error,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: _emailController,
                    focusNode: _emailFocus,
                    labelText: texts.emailLabel,
                    hintText: texts.emailHint,
                    keyboardType: TextInputType.emailAddress,
                    textCapitalization: TextCapitalization.none,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    errorText: emailError == null ? null : texts.fieldErrors.messageFor(emailError),
                    onChanged: (value) => _onEmailChanged(value ?? ''),
                    onSubmitted: (_) => _passwordFocus.requestFocus(),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppPasswordField(
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    labelText: texts.passwordLabel,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.done,
                    errorText: passwordError == null ? null : texts.fieldErrors.messageFor(passwordError),
                    onChanged: _onPasswordChanged,
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            if (onForgotPassword != null || onRememberMeChanged != null) ...[
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                alignment: onRememberMeChanged == null ? WrapAlignment.end : WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (onRememberMeChanged != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppCheckbox(
                          value: _rememberMe,
                          semanticLabel: texts.rememberMe,
                          onChanged: _onRememberMeChanged,
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            AppHaptic.selection.play();
                            _onRememberMeChanged(!_rememberMe);
                          },
                          child: ExcludeSemantics(
                            child: Text(
                              texts.rememberMe,
                              style: context.text.bodyMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (onForgotPassword != null)
                    AppButton(
                      label: texts.forgotPassword,
                      variant: AppButtonVariant.text,
                      onPressed: onForgotPassword,
                    ),
                ],
              ),
            ],
            ExpandReveal(
              expanded: _submitError != null,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _lastSubmitError,
                    style: context.text.bodyMedium?.copyWith(color: context.colors.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s24),
            AppButton(label: texts.submit, onPressed: _submit, expand: true),
            for (final action in widget.extraActions) ...[
              const SizedBox(height: AppSpacing.s12),
              action,
            ],
            if (onSignUp != null) ...[
              const SizedBox(height: AppSpacing.s24),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(texts.signUpPrompt, style: context.text.bodyMedium),
                  AppButton(
                    label: texts.signUp,
                    variant: AppButtonVariant.text,
                    onPressed: onSignUp,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
