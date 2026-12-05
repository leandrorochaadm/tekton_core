import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screen_test_utils.dart';

const _resend = 'Reenviar e-mail';
const _openEmail = 'Abrir e-mail';
const _backLink = 'Voltar para o login';
const _resent = 'E-mail reenviado.';
const _tooMany = 'Muitas tentativas.';
const _unexpected = 'Não foi possível reenviar. Tente de novo.';

class _FakeResend {
  _FakeResend([this.answer]);

  Future<String?> Function()? answer;
  int calls = 0;

  Future<String?> call() {
    calls++;
    return answer?.call() ?? Future<String?>.value();
  }
}

Finder _button(String label) => find.widgetWithText(AppButton, label);

TextButton _textButton(WidgetTester tester, String label) =>
    tester.widget<TextButton>(
      find.descendant(of: _button(label), matching: find.byType(TextButton)),
    );

Future<_FakeResend> _pumpCheck(
  WidgetTester tester, {
  Future<String?> Function()? answer,
  Duration cooldown = const Duration(seconds: 60),
  bool startCooldownOnOpen = true,
}) async {
  final resend = _FakeResend(answer);
  await pumpScreen(
    tester,
    AppCheckEmailScreen(
      email: 'ana@x.com',
      onBackToSignIn: () {},
      onResend: resend.call,
      resendCooldown: cooldown,
      startCooldownOnOpen: startCooldownOnOpen,
    ),
  );
  await tester.pump();
  return resend;
}

Future<void> _seconds(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

/// Taps the resend label and lets the answer and the animations finish, without reaching a tick of
/// a restarted cooldown.
Future<void> _tapResend(WidgetTester tester) async {
  await tester.tap(find.text(_resend));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  // Ends the cross-fade of the label.
  await tester.pump();
}

Future<void> _closeToast(WidgetTester tester) async {
  hideAppToast();
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('should start cooldown on open', (tester) async {
    await _pumpCheck(tester);

    expect(
      find.text(
        'Enviamos um link para ana@x.com. Abra o e-mail e siga as instruções.',
      ),
      findsOneWidget,
    );
    expect(find.text('Reenviar em 60 s'), findsOneWidget);
    expect(_textButton(tester, 'Reenviar em 60 s').onPressed, isNull);
  });

  testWidgets('should count down every second', (tester) async {
    await _pumpCheck(tester);

    await _seconds(tester, 1);

    expect(find.text('Reenviar em 59 s'), findsOneWidget);
  });

  testWidgets('should round remaining seconds up and never show zero',
      (tester) async {
    await _pumpCheck(tester, cooldown: const Duration(milliseconds: 59200));
    expect(find.text('Reenviar em 60 s'), findsOneWidget);

    for (var i = 0; i < 59; i++) {
      await _seconds(tester, 1);
      expect(find.text('Reenviar em 0 s'), findsNothing);
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Reenviar em 1 s'), findsOneWidget);

    await _seconds(tester, 1);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('Reenviar em 0 s'), findsNothing);
    expect(find.text(_resend), findsOneWidget);
  });

  testWidgets('should show one second when less than a second remains',
      (tester) async {
    await _pumpCheck(tester, cooldown: const Duration(milliseconds: 400));

    expect(find.text('Reenviar em 1 s'), findsOneWidget);
    await _seconds(tester, 1);
  });

  testWidgets('should enable resend at once when startCooldownOnOpen is false',
      (tester) async {
    await _pumpCheck(tester, startCooldownOnOpen: false);

    expect(_textButton(tester, _resend).onPressed, isNotNull);
  });

  testWidgets('should use tabular figures in the resend label', (tester) async {
    await _pumpCheck(tester, startCooldownOnOpen: false);

    final style = _textButton(tester, _resend).style!.textStyle!.resolve({})!;

    expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  testWidgets('should enable resend when cooldown ends', (tester) async {
    await _pumpCheck(tester);

    await _seconds(tester, 60);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(find.text(_resend), findsOneWidget);
    expect(_textButton(tester, _resend).onPressed, isNotNull);
  });

  testWidgets('should show toast and restart cooldown after resend',
      (tester) async {
    final resend = await _pumpCheck(tester, startCooldownOnOpen: false);

    await _tapResend(tester);

    expect(resend.calls, 1);
    expect(find.text(_resent), findsOneWidget);
    expect(find.text('Reenviar em 60 s'), findsOneWidget);
    await _closeToast(tester);
  });

  testWidgets('should call onResend once when tapped twice while busy',
      (tester) async {
    final completer = Completer<String?>();
    final resend = await _pumpCheck(
      tester,
      answer: () => completer.future,
      startCooldownOnOpen: false,
    );

    await tester.tap(find.text(_resend));
    await tester.pump();
    await tester.tap(find.text(_resend), warnIfMissed: false);
    await tester.pump();

    expect(resend.calls, 1);
    expect(_textButton(tester, _resend).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pump();
    await _closeToast(tester);
  });

  testWidgets('should show error and keep resend enabled when resend fails',
      (tester) async {
    await _pumpCheck(
      tester,
      answer: () async => _tooMany,
      startCooldownOnOpen: false,
    );

    await _tapResend(tester);

    expect(find.text(_tooMany), findsOneWidget);
    expect(find.textContaining('Reenviar em'), findsNothing);
    expect(_textButton(tester, _resend).onPressed, isNotNull);
    expect(tester.widget<AppButton>(_button(_resend)).errorTrigger, isNotNull);
  });

  testWidgets('should show unexpected error and report when onResend throws',
      (tester) async {
    await _pumpCheck(
      tester,
      answer: () async => throw StateError('boom'),
      startCooldownOnOpen: false,
    );

    await tester.tap(find.text(_resend));
    await tester.pump();
    expect(tester.takeException(), isA<StateError>());
    await tester.pumpAndSettle();

    expect(find.text(_unexpected), findsOneWidget);
    expect(_textButton(tester, _resend).onPressed, isNotNull);
  });

  testWidgets('should show unexpected error when the returned message is blank',
      (tester) async {
    await _pumpCheck(
      tester,
      answer: () async => '  ',
      startCooldownOnOpen: false,
    );

    await _tapResend(tester);

    expect(find.text(_unexpected), findsOneWidget);
  });

  testWidgets('should clear error when resend succeeds', (tester) async {
    final resend = await _pumpCheck(
      tester,
      answer: () async => _tooMany,
      startCooldownOnOpen: false,
    );
    await _tapResend(tester);
    resend.answer = null;

    await _tapResend(tester);

    expect(find.text(_tooMany), findsNothing);
    expect(find.text(_resent), findsOneWidget);
    await _closeToast(tester);
  });

  testWidgets('should hide resend and open email when callbacks are null',
      (tester) async {
    await pumpScreen(
      tester,
      AppCheckEmailScreen(email: 'ana@x.com', onBackToSignIn: () {}),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppButton), findsOneWidget);
    expect(_button(_backLink), findsOneWidget);
  });

  testWidgets('should call onOpenEmailApp when open email is tapped',
      (tester) async {
    var opened = 0;
    await pumpScreen(
      tester,
      AppCheckEmailScreen(
        email: 'ana@x.com',
        onBackToSignIn: () {},
        onOpenEmailApp: () => opened++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(_openEmail));
    await tester.pumpAndSettle();

    expect(opened, 1);
  });

  testWidgets('should call onBackToSignIn when back link is tapped',
      (tester) async {
    var back = 0;
    await pumpScreen(
      tester,
      AppCheckEmailScreen(email: 'ana@x.com', onBackToSignIn: () => back++),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(_backLink));
    await tester.pumpAndSettle();

    expect(back, 1);
  });

  testWidgets('should show mail icon by default and illustration when given',
      (tester) async {
    await pumpScreen(
      tester,
      AppCheckEmailScreen(email: 'ana@x.com', onBackToSignIn: () {}),
    );
    await tester.pumpAndSettle();

    final tile = tester.widget<AppIconTile>(find.byType(AppIconTile));
    expect(tile.icon, AppIcons.mail.regular);
    expect(tile.tone, AppTone.info);

    await pumpScreen(
      tester,
      AppCheckEmailScreen(
        email: 'ana@x.com',
        onBackToSignIn: () {},
        illustration: const Text('Imagem do app'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppIconTile), findsNothing);
    expect(find.text('Imagem do app'), findsOneWidget);
  });

  testWidgets('should cancel timer on dispose', (tester) async {
    await _pumpCheck(tester);
    await _seconds(tester, 2);

    await tester.pumpWidget(const SizedBox());
    await _seconds(tester, 61);

    expect(tester.takeException(), isNull);
  });

  testWidgets('should render with both palettes at 2.0 text scale',
      (tester) async {
    Widget build() => AppCheckEmailScreen(
          email: 'ana@x.com',
          onBackToSignIn: () {},
          onResend: _FakeResend().call,
          onOpenEmailApp: () {},
          startCooldownOnOpen: false,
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
      AppCheckEmailScreen(
        email: 'ana@x.com',
        onBackToSignIn: () {},
        onResend: _FakeResend().call,
      ),
      reduceMotion: true,
    );
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('should use custom texts when given', (tester) async {
    await pumpScreen(
      tester,
      AppCheckEmailScreen(
        email: 'ana@x.com',
        onBackToSignIn: () {},
        onResend: _FakeResend().call,
        texts: AppCheckEmailTexts(
          title: 'Veja sua caixa',
          resendIn: (s) => 'Aguarde $s s',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Veja sua caixa'), findsOneWidget);
    expect(find.text('Aguarde 60 s'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('should show header and footer', (tester) async {
    await pumpScreen(
      tester,
      AppCheckEmailScreen(
        email: 'ana@x.com',
        onBackToSignIn: () {},
        header: const Text('Topo do app'),
        footer: const Text('Rodapé do app'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Topo do app'), findsOneWidget);
    expect(find.text('Rodapé do app'), findsOneWidget);
  });
}
