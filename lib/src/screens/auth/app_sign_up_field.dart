import 'package:flutter/services.dart';

import 'auth_texts.dart';
import 'auth_validators.dart';

/// Extra plain text field of the sign up screen, declared by the app (a tax id, a phone number).
///
/// [K] is the app's own key, preferably one of its enums: the typed value comes back in
/// `AppSignUpData.extra[key]`. Only plain text fields are supported.
final class AppSignUpField<K extends Object> {
  const AppSignUpField({
    required this.key,
    required this.label,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.isRequired = true,
    this.validator,
    this.initialValue,
  });

  final K key;
  final String label;
  final String? hint;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool isRequired;

  /// Gets the trimmed, non empty value. Returns the message to show, or `null` when valid.
  final String? Function(String value)? validator;
  final String? initialValue;

  /// Returns the message to show below the field for [value], or `null` when it is valid.
  ///
  /// The value is trimmed first. An empty optional field is valid and skips [validator].
  String? messageFor(String value, AppAuthFieldErrorTexts errors) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return isRequired ? errors.messageFor(AppAuthFieldError.required) : null;
    }
    return validator?.call(trimmed);
  }
}
