import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screen_test_utils.dart';

enum ProfileField { cpf }

const _validCpf = '12345678909';
const _required = 'Preencha este campo.';
const _invalidEmail = 'Digite um e-mail válido, como nome@exemplo.com.';
const _tooShort = 'A senha precisa ter pelo menos 8 caracteres.';
const _mismatch = 'As senhas não são iguais.';
const _termsNotAccepted = 'Marque que você aceita os termos para continuar.';
const _needsNumber = 'Use pelo menos um número.';
const _invalidCpf = 'CPF inválido.';
const _emailTaken = 'Este e-mail já tem conta.';
const _unexpected = 'Não foi possível criar a conta. Tente de novo.';

final _cpfField = AppSignUpField<ProfileField>(
  key: ProfileField.cpf,
  label: 'CPF',
  keyboardType: TextInputType.number,
  validator: (v) => v == _validCpf ? null : _invalidCpf,
);

String? _requireNumber(String password) => password.contains(RegExp(r'\d')) ? null : _needsNumber;

class _FakeSignUp {
  _FakeSignUp([this.answer]);

  final Future<String?> Function()? answer;
  final List<AppSignUpData<ProfileField>> calls = [];

  Future<String?> call(AppSignUpData<ProfileField> data) {
    calls.add(data);
    return answer?.call() ?? Future<String?>.value();
  }
}

Finder get _name => find.widgetWithText(AppTextField, 'Nome');
Finder get _email => find.widgetWithText(AppTextField, 'E-mail');
Finder get _cpf => find.widgetWithText(AppTextField, 'CPF');
Finder get _password => find.byType(AppPasswordField).at(0);
Finder get _confirm => find.byType(AppPasswordField).at(1);
Finder get _submit => find.widgetWithText(AppButton, 'Criar conta');

/// The button's outer render object takes no hit test entry, so taps aim at its label.
Finder get _submitLabel => find.descendant(of: _submit, matching: find.text('Criar conta'));

EditableText _editable(WidgetTester tester, Finder field) => tester.widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );

bool _hasFocus(WidgetTester tester, Finder field) => _editable(tester, field).focusNode.hasFocus;

String _text(WidgetTester tester, Finder field) => _editable(tester, field).controller.text;

Finder _errorIn(Finder field, String message) => find.descendant(of: field, matching: find.text(message));

bool _checked(WidgetTester tester) => tester.widget<AppCheckbox>(find.byType(AppCheckbox)).value;

Iterable<MethodCall> _autofillResets(WidgetTester tester) => tester.testTextInput.log.where(
      (call) => call.method == 'TextInput.finishAutofillContext' && call.arguments == false,
    );

Object? _shakeTrigger(WidgetTester tester) => tester
    .widget<ShakeOnError>(
      find
          .ancestor(
            of: find.byType(AutofillGroup),
            matching: find.byType(ShakeOnError),
          )
          .first,
    )
    .trigger;

Future<_FakeSignUp> _pumpSignUp(
  WidgetTester tester, {
  Future<String?> Function()? answer,
  List<AppSignUpField<ProfileField>> extraFields = const [],
  String? Function(String)? passwordValidator,
  VoidCallback? onSignIn,
  VoidCallback? onOpenTerms,
  VoidCallback? onOpenPrivacy,
  String? initialEmail,
  bool showName = true,
  bool nameRequired = true,
  AppSignUpTexts texts = const AppSignUpTexts(),
}) async {
  final signUp = _FakeSignUp(answer);
  await pumpScreen(
    tester,
    AppSignUpScreen<ProfileField>(
      onSignUp: signUp.call,
      extraFields: extraFields,
      passwordValidator: passwordValidator,
      onSignIn: onSignIn,
      onOpenTerms: onOpenTerms,
      onOpenPrivacy: onOpenPrivacy,
      initialEmail: initialEmail,
      showName: showName,
      nameRequired: nameRequired,
      texts: texts,
    ),
  );
  await tester.pumpAndSettle();
  return signUp;
}

Future<void> _enter(WidgetTester tester, Finder field, String value) async {
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.enterText(field, value);
  await tester.pump();
}

Future<void> _fill(
  WidgetTester tester, {
  String name = 'Ana Souza',
  String email = 'ana@x.com',
  String? cpf,
  String password = 'segredo12',
  String? confirm,
}) async {
  await _enter(tester, _name, name);
  await _enter(tester, _email, email);
  if (cpf != null) await _enter(tester, _cpf, cpf);
  await _enter(tester, _password, password);
  await _enter(tester, _confirm, confirm ?? password);
}

bool _enabled(WidgetTester tester, Finder field) => field.evaluate().single.widget is AppPasswordField
    ? tester.widget<AppPasswordField>(field).enabled
    : tester.widget<AppTextField>(field).enabled;

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

Future<void> _tapSubmit(WidgetTester tester) async {
  await _tapVisible(tester, _submitLabel);
  await tester.pumpAndSettle();
}

Future<void> _tapOnText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.byType(AppCheckbox));
  await tester.pump();
  await tester.tapOnText(find.textRange.ofSubstring(text));
  await tester.pumpAndSettle();
}

Future<void> _pressDone(WidgetTester tester) async {
  await tester.showKeyboard(_confirm);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

void main() {
  testWidgets('should call onSignUp with extra values when form is valid', (tester) async {
    final completer = Completer<String?>();
    final signUp = await _pumpSignUp(
      tester,
      answer: () => completer.future,
      extraFields: [_cpfField],
    );
    await _fill(
      tester,
      name: '  Ana Souza ',
      email: ' ana@x.com ',
      cpf: ' $_validCpf ',
    );

    await _tapVisible(tester, _submitLabel);
    await tester.pump();

    final data = signUp.calls.single;
    expect(data.name, 'Ana Souza');
    expect(data.email, 'ana@x.com');
    expect(data.password, 'segredo12');
    expect(data.extra, {ProfileField.cpf: _validCpf});
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();
    expect(_shakeTrigger(tester), isNull);
  });

  testWidgets('should reject password shorter than minPasswordLength', (tester) async {
    final signUp = await _pumpSignUp(tester);
    await _fill(tester, password: 'abcdef1');

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_password, _tooShort), findsOneWidget);
  });

  testWidgets('should accept password with exactly minPasswordLength', (tester) async {
    final signUp = await _pumpSignUp(tester);
    await _fill(tester, password: 'abcdefg1');

    await _tapSubmit(tester);

    expect(signUp.calls.single.password, 'abcdefg1');
  });

  testWidgets('should show mismatch when confirmation differs', (tester) async {
    final signUp = await _pumpSignUp(tester);
    await _fill(tester, confirm: 'segredo13');

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_confirm, _mismatch), findsOneWidget);
  });

  testWidgets('should show passwordValidator message when it rejects', (tester) async {
    final signUp = await _pumpSignUp(tester, passwordValidator: _requireNumber);
    await _fill(tester, password: 'abcdefgh');

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_password, _needsNumber), findsOneWidget);
  });

  testWidgets('should not call passwordValidator when password is too short', (tester) async {
    var calls = 0;
    await _pumpSignUp(
      tester,
      passwordValidator: (password) {
        calls++;
        return _requireNumber(password);
      },
    );
    await _fill(tester, password: 'abc1');

    await _tapSubmit(tester);

    expect(calls, 0);
    expect(_errorIn(_password, _tooShort), findsOneWidget);
  });

  testWidgets('should revalidate confirmation when password changes', (tester) async {
    await _pumpSignUp(tester);
    await _fill(tester, password: 'segredo1x', confirm: 'segredo12');
    await _tapSubmit(tester);
    expect(_errorIn(_confirm, _mismatch), findsOneWidget);

    await _enter(tester, _password, 'segredo12');
    await tester.pumpAndSettle();

    expect(find.text(_mismatch), findsNothing);
  });

  testWidgets('should toggle only the tapped password field', (tester) async {
    await _pumpSignUp(tester);
    await _fill(tester);

    await _tapVisible(
      tester,
      find.descendant(
        of: _password,
        matching: find.byTooltip('Mostrar senha'),
      ),
    );
    await tester.pumpAndSettle();

    expect(_editable(tester, _password).obscureText, isFalse);
    expect(_editable(tester, _confirm).obscureText, isTrue);
  });

  testWidgets('should not call onSignUp when name is empty', (tester) async {
    final signUp = await _pumpSignUp(tester);
    await _fill(tester, name: '');

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_name, _required), findsOneWidget);
    expect(_hasFocus(tester, _name), isTrue);
    expect(_shakeTrigger(tester), isNull);
  });

  testWidgets('should show invalid email when email has no at sign', (tester) async {
    final signUp = await _pumpSignUp(tester);
    await _fill(tester, email: 'ana.x.com');

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_email, _invalidEmail), findsOneWidget);
    expect(_hasFocus(tester, _email), isTrue);
  });

  testWidgets('should validate field when it loses focus after being touched', (tester) async {
    await _pumpSignUp(tester);

    await _tapVisible(tester, _name);
    await tester.pump();
    expect(find.text(_required), findsNothing);
    await _tapVisible(tester, _email);
    await tester.pumpAndSettle();

    expect(_errorIn(_name, _required), findsOneWidget);
    expect(find.text(_required), findsOneWidget);
  });

  testWidgets('should clear field error as soon as the field becomes valid', (tester) async {
    await _pumpSignUp(tester);
    await _fill(tester, name: '');
    await _tapSubmit(tester);

    await _enter(tester, _name, 'A');
    await tester.pumpAndSettle();

    expect(find.text(_required), findsNothing);
  });

  testWidgets('should require extra field when isRequired', (tester) async {
    final signUp = await _pumpSignUp(tester, extraFields: [_cpfField]);
    await _fill(tester);

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_cpf, _required), findsOneWidget);
    expect(_hasFocus(tester, _cpf), isTrue);
  });

  testWidgets('should show extra field validator message', (tester) async {
    final signUp = await _pumpSignUp(tester, extraFields: [_cpfField]);
    await _fill(tester, cpf: '111');

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_cpf, _invalidCpf), findsOneWidget);
    expect(_hasFocus(tester, _cpf), isTrue);
  });

  testWidgets('should send empty string for empty optional extra field', (tester) async {
    var calls = 0;
    final signUp = await _pumpSignUp(
      tester,
      extraFields: [
        AppSignUpField<ProfileField>(
          key: ProfileField.cpf,
          label: 'CPF',
          isRequired: false,
          validator: (_) {
            calls++;
            return _invalidCpf;
          },
        ),
      ],
    );
    await _fill(tester);

    await _tapSubmit(tester);

    expect(calls, 0);
    expect(signUp.calls.single.extra, {ProfileField.cpf: ''});
  });

  testWidgets('should prefill extra field when initialValue is given', (tester) async {
    final signUp = await _pumpSignUp(
      tester,
      extraFields: const [
        AppSignUpField<ProfileField>(
          key: ProfileField.cpf,
          label: 'CPF',
          initialValue: _validCpf,
        ),
      ],
    );
    expect(_text(tester, _cpf), _validCpf);
    await _fill(tester);

    await _tapSubmit(tester);

    expect(signUp.calls.single.extra, {ProfileField.cpf: _validCpf});
  });

  testWidgets('should block submit when terms are not accepted', (tester) async {
    final signUp = await _pumpSignUp(tester, onOpenTerms: () {});
    await _fill(tester);
    expect(_shakeTrigger(tester), isNull);

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(find.text(_termsNotAccepted), findsOneWidget);
    expect(_shakeTrigger(tester), isNotNull);
  });

  testWidgets('should clear terms error and submit when box is checked', (tester) async {
    final signUp = await _pumpSignUp(tester, onOpenTerms: () {});
    await _fill(tester);
    await _tapSubmit(tester);

    await _tapVisible(tester, find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text(_termsNotAccepted), findsNothing);

    await _tapSubmit(tester);
    expect(signUp.calls, hasLength(1));
  });

  testWidgets('should open terms and privacy when links are tapped', (tester) async {
    var terms = 0;
    var privacy = 0;
    await _pumpSignUp(
      tester,
      onOpenTerms: () => terms++,
      onOpenPrivacy: () => privacy++,
    );
    expect(
      find.text('Li e aceito os termos de uso e a política de privacidade'),
      findsOneWidget,
    );

    await _tapOnText(tester, 'termos de uso');
    await _tapOnText(tester, 'política de privacidade');

    expect((terms, privacy), (1, 1));
  });

  testWidgets('should hide privacy link when onOpenPrivacy is null', (tester) async {
    await _pumpSignUp(tester, onOpenTerms: () {});

    expect(find.text('Li e aceito os termos de uso'), findsOneWidget);
    expect(find.textContaining('privacidade'), findsNothing);
  });

  testWidgets('should not toggle checkbox when terms link is tapped', (tester) async {
    var terms = 0;
    await _pumpSignUp(tester, onOpenTerms: () => terms++);

    await _tapOnText(tester, 'termos de uso');

    expect(terms, 1);
    expect(_checked(tester), isFalse);
  });

  testWidgets('should toggle checkbox when the label is tapped', (tester) async {
    var terms = 0;
    await _pumpSignUp(tester, onOpenTerms: () => terms++);

    await _tapOnText(tester, 'Li e aceito os');
    expect(_checked(tester), isTrue);

    await _tapOnText(tester, 'Li e aceito os');
    expect(_checked(tester), isFalse);
    expect(terms, 0);
  });

  testWidgets('should vibrate when the terms text is tapped', (tester) async {
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics.add('${call.arguments}');
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await _pumpSignUp(tester, onOpenTerms: () {});

    await _tapOnText(tester, 'Li e aceito os');

    expect(_checked(tester), isTrue);
    expect(haptics, isNotEmpty);
  });

  testWidgets('should prefill email when initialEmail is given', (tester) async {
    await _pumpSignUp(tester, initialEmail: 'ana@x.com');

    expect(_text(tester, _email), 'ana@x.com');
  });

  testWidgets('should hide terms checkbox when onOpenTerms is null', (tester) async {
    final signUp = await _pumpSignUp(tester);
    expect(find.byType(AppCheckbox), findsNothing);
    await _fill(tester);

    await _tapSubmit(tester);

    expect(signUp.calls, hasLength(1));
  });

  testWidgets('should show returned message when sign up fails', (tester) async {
    await _pumpSignUp(tester, answer: () async => _emailTaken);
    await _fill(tester);
    tester.testTextInput.log.clear();

    await _tapSubmit(tester);

    expect(find.text(_emailTaken), findsOneWidget);
    expect(_autofillResets(tester), isNotEmpty);
    expect(_shakeTrigger(tester), isNotNull);
    expect(_text(tester, _name), 'Ana Souza');
    expect(_text(tester, _email), 'ana@x.com');
    expect(_text(tester, _password), 'segredo12');
    expect(_text(tester, _confirm), 'segredo12');
  });

  testWidgets('should show unexpected error when onSignUp throws', (tester) async {
    await _pumpSignUp(tester, answer: () async => throw StateError('boom'));
    await _fill(tester);

    await _tapVisible(tester, _submitLabel);
    await tester.pump();

    expect(tester.takeException(), isA<StateError>());
    await tester.pumpAndSettle();
    expect(find.text(_unexpected), findsOneWidget);
  });

  testWidgets('should clear error message when a field changes', (tester) async {
    await _pumpSignUp(tester, answer: () async => _emailTaken);
    await _fill(tester);
    await _tapSubmit(tester);
    expect(find.text(_emailTaken), findsOneWidget);

    await _enter(tester, _email, 'bia@x.com');
    await tester.pumpAndSettle();

    expect(find.text(_emailTaken), findsNothing);
  });

  testWidgets('should call onSignUp once when submitted twice while busy', (tester) async {
    final completer = Completer<String?>();
    final signUp = await _pumpSignUp(tester, answer: () => completer.future);
    await _fill(tester);

    await _tapVisible(tester, _submitLabel);
    await tester.pump();
    await tester.tap(_submitLabel, warnIfMissed: false);
    await tester.pump();
    await _pressDone(tester);

    expect(signUp.calls, hasLength(1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();
  });

  testWidgets('should hide name field and send empty name when showName is false', (tester) async {
    final signUp = await _pumpSignUp(tester, showName: false);
    expect(_name, findsNothing);
    await _enter(tester, _email, 'ana@x.com');
    await _enter(tester, _password, 'segredo12');
    await _enter(tester, _confirm, 'segredo12');

    await _tapSubmit(tester);

    expect(signUp.calls.single.name, '');
    expect(signUp.calls.single.email, 'ana@x.com');
  });

  testWidgets('should submit with empty name when nameRequired is false', (tester) async {
    final signUp = await _pumpSignUp(tester, nameRequired: false);
    await _fill(tester, name: '');

    await _tapSubmit(tester);

    expect(signUp.calls.single.name, '');
    expect(find.text(_required), findsNothing);
  });

  testWidgets('should still require name when nameRequired is true by default', (tester) async {
    final signUp = await _pumpSignUp(tester, nameRequired: true);
    await _fill(tester, name: '');

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_name, _required), findsOneWidget);
  });

  testWidgets('should disable fields and show loading while submitting then restore', (tester) async {
    final completer = Completer<String?>();
    final signUp = await _pumpSignUp(tester, answer: () => completer.future, extraFields: [_cpfField]);
    await _fill(tester, cpf: _validCpf);
    for (final field in [_name, _email, _cpf, _password, _confirm]) {
      expect(_enabled(tester, field), isTrue);
    }
    expect(tester.widget<AppButton>(_submit).loading, isFalse);

    await _tapVisible(tester, _submitLabel);
    await tester.pump();

    expect(signUp.calls, hasLength(1));
    for (final field in [_name, _email, _cpf, _password, _confirm]) {
      expect(_enabled(tester, field), isFalse);
    }
    expect(tester.widget<AppButton>(_submit).loading, isTrue);

    completer.complete(null);
    await tester.pumpAndSettle();

    for (final field in [_name, _email, _cpf, _password, _confirm]) {
      expect(_enabled(tester, field), isTrue);
    }
    expect(tester.widget<AppButton>(_submit).loading, isFalse);
  });

  testWidgets('should lock the form when submitted with Enter on the last field', (tester) async {
    final completer = Completer<String?>();
    final signUp = await _pumpSignUp(tester, answer: () => completer.future);
    await _fill(tester);

    await _pressDone(tester);

    expect(signUp.calls, hasLength(1));
    expect(_enabled(tester, _email), isFalse);
    expect(_enabled(tester, _confirm), isFalse);
    expect(tester.widget<AppButton>(_submit).loading, isTrue);

    completer.complete(null);
    await tester.pumpAndSettle();
    expect(_enabled(tester, _email), isTrue);
    expect(tester.widget<AppButton>(_submit).loading, isFalse);
  });

  testWidgets('should reset autofill form when sign up throws', (tester) async {
    await _pumpSignUp(tester, answer: () async => throw StateError('boom'));
    await _fill(tester);
    tester.testTextInput.log.clear();

    await _tapVisible(tester, _submitLabel);
    await tester.pump();
    expect(tester.takeException(), isA<StateError>());
    await tester.pumpAndSettle();

    expect(_autofillResets(tester), isNotEmpty);
  });

  testWidgets('should not reset autofill form when sign up succeeds', (tester) async {
    await _pumpSignUp(tester);
    await _fill(tester);
    tester.testTextInput.log.clear();

    await _tapSubmit(tester);

    expect(_autofillResets(tester), isEmpty);
  });

  testWidgets('should show required error on empty password with filled confirmation', (tester) async {
    final signUp = await _pumpSignUp(tester);
    await _fill(tester, password: '', confirm: 'segredo12');

    await _tapSubmit(tester);

    expect(signUp.calls, isEmpty);
    expect(_errorIn(_password, _required), findsOneWidget);
  });

  testWidgets('should move focus from e-mail to password when the name is hidden', (tester) async {
    await _pumpSignUp(tester, showName: false);
    await tester.showKeyboard(_email);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    expect(_hasFocus(tester, _password), isTrue);
  });

  testWidgets('should drop focus from the field after a server error', (tester) async {
    await _pumpSignUp(tester, answer: () async => _emailTaken);
    await _fill(tester);
    await tester.showKeyboard(_confirm);
    await tester.pump();
    expect(_hasFocus(tester, _confirm), isTrue);

    await _tapSubmit(tester);

    expect(find.text(_emailTaken), findsOneWidget);
    for (final field in [_name, _email, _password, _confirm]) {
      expect(_hasFocus(tester, field), isFalse);
    }
  });

  testWidgets('should show sign in link only when onSignIn is given', (tester) async {
    await _pumpSignUp(tester);
    expect(find.text('Já tem conta?'), findsNothing);
    expect(find.text('Entrar'), findsNothing);

    var signIn = 0;
    await _pumpSignUp(tester, onSignIn: () => signIn++);
    expect(find.text('Já tem conta?'), findsOneWidget);
    await _tapVisible(tester, find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(signIn, 1);
  });

  testWidgets('should render with both palettes at 2.0 text scale', (tester) async {
    Widget build() => AppSignUpScreen<ProfileField>(
          onSignUp: _FakeSignUp().call,
          onSignIn: () {},
          extraFields: [_cpfField],
          onOpenTerms: () {},
          onOpenPrivacy: () {},
        );
    await expectScreenEverywhere(tester, build);

    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final brightness in Brightness.values) {
        await pumpScreen(
          tester,
          build(),
          palette: palette,
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expectPrimaryFromTheme(tester, palette, brightness);
      }
    }
  });

  testWidgets('should not animate when reduce motion is on', (tester) async {
    await pumpScreen(
      tester,
      AppSignUpScreen<ProfileField>(
        onSignUp: _FakeSignUp().call,
        onSignIn: () {},
        extraFields: [_cpfField],
        onOpenTerms: () {},
      ),
      reduceMotion: true,
    );
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('should use custom texts when given', (tester) async {
    await _pumpSignUp(
      tester,
      texts: const AppSignUpTexts(
        title: 'Cadastro no Fuel',
        submit: 'Cadastrar',
      ),
    );

    expect(find.text('Cadastro no Fuel'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Cadastrar'), findsOneWidget);
  });
}
