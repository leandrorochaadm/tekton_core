import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
import '../../widgets/app_password_checklist.dart';
import 'app_auth_scaffold.dart';
import 'app_password_rule.dart';
import 'app_sign_up_field.dart';
import 'auth_texts.dart';
import 'auth_validators.dart';

/// What the person typed in the sign up form.
///
/// [name], [email] and the [extra] values come trimmed; [password] comes as typed. An empty
/// optional extra field comes as `''`.
final class AppSignUpData<K extends Object> {
  const AppSignUpData({
    required this.name,
    required this.email,
    required this.password,
    this.extra = const {},
  });

  final String name;
  final String email;
  final String password;

  /// Values of the extra fields, by [AppSignUpField.key].
  final Map<K, String> extra;
}

/// Creates the account. Returns `null` on success, or the message to show under the form, as is.
typedef AppSignUpCallback<K extends Object> = Future<String?> Function(
  AppSignUpData<K> data,
);

/// Ready-made sign up screen: name, e-mail, the app's extra fields, password, confirmation and
/// optional terms, on an [AppAuthScaffold].
///
/// Each field is checked when it loses focus, and all of them before [onSignUp] is called. The
/// screen does not navigate: on success the app does. A returned message, or a thrown error
/// (reported to [FlutterError]), shakes the form and keeps what was typed.
///
/// [extraFields] and [showName] are read only once, when the screen is created: changing them afterwards
/// does not rebuild the fields. The [extraFields] keys must be unique.
class AppSignUpScreen<K extends Object> extends StatefulWidget {
  const AppSignUpScreen({
    super.key,
    required this.onSignUp,
    this.onSignIn,
    this.extraFields = const [],
    this.showName = true,
    this.nameRequired = true,
    this.minPasswordLength = 8,
    this.maxPasswordLength,
    this.passwordValidator,
    this.passwordRules = const [],
    this.nameValidator,
    this.emailValidator,
    this.submitOnlyWhenValid = false,
    this.onOpenTerms,
    this.onOpenPrivacy,
    this.initialEmail,
    this.logo,
    this.background,
    this.header,
    this.footer,
    this.texts = const AppSignUpTexts(),
  })  : assert(minPasswordLength >= 1, 'minPasswordLength must be at least 1'),
        assert(
          maxPasswordLength == null || maxPasswordLength >= minPasswordLength,
          'maxPasswordLength must be null or at least minPasswordLength',
        );

  final AppSignUpCallback<K> onSignUp;

  /// Null hides the sign in prompt and link.
  final VoidCallback? onSignIn;
  final List<AppSignUpField<K>> extraFields;

  /// False hides the name field; [AppSignUpData.name] then comes as `''`.
  final bool showName;

  /// False lets the name stay empty. Ignored when [showName] is false.
  final bool nameRequired;
  final int minPasswordLength;

  /// Null means no maximum. A longer password shows the "too long" message as it is typed.
  final int? maxPasswordLength;

  /// The app's own password rule, called only for a password that already has the minimum length.
  /// Returns the message to show, or `null` when valid.
  final String? Function(String password)? passwordValidator;

  /// Requirements listed live below the password field. When not empty, the "required" and "too short"
  /// messages are not written under the field (the checklist already shows them), but they still block
  /// the sending.
  final List<AppPasswordRule> passwordRules;

  /// The app's own name rule, called with the trimmed name, only when it is not empty and after the
  /// field is left or before sending. Returns the message to show, or `null` when valid.
  final String? Function(String name)? nameValidator;

  /// The app's own e-mail rule, called with the trimmed e-mail, only after the standard format passed.
  /// Returns the message to show, or `null` when valid.
  final String? Function(String email)? emailValidator;

  /// True keeps the button disabled while any field is invalid or a required acceptance is unchecked.
  /// False keeps it always enabled and checks everything on send.
  final bool submitOnlyWhenValid;

  /// Not null shows the terms checkbox, and the terms are required.
  final VoidCallback? onOpenTerms;

  /// Null hides the privacy policy link. With [onOpenTerms] it joins the terms text; alone it shows a
  /// required "I accept the privacy policy" checkbox.
  final VoidCallback? onOpenPrivacy;
  final String? initialEmail;
  final Widget? logo;
  final Widget? background;
  final Widget? header;
  final Widget? footer;
  final AppSignUpTexts texts;

  @override
  State<AppSignUpScreen<K>> createState() => _AppSignUpScreenState<K>();
}

/// State of one text field: its text, focus, shown error and whether it was already left.
class _FieldState {
  _FieldState([String? initialValue]) : controller = TextEditingController(text: initialValue);

  final TextEditingController controller;
  final FocusNode focus = FocusNode();
  String? error;
  bool touched = false;
  bool hadFocus = false;

  String get text => controller.text;

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

class _AppSignUpScreenState<K extends Object> extends State<AppSignUpScreen<K>> {
  final _FieldState _name = _FieldState();
  late final _FieldState _email = _FieldState(widget.initialEmail);
  final _FieldState _password = _FieldState();
  final _FieldState _confirm = _FieldState();
  late final List<AppSignUpField<K>> _extraSpecs;
  late final List<_FieldState> _extras;

  /// In screen order: it drives both the Enter key and the focus on the first invalid field.
  late final List<_FieldState> _fields;

  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()..onTap = () => widget.onOpenTerms?.call();
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()..onTap = () => widget.onOpenPrivacy?.call();

  bool _termsAccepted = false;
  bool _termsError = false;
  String? _submitError;

  /// Kept so the text does not vanish while the error section collapses.
  String _lastSubmitError = '';

  /// Terms and privacy policy, or only the privacy policy when there is no terms callback.
  bool get _needsAcceptance => widget.onOpenTerms != null || widget.onOpenPrivacy != null;
  bool get _privacyOnly => widget.onOpenTerms == null && widget.onOpenPrivacy != null;

  /// Null until the first shake; each new value shakes the form.
  int? _shakeCount;
  bool _submitting = false;
  final GlobalKey _errorKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _extraSpecs = List.of(widget.extraFields);
    assert(
      _extraSpecs.map((field) => field.key).toSet().length == _extraSpecs.length,
      'extraFields keys must be unique',
    );
    _extras = [
      for (final field in _extraSpecs) _FieldState(field.initialValue),
    ];
    _fields = [if (widget.showName) _name, _email, ..._extras, _password, _confirm];
    for (final field in _fields) {
      field.focus.addListener(() => _onFocusChanged(field));
    }
  }

  @override
  void dispose() {
    for (final field in _fields) {
      if (field != _name) field.dispose();
    }
    _name.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  String? _messageFor(_FieldState field) {
    final errors = widget.texts.fieldErrors;
    String? from(AppAuthFieldError? error) => error == null
        ? null
        : errors.messageFor(error, minLength: widget.minPasswordLength, maxLength: widget.maxPasswordLength);

    if (field == _name) {
      final required = widget.nameRequired ? from(AppAuthValidators.requiredText(field.text)) : null;
      if (required != null) return required;
      final name = field.text.trim();
      return name.isEmpty ? null : widget.nameValidator?.call(name);
    }
    if (field == _email) {
      return from(AppAuthValidators.email(field.text)) ?? widget.emailValidator?.call(field.text.trim());
    }
    if (field == _password) {
      final error = AppAuthValidators.newPassword(
        field.text,
        minLength: widget.minPasswordLength,
        maxLength: widget.maxPasswordLength,
      );
      if (error != null) {
        // The checklist already shows an empty or short password.
        final listed = widget.passwordRules.isNotEmpty && error != AppAuthFieldError.passwordTooLong;
        return listed ? null : from(error);
      }
      return widget.passwordValidator?.call(field.text);
    }
    if (field == _confirm) {
      return from(AppAuthValidators.confirmation(field.text, _password.text));
    }
    return _extraSpecs[_extras.indexOf(field)].messageFor(field.text, errors);
  }

  void _check(_FieldState field) => field.error = _messageFor(field);

  bool get _passwordValid =>
      AppAuthValidators.newPassword(
            _password.text,
            minLength: widget.minPasswordLength,
            maxLength: widget.maxPasswordLength,
          ) ==
          null &&
      widget.passwordValidator?.call(_password.text) == null &&
      widget.passwordRules.every((rule) => rule.isMet(_password.text));

  /// Pure: writes no error text and does not touch the focus.
  bool _isInvalid(_FieldState field) {
    if (field == _password) return !_passwordValid;
    return _messageFor(field) != null;
  }

  bool get _formValid => !_fields.any(_isInvalid) && (!_needsAcceptance || _termsAccepted);

  bool get _passwordTooLong => widget.maxPasswordLength != null && _password.text.length > widget.maxPasswordLength!;

  void _onFocusChanged(_FieldState field) {
    if (field.focus.hasFocus) {
      field.hadFocus = true;
      return;
    }
    if (!field.hadFocus || !mounted) return;
    setState(() {
      field.touched = true;
      _check(field);
    });
  }

  void _onChanged(_FieldState field) {
    setState(() {
      _submitError = null;
      // Too long shows (and clears) as it is typed, without leaving the field.
      if (field.error != null || (field == _password && _passwordTooLong)) _check(field);
      if (field == _password && _confirm.touched) _check(_confirm);
    });
  }

  void _focusNext(_FieldState field) => _fields[_fields.indexOf(field) + 1].focus.requestFocus();

  void _setTerms(bool accepted) {
    setState(() {
      _termsAccepted = accepted;
      if (accepted) _termsError = false;
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (widget.submitOnlyWhenValid && !_formValid) return;
    final termsMissing = _needsAcceptance && !_termsAccepted;
    setState(() {
      for (final field in _fields) {
        field.touched = true;
        _check(field);
      }
      _termsError = termsMissing;
      if (termsMissing) _shakeCount = (_shakeCount ?? 0) + 1;
    });
    for (final field in _fields) {
      if (field.error != null || _isInvalid(field)) {
        field.focus.requestFocus();
        return;
      }
    }
    if (termsMissing) return;

    setState(() => _submitting = true);
    final unexpectedError = widget.texts.unexpectedError;
    String? message;
    try {
      message = await widget.onSignUp(
        AppSignUpData<K>(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          extra: {
            for (final (index, field) in _extraSpecs.indexed) field.key: _extras[index].text.trim(),
          },
        ),
      );
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'tekton_core',
          context: ErrorDescription('while signing up'),
        ),
      );
      message = unexpectedError;
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
    if (!mounted || message == null) return;
    _showSubmitError(message.trim().isEmpty ? unexpectedError : message);
  }

  void _showSubmitError(String message) {
    // Web: drops the dormant autofill form so the password fields can still be edited.
    resetAutofillForm();
    setState(() {
      _submitError = message;
      _lastSubmitError = message;
      _shakeCount = (_shakeCount ?? 0) + 1;
    });
    // Close the keyboard so it does not cover the message, wait for the message to finish expanding,
    // then bring it into view.
    FocusManager.instance.primaryFocus?.unfocus();
    final scrollDuration = context.duration((m) => m.medium);
    final settleDuration = scrollDuration + context.duration((m) => m.fast);
    final scrollCurve = context.motion.move;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(settleDuration, () {
        if (!mounted) return;
        final errorContext = _errorKey.currentContext;
        if (errorContext == null) return;
        // The error context belongs to this State, which was checked with `mounted` just above.
        // ignore: use_build_context_synchronously
        Scrollable.ensureVisible(errorContext, duration: scrollDuration, curve: scrollCurve, alignment: 0.5);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;
    final onSignIn = widget.onSignIn;

    return AppAuthScaffold(
      logo: widget.logo,
      background: widget.background,
      header: widget.header,
      footer: widget.footer,
      title: texts.title,
      subtitle: texts.subtitle,
      body: ShakeOnError(
        trigger: _shakeCount,
        haptic: AppHaptic.error,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _form(texts),
            if (_needsAcceptance) ...[
              const SizedBox(height: AppSpacing.s16),
              _terms(context),
            ],
            ExpandReveal(
              key: _errorKey,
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
            AppButton(
              label: texts.submit,
              onPressed: widget.submitOnlyWhenValid && !_formValid ? null : _submit,
              loading: _submitting,
              expand: true,
            ),
            if (onSignIn != null) ...[
              const SizedBox(height: AppSpacing.s24),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(texts.signInPrompt, style: context.text.bodyMedium),
                  AppButton(
                    label: texts.signIn,
                    variant: AppButtonVariant.text,
                    onPressed: onSignIn,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _form(AppSignUpTexts texts) {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showName) ...[
            _textField(
              _name,
              label: texts.nameLabel,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          _textField(
            _email,
            label: texts.emailLabel,
            hint: texts.emailHint,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          for (final (index, field) in _extraSpecs.indexed) ...[
            const SizedBox(height: AppSpacing.s16),
            _textField(
              _extras[index],
              label: field.label,
              hint: field.hint,
              keyboardType: field.keyboardType,
              textCapitalization: field.textCapitalization,
              inputFormatters: field.inputFormatters,
              autofillHints: field.autofillHints,
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          AppPasswordField(
            controller: _password.controller,
            focusNode: _password.focus,
            labelText: texts.passwordLabel,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.next,
            enabled: !_submitting,
            errorText: _password.error,
            onChanged: (_) => _onChanged(_password),
            onSubmitted: (_) => _focusNext(_password),
          ),
          if (widget.passwordRules.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s8),
            AppPasswordChecklist(password: _password.text, rules: widget.passwordRules),
          ],
          const SizedBox(height: AppSpacing.s16),
          AppPasswordField(
            controller: _confirm.controller,
            focusNode: _confirm.focus,
            labelText: texts.confirmPasswordLabel,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            enabled: !_submitting,
            errorText: _confirm.error,
            onChanged: (_) => _onChanged(_confirm),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    );
  }

  Widget _textField(
    _FieldState field, {
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    Iterable<String>? autofillHints,
  }) {
    return AppTextField(
      controller: field.controller,
      focusNode: field.focus,
      labelText: label,
      hintText: hint,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      textInputAction: TextInputAction.next,
      enabled: !_submitting,
      errorText: field.error,
      onChanged: (_) => _onChanged(field),
      onSubmitted: (_) => _focusNext(field),
    );
  }

  /// Only built with `onOpenTerms` or `onOpenPrivacy`. A tap on a link beats the tap that toggles the box, because
  /// the span recognizer sits deeper in the tree.
  Widget _terms(BuildContext context) {
    final texts = widget.texts;
    final privacyOnly = _privacyOnly;
    final prefix = privacyOnly ? texts.privacyOnlyPrefix : texts.termsPrefix;
    final linkStyle = TextStyle(
      color: context.colors.primary,
      decoration: TextDecoration.underline,
      decorationColor: context.colors.primary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Row(
            children: [
              AppCheckbox(
                value: _termsAccepted,
                onChanged: _setTerms,
                semanticLabel: privacyOnly
                    ? '${texts.privacyOnlyPrefix}${texts.privacyLink}'
                    : '${texts.termsPrefix}${texts.termsLink}',
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    AppHaptic.selection.play();
                    _setTerms(!_termsAccepted);
                  },
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: prefix),
                        if (privacyOnly)
                          TextSpan(
                            text: texts.privacyLink,
                            style: linkStyle,
                            recognizer: _privacyTap,
                          )
                        else
                          TextSpan(
                            text: texts.termsLink,
                            style: linkStyle,
                            recognizer: _termsTap,
                          ),
                        if (!privacyOnly && widget.onOpenPrivacy != null) ...[
                          TextSpan(text: texts.privacyJoiner),
                          TextSpan(
                            text: texts.privacyLink,
                            style: linkStyle,
                            recognizer: _privacyTap,
                          ),
                        ],
                      ],
                    ),
                    style: context.text.bodyMedium,
                  ),
                ),
              ),
            ],
          ),
        ),
        ExpandReveal(
          expanded: _termsError,
          child: Semantics(
            liveRegion: true,
            child: Text(
              texts.fieldErrors.messageFor(AppAuthFieldError.termsNotAccepted),
              style: context.text.bodySmall?.copyWith(color: context.colors.error),
            ),
          ),
        ),
      ],
    );
  }
}
