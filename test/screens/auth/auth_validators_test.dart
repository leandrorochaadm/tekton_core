import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

void main() {
  group('requiredText', () {
    test('should return null when required text has content', () {
      expect(AppAuthValidators.requiredText('Ana'), isNull);
    });

    test('should return required when text is empty or blank', () {
      expect(AppAuthValidators.requiredText(''), AppAuthFieldError.required);
      expect(AppAuthValidators.requiredText('   '), AppAuthFieldError.required);
    });
  });

  group('email', () {
    test('should accept email with surrounding spaces', () {
      expect(AppAuthValidators.email(' ana@x.com '), isNull);
    });

    test('should return required when email is empty', () {
      expect(AppAuthValidators.email(''), AppAuthFieldError.required);
      expect(AppAuthValidators.email('  '), AppAuthFieldError.required);
    });

    test('should return invalidEmail when email has no at sign', () {
      expect(
        AppAuthValidators.email('ana.x.com'),
        AppAuthFieldError.invalidEmail,
      );
    });

    test('should return invalidEmail when domain has no dot or email has inner space', () {
      expect(AppAuthValidators.email('ana@x'), AppAuthFieldError.invalidEmail);
      expect(
        AppAuthValidators.email('ana @x.com'),
        AppAuthFieldError.invalidEmail,
      );
    });
  });

  group('newPassword', () {
    test('should return required when new password is empty', () {
      expect(
        AppAuthValidators.newPassword('', minLength: 8),
        AppAuthFieldError.required,
      );
    });

    test('should return passwordTooShort when password is shorter than minLength', () {
      expect(
        AppAuthValidators.newPassword('abcdefg', minLength: 8),
        AppAuthFieldError.passwordTooShort,
      );
    });

    test('should accept password with length equal to minLength', () {
      expect(AppAuthValidators.newPassword('abcdefgh', minLength: 8), isNull);
    });

    test('should accept password longer than minLength', () {
      expect(AppAuthValidators.newPassword('abcdefghi', minLength: 8), isNull);
    });

    test('should not trim new password', () {
      expect(AppAuthValidators.newPassword('   ', minLength: 3), isNull);
    });
  });

  group('newPassword maxLength', () {
    test('should return too long only above maxLength', () {
      expect(AppAuthValidators.newPassword('a' * 71, minLength: 8, maxLength: 71), isNull);
      expect(
        AppAuthValidators.newPassword('a' * 72, minLength: 8, maxLength: 71),
        AppAuthFieldError.passwordTooLong,
      );
      expect(AppAuthValidators.newPassword('a' * 500, minLength: 8), isNull);
    });
  });

  group('confirmation', () {
    test('should return required when confirmation is empty', () {
      expect(
        AppAuthValidators.confirmation('', 'segredo1'),
        AppAuthFieldError.required,
      );
    });

    test('should return passwordMismatch when confirmation differs', () {
      expect(
        AppAuthValidators.confirmation('segredo2', 'segredo1'),
        AppAuthFieldError.passwordMismatch,
      );
      expect(
        AppAuthValidators.confirmation('segredo1 ', 'segredo1'),
        AppAuthFieldError.passwordMismatch,
      );
    });

    test('should return null when confirmation matches', () {
      expect(AppAuthValidators.confirmation('segredo1', 'segredo1'), isNull);
    });
  });
}
