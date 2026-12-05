import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screen_test_utils.dart';

const _notFound = 'E-mail não encontrado.';
const _unexpected = 'Não foi possível enviar. Tente de novo.';
const _required = 'Preencha este campo.';
const _invalidEmail = 'Digite um e-mail válido, como nome@exemplo.com.';
const _backLink = 'Voltar para o login';

class _FakeSend {
  _FakeSend([this.answer]);

  final Future<String?> Function()? answer;
  final List<String> calls = [];

  Future<String?> call(String email) {
    calls.add(email);
    return answer?.call() ?? Future<String?>.value();
  }
}

Finder get _email => find.widgetWithText(AppTextField, 'E-mail');
Finder get _submit => find.widgetWithText(AppButton, 'Enviar link');

/// The button's outer render object takes no hit test entry, so taps aim at its label.
Finder get _submitLabel =>
    find.descendant(of: _submit, matching: find.text('Enviar link'));

EditableText _editable(WidgetTester tester) => tester.widget<EditableText>(
      find.descendant(of: _email, matching: find.byType(EditableText)),
    );

Iterable<MethodCall> _autofillResets(WidgetTester tester) =>
    tester.testTextInput.log.where(
      (call) =>
          call.method == 'TextInput.finishAutofillContext' &&
          call.arguments == false,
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

Future<(_FakeSend, List<String>)> _pumpForgot(
  WidgetTester tester, {
  Future<String?> Function()? answer,
  VoidCallback? onBackToSignIn,
  String? initialEmail,
}) async {
  final send = _FakeSend(answer);
  final sent = <String>[];
  await pumpScreen(
    tester,
    AppForgotPasswordScreen(
      onSend: send.call,
      onSent: sent.add,
      onBackToSignIn: onBackToSignIn,
      initialEmail: initialEmail,
    ),
  );
  await tester.pumpAndSettle();
  return (send, sent);
}

Future<void> _fill(WidgetTester tester, [String email = 'ana@x.com']) async {
  await tester.enterText(_email, email);
  await tester.pump();
}

Future<void> _tapSubmit(WidgetTester tester) async {
  await tester.tap(_submitLabel);
  await tester.pumpAndSettle();
}

Future<void> _pressDone(WidgetTester tester) async {
  await tester.showKeyboard(_email);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

void main() {
  testWidgets('should call onSent after onSend returns null', (tester) async {
    final completer = Completer<String?>();
    final (send, sent) =
        await _pumpForgot(tester, answer: () => completer.future);
    await _fill(tester, '  ana@x.com ');

    await tester.tap(_submitLabel);
    await tester.pump();

    expect(send.calls, ['ana@x.com']);
    expect(sent, isEmpty);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();
    expect(sent, ['ana@x.com']);
    expect(_shakeTrigger(tester), isNull);
  });

  testWidgets('should submit when done is pressed on email', (tester) async {
    final (send, sent) = await _pumpForgot(tester);
    await _fill(tester);

    await _pressDone(tester);
    await tester.pumpAndSettle();

    expect(send.calls, ['ana@x.com']);
    expect(sent, ['ana@x.com']);
  });

  testWidgets('should prefill email when initialEmail is given',
      (tester) async {
    await _pumpForgot(tester, initialEmail: 'ana@x.com');

    expect(_editable(tester).controller.text, 'ana@x.com');
  });

  testWidgets('should not call onSend when email is invalid', (tester) async {
    final (send, sent) = await _pumpForgot(tester);
    await _fill(tester, 'ana.x.com');

    await _tapSubmit(tester);

    expect(send.calls, isEmpty);
    expect(sent, isEmpty);
    expect(find.text(_invalidEmail), findsOneWidget);
    expect(_editable(tester).focusNode.hasFocus, isTrue);
  });

  testWidgets('should not call onSend when email is empty', (tester) async {
    final (send, _) = await _pumpForgot(tester);

    await _tapSubmit(tester);

    expect(send.calls, isEmpty);
    expect(find.text(_required), findsOneWidget);
    expect(_editable(tester).focusNode.hasFocus, isTrue);
  });

  testWidgets('should clear field error as soon as the email becomes valid',
      (tester) async {
    await _pumpForgot(tester);
    await _fill(tester, 'ana');
    await _tapSubmit(tester);

    await _fill(tester, 'ana@x');
    await tester.pumpAndSettle();
    expect(find.text(_invalidEmail), findsOneWidget);

    await _fill(tester, 'ana@x.com');
    await tester.pumpAndSettle();
    expect(find.text(_invalidEmail), findsNothing);
  });

  testWidgets('should show error and not call onSent when send fails',
      (tester) async {
    final (_, sent) = await _pumpForgot(tester, answer: () async => _notFound);
    await _fill(tester);
    expect(_shakeTrigger(tester), isNull);
    tester.testTextInput.log.clear();

    await _tapSubmit(tester);

    expect(find.text(_notFound), findsOneWidget);
    expect(_autofillResets(tester), isNotEmpty);
    expect(_shakeTrigger(tester), isNotNull);
    expect(_editable(tester).controller.text, 'ana@x.com');
    expect(sent, isEmpty);
  });

  testWidgets('should show unexpected error and report when onSend throws',
      (tester) async {
    final (_, sent) =
        await _pumpForgot(tester, answer: () async => throw StateError('boom'));
    await _fill(tester);

    await tester.tap(_submitLabel);
    await tester.pump();

    expect(tester.takeException(), isA<StateError>());
    await tester.pumpAndSettle();
    expect(find.text(_unexpected), findsOneWidget);
    expect(sent, isEmpty);
  });

  testWidgets('should show unexpected error when the returned message is blank',
      (tester) async {
    final (_, sent) = await _pumpForgot(tester, answer: () async => '  ');
    await _fill(tester);

    await _tapSubmit(tester);

    expect(find.text(_unexpected), findsOneWidget);
    expect(sent, isEmpty);
  });

  testWidgets('should clear send error when the email changes', (tester) async {
    await _pumpForgot(tester, answer: () async => _notFound);
    await _fill(tester);
    await _tapSubmit(tester);

    await _fill(tester, 'bia@x.com');
    await tester.pumpAndSettle();

    expect(find.text(_notFound), findsNothing);
  });

  testWidgets('should call onSend once when submitted twice while busy',
      (tester) async {
    final completer = Completer<String?>();
    final (send, sent) =
        await _pumpForgot(tester, answer: () => completer.future);
    await _fill(tester);

    await tester.tap(_submitLabel);
    await tester.pump();
    await tester.tap(_submitLabel, warnIfMissed: false);
    await tester.pump();
    await _pressDone(tester);

    expect(send.calls, hasLength(1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();
    expect(sent, hasLength(1));
  });

  testWidgets('should call onBackToSignIn when back is tapped', (tester) async {
    var back = 0;
    await _pumpForgot(tester, onBackToSignIn: () => back++);

    await tester.tap(find.byTooltip(_backLink));
    await tester.pumpAndSettle();

    expect(back, 1);
  });

  testWidgets('should call onBackToSignIn when back link is tapped',
      (tester) async {
    var back = 0;
    await _pumpForgot(tester, onBackToSignIn: () => back++);

    await tester.tap(find.text(_backLink));
    await tester.pumpAndSettle();

    expect(back, 1);
  });

  testWidgets('should hide back link when onBackToSignIn is null',
      (tester) async {
    await _pumpForgot(tester);

    expect(find.text(_backLink), findsNothing);
    expect(find.byTooltip(_backLink), findsOneWidget);
    expect(find.byType(AppButton), findsOneWidget);
  });

  testWidgets('should render with both palettes at 2.0 text scale',
      (tester) async {
    Widget build() => AppForgotPasswordScreen(
          onSend: _FakeSend().call,
          onSent: (_) {},
          onBackToSignIn: () {},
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
      AppForgotPasswordScreen(
        onSend: _FakeSend().call,
        onSent: (_) {},
        onBackToSignIn: () {},
      ),
      reduceMotion: true,
    );
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('should use custom texts when given', (tester) async {
    await pumpScreen(
      tester,
      AppForgotPasswordScreen(
        onSend: _FakeSend().call,
        onSent: (_) {},
        texts: const AppForgotPasswordTexts(
          title: 'Nova senha do Fuel',
          submit: 'Mandar',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nova senha do Fuel'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Mandar'), findsOneWidget);
  });

  testWidgets('should show header and footer', (tester) async {
    await pumpScreen(
      tester,
      AppForgotPasswordScreen(
        onSend: _FakeSend().call,
        onSent: (_) {},
        header: const Text('Topo do app'),
        footer: const Text('Rodapé do app'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Topo do app'), findsOneWidget);
    expect(find.text('Rodapé do app'), findsOneWidget);
  });
}
