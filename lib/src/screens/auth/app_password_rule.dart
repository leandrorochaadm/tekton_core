/// One requirement of a new password, shown by the password checklist and checked by the sign up screen.
final class AppPasswordRule {
  const AppPasswordRule({required this.label, required this.isMet});

  /// Text the person reads, in the app's language.
  final String label;

  /// Receives the password exactly as typed, without trimming.
  final bool Function(String password) isMet;
}
