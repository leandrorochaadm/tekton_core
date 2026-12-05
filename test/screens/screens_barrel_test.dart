import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

void main() {
  test('should export ready-made screens from the package barrel', () {
    // A symbol missing from the barrel makes this file fail to compile.
    final types = <Type>[
      AppAuthScaffold,
      AppLoginScreen,
      AppSignUpScreen<String>,
      AppForgotPasswordScreen,
      AppCheckEmailScreen,
      AppResultScreen,
      AppSignUpField<String>,
      AppSignUpData<String>,
      AppAuthValidators,
      AppLoginTexts,
    ];

    expect(types, isNotEmpty);
    expect(AppOpacity.veil, inInclusiveRange(0, 1));
  });
}
