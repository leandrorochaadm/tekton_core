import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screen_test_utils.dart';

const _logo = SizedBox(key: Key('logo'), width: 200, height: 200);
const _background = SizedBox.expand(key: Key('background'));
const _wrongCredentials = 'E-mail ou senha incorretos.';
const _unexpected = 'Não foi possível entrar. Tente de novo.';
const _required = 'Preencha este campo.';
const _invalidEmail = 'Digite um e-mail válido, como nome@exemplo.com.';

class _FakeSignIn {
  _FakeSignIn([this.answer]);

  final Future<String?> Function()? answer;
  final List<(String, String)> calls = [];

  Future<String?> call(String email, String password) {
    calls.add((email, password));
    return answer?.call() ?? Future<String?>.value();
  }
}

Finder get _email => find.widgetWithText(AppTextField, 'E-mail');
Finder get _password => find.byType(AppPasswordField);
Finder get _submit => find.widgetWithText(AppButton, 'Entrar');

/// The button's outer render object takes no hit test entry, so taps aim at its label.
Finder get _submitLabel => find.descendant(of: _submit, matching: find.text('Entrar'));

Finder _editable(Finder field) => find.descendant(of: field, matching: find.byType(EditableText));

bool _hasFocus(WidgetTester tester, Finder field) => tester.widget<EditableText>(_editable(field)).focusNode.hasFocus;

bool _obscured(WidgetTester tester) => tester.widget<EditableText>(_editable(_password)).obscureText;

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

Future<_FakeSignIn> _pumpLogin(
  WidgetTester tester, {
  Future<String?> Function()? answer,
}) async {
  final signIn = _FakeSignIn(answer);
  await pumpScreen(tester, AppLoginScreen(onSignIn: signIn.call));
  await tester.pumpAndSettle();
  return signIn;
}

Future<void> _fill(
  WidgetTester tester, {
  String email = 'ana@x.com',
  String password = 'segredo1',
}) async {
  await tester.enterText(_email, email);
  await tester.enterText(_password, password);
  await tester.pump();
}

Future<void> _tapSubmit(WidgetTester tester) async {
  await tester.tap(_submitLabel);
  await tester.pumpAndSettle();
}

Future<void> _pressDone(WidgetTester tester) async {
  await tester.showKeyboard(_password);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

void main() {
  testWidgets('should call onSignIn with trimmed email when form is valid', (tester) async {
    final completer = Completer<String?>();
    final signIn = await _pumpLogin(tester, answer: () => completer.future);
    await _fill(tester, email: '  ana@x.com ');

    await tester.tap(_submitLabel);
    await tester.pump();

    expect(signIn.calls, [('ana@x.com', 'segredo1')]);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();
    expect(_shakeTrigger(tester), isNull);
  });

  testWidgets('should show returned message and reset autofill when sign in fails', (tester) async {
    await _pumpLogin(tester, answer: () async => _wrongCredentials);
    await _fill(tester);
    expect(_shakeTrigger(tester), isNull);
    tester.testTextInput.log.clear();

    await _tapSubmit(tester);

    expect(find.text(_wrongCredentials), findsOneWidget);
    expect(_autofillResets(tester), isNotEmpty);
    expect(_shakeTrigger(tester), isNotNull);
    expect(find.text('ana@x.com'), findsOneWidget);
    expect(
      tester.widget<EditableText>(_editable(_password)).controller.text,
      'segredo1',
    );
  });

  testWidgets('should show unexpected error when the returned message is blank', (tester) async {
    await _pumpLogin(tester, answer: () async => '  ');
    await _fill(tester);

    await _tapSubmit(tester);

    expect(find.text(_unexpected), findsOneWidget);
  });

  testWidgets('should show unexpected error and report when onSignIn throws', (tester) async {
    await _pumpLogin(tester, answer: () async => throw StateError('boom'));
    await _fill(tester);

    await tester.tap(_submitLabel);
    await tester.pump();

    expect(tester.takeException(), isA<StateError>());
    await tester.pumpAndSettle();
    expect(find.text(_unexpected), findsOneWidget);
  });

  testWidgets('should not call onSignIn when email is empty', (tester) async {
    final signIn = await _pumpLogin(tester);
    await _fill(tester, email: '');

    await _tapSubmit(tester);

    expect(signIn.calls, isEmpty);
    expect(find.text(_required), findsOneWidget);
    expect(_hasFocus(tester, _email), isTrue);
  });

  testWidgets('should show invalid email when email has no at sign', (tester) async {
    final signIn = await _pumpLogin(tester);
    await _fill(tester, email: 'ana.x.com');

    await _tapSubmit(tester);

    expect(signIn.calls, isEmpty);
    expect(find.text(_invalidEmail), findsOneWidget);
    expect(_shakeTrigger(tester), isNull);
  });

  testWidgets('should not call onSignIn when password is empty', (tester) async {
    final signIn = await _pumpLogin(tester);
    await _fill(tester, password: '');

    await _tapSubmit(tester);

    expect(signIn.calls, isEmpty);
    expect(find.text(_required), findsOneWidget);
    expect(_hasFocus(tester, _password), isTrue);
  });

  testWidgets('should focus first invalid field when both are empty', (tester) async {
    final signIn = await _pumpLogin(tester);

    await _tapSubmit(tester);

    expect(signIn.calls, isEmpty);
    expect(find.text(_required), findsNWidgets(2));
    expect(_hasFocus(tester, _email), isTrue);
  });

  testWidgets('should not require minimum password length', (tester) async {
    final signIn = await _pumpLogin(tester);
    await _fill(tester, password: 'abc');

    await _tapSubmit(tester);

    expect(signIn.calls, [('ana@x.com', 'abc')]);
  });

  testWidgets('should send password without trimming', (tester) async {
    final signIn = await _pumpLogin(tester);
    await _fill(tester, password: ' segredo1 ');

    await _tapSubmit(tester);

    expect(signIn.calls, [('ana@x.com', ' segredo1 ')]);
  });

  testWidgets('should call onSignIn once when submitted twice while busy', (tester) async {
    final completer = Completer<String?>();
    final signIn = await _pumpLogin(tester, answer: () => completer.future);
    await _fill(tester);

    await tester.tap(_submitLabel);
    await tester.pump();
    await tester.tap(_submitLabel, warnIfMissed: false);
    await tester.pump();
    await _pressDone(tester);

    expect(signIn.calls, hasLength(1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();
  });

  testWidgets('should submit when done is pressed on password', (tester) async {
    final signIn = await _pumpLogin(tester);
    await _fill(tester);

    await _pressDone(tester);
    await tester.pumpAndSettle();

    expect(signIn.calls, [('ana@x.com', 'segredo1')]);
  });

  testWidgets('should clear error message when a field changes', (tester) async {
    await _pumpLogin(tester, answer: () async => _wrongCredentials);
    await _fill(tester);

    for (final (field, value) in [
      (_email, 'bia@x.com'),
      (_password, 'segredo2'),
    ]) {
      await _tapSubmit(tester);
      expect(find.text(_wrongCredentials), findsOneWidget);

      await tester.enterText(field, value);
      await tester.pumpAndSettle();

      expect(find.text(_wrongCredentials), findsNothing);
    }
  });

  testWidgets('should clear field error as soon as the email becomes valid', (tester) async {
    await _pumpLogin(tester);
    await _fill(tester, email: 'ana');
    await _tapSubmit(tester);

    await tester.enterText(_email, 'ana@x');
    await tester.pumpAndSettle();
    expect(find.text(_invalidEmail), findsOneWidget);

    await tester.enterText(_email, 'ana@x.com');
    await tester.pumpAndSettle();
    expect(find.text(_invalidEmail), findsNothing);

    await tester.enterText(_email, 'ana');
    await tester.pumpAndSettle();
    expect(find.text(_invalidEmail), findsNothing);
  });

  testWidgets('should toggle password visibility and reset autofill when eye is tapped', (tester) async {
    await _pumpLogin(tester);
    await _fill(tester);
    expect(_obscured(tester), isTrue);
    tester.testTextInput.log.clear();

    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pumpAndSettle();

    expect(_obscured(tester), isFalse);
    expect(_autofillResets(tester), hasLength(1));

    await tester.tap(find.byTooltip('Esconder senha'));
    await tester.pumpAndSettle();

    expect(_obscured(tester), isTrue);
    expect(_autofillResets(tester), hasLength(2));
  });

  testWidgets('should hide links when callbacks are null', (tester) async {
    await _pumpLogin(tester);

    expect(find.byType(AppButton), findsOneWidget);
    expect(find.text('Esqueci a senha'), findsNothing);
    expect(find.text('Não tem conta?'), findsNothing);
    expect(find.text('Criar conta'), findsNothing);
  });

  testWidgets('should call link callbacks when tapped', (tester) async {
    var forgot = 0;
    var signUp = 0;
    await pumpScreen(
      tester,
      AppLoginScreen(
        onSignIn: _FakeSignIn().call,
        onForgotPassword: () => forgot++,
        onSignUp: () => signUp++,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Não tem conta?'), findsOneWidget);

    await tester.tap(find.text('Esqueci a senha'));
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();

    expect((forgot, signUp), (1, 1));
  });

  testWidgets('should draw veil and surface when background is given', (tester) async {
    await pumpScreen(
      tester,
      AppLoginScreen(onSignIn: _FakeSignIn().call, background: _background),
    );
    await tester.pumpAndSettle();
    final colors = AppTheme.lightOf(TektonPalette.financialSober).colorScheme;

    expect(find.byKey(const Key('background')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == colors.scrim.withValues(alpha: AppOpacity.veil),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: _submit,
        matching: find.byWidgetPredicate((w) {
          if (w is! DecoratedBox) return false;
          final decoration = w.decoration;
          return decoration is BoxDecoration && decoration.color == colors.surface;
        }),
      ),
      findsOneWidget,
    );
  });

  testWidgets('should show extra actions below submit', (tester) async {
    await pumpScreen(
      tester,
      AppLoginScreen(
        onSignIn: _FakeSignIn().call,
        extraActions: [
          AppButton(
            label: 'Entrar com Google',
            variant: AppButtonVariant.outline,
            onPressed: () {},
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.widgetWithText(AppButton, 'Entrar com Google')).dy,
      greaterThan(tester.getBottomLeft(_submit).dy),
    );
  });

  testWidgets('should shrink logo when keyboard is open', (tester) async {
    await pumpScreen(
      tester,
      AppLoginScreen(onSignIn: _FakeSignIn().call, logo: _logo),
    );
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    await tester.pumpAndSettle();

    final logoBox = find.ancestor(
      of: find.byKey(const Key('logo')),
      matching: find.byType(AnimatedContainer),
    );
    expect(tester.getSize(logoBox.first).height, AppSizes.logoSmall);
    expect(tester.getBottomLeft(_submit).dy, lessThanOrEqualTo(844 - 300));
  });

  testWidgets('should prefill email when initialEmail is given', (tester) async {
    await pumpScreen(
      tester,
      AppLoginScreen(
        onSignIn: _FakeSignIn().call,
        initialEmail: 'ana@x.com',
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<EditableText>(_editable(_email)).controller.text,
      'ana@x.com',
    );
  });

  testWidgets('should render with both palettes at 2.0 text scale', (tester) async {
    await expectScreenEverywhere(
      tester,
      () => AppLoginScreen(
        onSignIn: _FakeSignIn().call,
        onForgotPassword: () {},
        onSignUp: () {},
        extraActions: [
          AppButton(
            label: 'Entrar com Google',
            variant: AppButtonVariant.outline,
            onPressed: () {},
          ),
        ],
      ),
    );

    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final brightness in Brightness.values) {
        await pumpScreen(
          tester,
          AppLoginScreen(onSignIn: _FakeSignIn().call),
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
      AppLoginScreen(
        onSignIn: _FakeSignIn().call,
        logo: _logo,
        onForgotPassword: () {},
        onSignUp: () {},
      ),
      reduceMotion: true,
    );
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('should use custom texts when given', (tester) async {
    await pumpScreen(
      tester,
      AppLoginScreen(
        onSignIn: _FakeSignIn().call,
        texts: const AppLoginTexts(title: 'Entrar no Fuel', submit: 'Acessar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entrar no Fuel'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Acessar'), findsOneWidget);
  });

  group('remember me', () {
    testWidgets('should hide the check box when no callback is given', (tester) async {
      await _pumpLogin(tester);

      expect(find.byType(AppCheckbox), findsNothing);
      expect(find.text('Lembrar de mim'), findsNothing);
    });

    testWidgets('should report each toggle from the box and from the label', (tester) async {
      final values = <bool>[];
      await pumpScreen(
        tester,
        AppLoginScreen(
          onSignIn: _FakeSignIn().call,
          onForgotPassword: () {},
          onRememberMeChanged: values.add,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<AppCheckbox>(find.byType(AppCheckbox)).value, isFalse);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lembrar de mim'));
      await tester.pumpAndSettle();

      expect(values, [true, false]);
      expect(find.text('Esqueci a senha'), findsOneWidget);
    });

    testWidgets('should start checked when initialRememberMe is true', (tester) async {
      await pumpScreen(
        tester,
        AppLoginScreen(
          onSignIn: _FakeSignIn().call,
          onRememberMeChanged: (_) {},
          initialRememberMe: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<AppCheckbox>(find.byType(AppCheckbox)).value, isTrue);
    });
  });
}
