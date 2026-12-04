/// Format problem of an authentication form field.
enum AppAuthFieldError {
  required,
  invalidEmail,
  passwordTooShort,
  passwordMismatch,
  termsNotAccepted,
}

/// Pure format checks for the authentication forms.
///
/// Each check returns `null` when the value is valid.
abstract final class AppAuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Requires some content besides blank spaces.
  static AppAuthFieldError? requiredText(String value) {
    return value.trim().isEmpty ? AppAuthFieldError.required : null;
  }

  /// Requires an email address, ignoring surrounding spaces.
  static AppAuthFieldError? email(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return AppAuthFieldError.required;
    return _emailPattern.hasMatch(trimmed)
        ? null
        : AppAuthFieldError.invalidEmail;
  }

  /// Requires a new password with at least [minLength] characters.
  ///
  /// The value is not trimmed: spaces are part of the password.
  static AppAuthFieldError? newPassword(
    String value, {
    required int minLength,
  }) {
    if (value.isEmpty) return AppAuthFieldError.required;
    return value.length < minLength ? AppAuthFieldError.passwordTooShort : null;
  }

  /// Requires [value] to be exactly equal to [password], without trimming.
  static AppAuthFieldError? confirmation(String value, String password) {
    if (value.isEmpty) return AppAuthFieldError.required;
    return value == password ? null : AppAuthFieldError.passwordMismatch;
  }
}
