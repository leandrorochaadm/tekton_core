import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../motion/motion_test_utils.dart';

void main() {
  Future<void> pumpField(WidgetTester tester, Widget field) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: field)));
  }

  TextField textField(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField));

  Iterable<MethodCall> finishCalls(WidgetTester tester) =>
      tester.testTextInput.log.where((c) => c.method == 'TextInput.finishAutofillContext');

  group('AppPasswordField', () {
    testWidgets('should start hidden with the password setup', (tester) async {
      await pumpField(tester, const AppPasswordField());

      final field = textField(tester);
      expect(field.obscureText, isTrue);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.textCapitalization, TextCapitalization.none);
      expect(field.autofillHints, [AutofillHints.password]);
      expect(find.text('Senha'), findsOneWidget);
      expect(find.byTooltip('Mostrar senha'), findsOneWidget);
    });

    testWidgets('should toggle visibility and reset autofill on every eye tap', (tester) async {
      await pumpField(tester, const AppPasswordField());

      await tester.tap(find.byTooltip('Mostrar senha'));
      await tester.pump();

      expect(textField(tester).obscureText, isFalse);
      expect(find.byTooltip('Esconder senha'), findsOneWidget);
      expect(finishCalls(tester).map((c) => c.arguments), [false]);

      await tester.tap(find.byTooltip('Esconder senha'));
      await tester.pump();

      expect(textField(tester).obscureText, isTrue);
      expect(finishCalls(tester).map((c) => c.arguments), [false, false]);
    });

    testWidgets('should swap the eye icon from AppIcons on every tap', (tester) async {
      await pumpField(tester, const AppPasswordField());

      expect(find.byIcon(AppIcons.eye.regular), findsOneWidget);
      expect(find.byIcon(AppIcons.eyeOff.regular), findsNothing);

      await tester.tap(find.byTooltip('Mostrar senha'));
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.eyeOff.regular), findsOneWidget);
      expect(find.byIcon(AppIcons.eye.regular), findsNothing);

      await tester.tap(find.byTooltip('Esconder senha'));
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.eye.regular), findsOneWidget);
    });

    testWidgets('should morph the eye and tick once per tap', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpField(tester, const AppPasswordField());

      await tester.tap(find.byTooltip('Mostrar senha'));
      await tester.pump();

      expect(find.byType(IconSwap), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      expect(haptics, ['HapticFeedbackType.selectionClick']);
      await tester.pumpAndSettle();
    });

    testWidgets('should shake and vibrate when the error appears', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      await pumpField(tester, const AppPasswordField());

      await pumpField(tester, const AppPasswordField(errorText: 'Senha curta'));

      expect(tester.hasRunningAnimations, isTrue);
      expect(haptics, ['HapticFeedbackType.heavyImpact']);
      await tester.pumpAndSettle();
    });

    testWidgets('should use the given label, error and autofill hints', (tester) async {
      await pumpField(
        tester,
        const AppPasswordField(
          labelText: 'Nova senha',
          errorText: 'Senha muito curta',
          autofillHints: [AutofillHints.newPassword],
        ),
      );

      expect(find.text('Nova senha'), findsOneWidget);
      expect(find.text('Senha muito curta'), findsOneWidget);
      expect(textField(tester).autofillHints, [AutofillHints.newPassword]);
    });

    testWidgets('should report changes and submit', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? changed;
      String? submitted;

      await pumpField(
        tester,
        AppPasswordField(
          controller: controller,
          onChanged: (v) => changed = v,
          onSubmitted: (v) => submitted = v,
        ),
      );

      await tester.enterText(find.byType(TextField), 'secret');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(controller.text, 'secret');
      expect(changed, 'secret');
      expect(submitted, 'secret');
    });

    testWidgets('should disable the field and the eye when not enabled', (tester) async {
      await pumpField(tester, const AppPasswordField(enabled: false));

      expect(textField(tester).enabled, isFalse);
      final eye = tester.widget<IconButton>(find.byType(IconButton));
      expect(eye.onPressed, isNull);
    });

    testWidgets('should drop its own controller when one comes from outside', (tester) async {
      final controller = TextEditingController(text: 'outside');
      addTearDown(controller.dispose);

      await pumpField(tester, const AppPasswordField());
      await pumpField(tester, AppPasswordField(controller: controller));

      expect(find.text('outside'), findsOneWidget);
    });

    testWidgets('should wrap the eye in PressScale and still toggle', (tester) async {
      await pumpField(tester, const AppPasswordField());

      expect(
        find.ancestor(of: find.byType(IconButton), matching: find.byType(PressScale)),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Mostrar senha'));
      await tester.pump();

      expect(textField(tester).obscureText, isFalse);
    });

    testWidgets('should put the toggle key on the eye button', (tester) async {
      const key = Key('eye');
      await pumpField(tester, const AppPasswordField(toggleKey: key));

      await tester.tap(find.byKey(key));
      await tester.pump();

      expect(textField(tester).obscureText, isFalse);
    });
  });

  testWidgets('should glow while the password field is focused', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpField(tester, AppPasswordField(focusNode: focus));
    double alpha() {
      final box = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(AppPasswordField),
          matching: find.byType(AnimatedContainer),
        ),
      );
      return (box.decoration! as BoxDecoration).boxShadow!.first.color.a;
    }

    expect(alpha(), 0);
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(alpha(), closeTo(AppOpacity.focusGlow, 0.01));
  });
}
