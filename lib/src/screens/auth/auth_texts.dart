import 'auth_validators.dart';

String _passwordTooShort(int minLength) => 'A senha precisa ter pelo menos $minLength caracteres.';

String _passwordTooLong(int maxLength) => 'Use no máximo $maxLength caracteres.';

String _checkEmailMessage(String email) => 'Enviamos um link para $email. Abra o e-mail e siga as instruções.';

String _resendIn(int seconds) => 'Reenviar em $seconds s';

/// Messages shown below an invalid authentication field.
///
/// Defaults are in Brazilian Portuguese; the app overrides only what it wants.
final class AppAuthFieldErrorTexts {
  const AppAuthFieldErrorTexts({
    this.required = 'Preencha este campo.',
    this.invalidEmail = 'Digite um e-mail válido, como nome@exemplo.com.',
    this.passwordTooShort = _passwordTooShort,
    this.passwordTooLong = _passwordTooLong,
    this.passwordMismatch = 'As senhas não são iguais.',
    this.termsNotAccepted = 'Marque que você aceita os termos para continuar.',
  });

  final String required;
  final String invalidEmail;
  final String Function(int minLength) passwordTooShort;
  final String Function(int maxLength) passwordTooLong;
  final String passwordMismatch;
  final String termsNotAccepted;

  /// Returns the message for [error].
  ///
  /// [minLength] is mandatory for [AppAuthFieldError.passwordTooShort] and [maxLength] for
  /// [AppAuthFieldError.passwordTooLong]; each is ignored otherwise.
  String messageFor(AppAuthFieldError error, {int? minLength, int? maxLength}) {
    assert(
      error != AppAuthFieldError.passwordTooShort || minLength != null,
      'minLength is required for passwordTooShort',
    );
    assert(
      error != AppAuthFieldError.passwordTooLong || maxLength != null,
      'maxLength is required for passwordTooLong',
    );
    return switch (error) {
      AppAuthFieldError.required => required,
      AppAuthFieldError.invalidEmail => invalidEmail,
      AppAuthFieldError.passwordTooShort => passwordTooShort(minLength!),
      AppAuthFieldError.passwordTooLong => passwordTooLong(maxLength!),
      AppAuthFieldError.passwordMismatch => passwordMismatch,
      AppAuthFieldError.termsNotAccepted => termsNotAccepted,
    };
  }
}

/// Texts of the login screen.
///
/// Defaults are in Brazilian Portuguese; the app overrides only what it wants.
final class AppLoginTexts {
  const AppLoginTexts({
    this.title = 'Entrar',
    this.subtitle,
    this.emailLabel = 'E-mail',
    this.emailHint = 'nome@exemplo.com',
    this.passwordLabel = 'Senha',
    this.submit = 'Entrar',
    this.rememberMe = 'Lembrar de mim',
    this.forgotPassword = 'Esqueci a senha',
    this.signUpPrompt = 'Não tem conta?',
    this.signUp = 'Criar conta',
    this.unexpectedError = 'Não foi possível entrar. Tente de novo.',
    this.fieldErrors = const AppAuthFieldErrorTexts(),
  });

  final String title;
  final String? subtitle;
  final String emailLabel;
  final String emailHint;
  final String passwordLabel;
  final String submit;
  final String rememberMe;
  final String forgotPassword;
  final String signUpPrompt;
  final String signUp;
  final String unexpectedError;
  final AppAuthFieldErrorTexts fieldErrors;
}

/// Texts of the sign up screen.
///
/// Defaults are in Brazilian Portuguese; the app overrides only what it wants.
final class AppSignUpTexts {
  const AppSignUpTexts({
    this.title = 'Criar conta',
    this.subtitle,
    this.nameLabel = 'Nome',
    this.emailLabel = 'E-mail',
    this.emailHint = 'nome@exemplo.com',
    this.passwordLabel = 'Senha',
    this.confirmPasswordLabel = 'Confirmar senha',
    this.termsPrefix = 'Li e aceito os ',
    this.termsLink = 'termos de uso',
    this.privacyOnlyPrefix = 'Li e aceito a ',
    this.privacyJoiner = ' e a ',
    this.privacyLink = 'política de privacidade',
    this.submit = 'Criar conta',
    this.signInPrompt = 'Já tem conta?',
    this.signIn = 'Entrar',
    this.unexpectedError = 'Não foi possível criar a conta. Tente de novo.',
    this.fieldErrors = const AppAuthFieldErrorTexts(),
  });

  final String title;
  final String? subtitle;
  final String nameLabel;
  final String emailLabel;
  final String emailHint;
  final String passwordLabel;
  final String confirmPasswordLabel;
  final String termsPrefix;
  final String termsLink;
  final String privacyOnlyPrefix;
  final String privacyJoiner;
  final String privacyLink;
  final String submit;
  final String signInPrompt;
  final String signIn;
  final String unexpectedError;
  final AppAuthFieldErrorTexts fieldErrors;
}

/// Texts of the password recovery screen.
///
/// Defaults are in Brazilian Portuguese; the app overrides only what it wants.
final class AppForgotPasswordTexts {
  const AppForgotPasswordTexts({
    this.title = 'Recuperar senha',
    this.message = 'Digite o e-mail da sua conta. '
        'Vamos enviar um link para criar uma senha nova.',
    this.emailLabel = 'E-mail',
    this.emailHint = 'nome@exemplo.com',
    this.submit = 'Enviar link',
    this.backToSignIn = 'Voltar para o login',
    this.unexpectedError = 'Não foi possível enviar. Tente de novo.',
    this.fieldErrors = const AppAuthFieldErrorTexts(),
  });

  final String title;
  final String message;
  final String emailLabel;
  final String emailHint;
  final String submit;
  final String backToSignIn;
  final String unexpectedError;
  final AppAuthFieldErrorTexts fieldErrors;
}

/// Texts of the "check your email" screen.
///
/// Defaults are in Brazilian Portuguese; the app overrides only what it wants.
final class AppCheckEmailTexts {
  const AppCheckEmailTexts({
    this.title = 'Confira seu e-mail',
    this.message = _checkEmailMessage,
    this.openEmailApp = 'Abrir e-mail',
    this.resend = 'Reenviar e-mail',
    this.resendIn = _resendIn,
    this.resent = 'E-mail reenviado.',
    this.backToSignIn = 'Voltar para o login',
    this.unexpectedError = 'Não foi possível reenviar. Tente de novo.',
  });

  final String title;
  final String Function(String email) message;
  final String openEmailApp;
  final String resend;
  final String Function(int seconds) resendIn;
  final String resent;
  final String backToSignIn;
  final String unexpectedError;
}
