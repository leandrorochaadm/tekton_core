import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

void main() {
  group('AppAuthFieldErrorTexts', () {
    test('should return default message for each field error', () {
      const texts = AppAuthFieldErrorTexts();
      final messages = {
        for (final error in AppAuthFieldError.values) error: texts.messageFor(error, minLength: 8, maxLength: 8),
      };

      expect(messages, {
        AppAuthFieldError.required: 'Preencha este campo.',
        AppAuthFieldError.invalidEmail: 'Digite um e-mail válido, como nome@exemplo.com.',
        AppAuthFieldError.passwordTooShort: 'A senha precisa ter pelo menos 8 caracteres.',
        AppAuthFieldError.passwordTooLong: 'Use no máximo 8 caracteres.',
        AppAuthFieldError.passwordMismatch: 'As senhas não são iguais.',
        AppAuthFieldError.termsNotAccepted: 'Marque que você aceita os termos para continuar.',
      });
    });

    test('should interpolate minLength in passwordTooShort', () {
      expect(
        const AppAuthFieldErrorTexts().messageFor(AppAuthFieldError.passwordTooShort, minLength: 8),
        'A senha precisa ter pelo menos 8 caracteres.',
      );
    });

    test('should build too long message from max length', () {
      const texts = AppAuthFieldErrorTexts();
      expect(texts.messageFor(AppAuthFieldError.passwordTooLong, maxLength: 71), 'Use no máximo 71 caracteres.');
      expect(
        AppAuthFieldErrorTexts(passwordTooLong: (max) => 'Até $max.')
            .messageFor(AppAuthFieldError.passwordTooLong, maxLength: 5),
        'Até 5.',
      );
      expect(() => texts.messageFor(AppAuthFieldError.passwordTooLong), throwsAssertionError);
    });

    test('should assert when passwordTooShort has no minLength', () {
      expect(
        () => const AppAuthFieldErrorTexts().messageFor(AppAuthFieldError.passwordTooShort),
        throwsAssertionError,
      );
    });

    test('should use custom field error texts when given', () {
      final texts = AppAuthFieldErrorTexts(
        required: 'Campo obrigatório.',
        passwordTooShort: (minLength) => 'Mínimo $minLength.',
      );

      expect(
        texts.messageFor(AppAuthFieldError.required),
        'Campo obrigatório.',
      );
      expect(
        texts.messageFor(AppAuthFieldError.passwordTooShort, minLength: 6),
        'Mínimo 6.',
      );
    });
  });

  group('screen texts', () {
    test('should build default check email message and resend countdown', () {
      const texts = AppCheckEmailTexts();

      expect(
        texts.message('ana@x.com'),
        'Enviamos um link para ana@x.com. Abra o e-mail e siga as instruções.',
      );
      expect(texts.resendIn(60), 'Reenviar em 60 s');
    });

    test('should keep defaults and override only given texts', () {
      const login = AppLoginTexts();
      const signUp = AppSignUpTexts();
      const forgotPassword = AppForgotPasswordTexts();
      const custom = AppLoginTexts(title: 'Entrar no Fuel');

      expect(login.title, 'Entrar');
      expect(signUp.title, 'Criar conta');
      expect(forgotPassword.title, 'Recuperar senha');
      expect(custom.title, 'Entrar no Fuel');
      expect(custom.submit, 'Entrar');
      for (final fieldErrors in [
        login.fieldErrors,
        signUp.fieldErrors,
        forgotPassword.fieldErrors,
      ]) {
        expect(fieldErrors.required, 'Preencha este campo.');
      }
    });
  });
}
