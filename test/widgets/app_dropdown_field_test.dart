import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../components/component_test_utils.dart';
import '../motion/motion_test_utils.dart' show expectSettledAtOnce, recordHaptics;

void main() {
  const items = [
    DropdownMenuItem(value: 'a', child: Text('Opcao A')),
    DropdownMenuItem(value: 'b', child: Text('Opcao B')),
  ];

  Widget field({
    ValueChanged<String?>? onChanged,
    Key? key,
    String? initialValue,
    FormFieldValidator<String>? validator,
  }) =>
      AppDropdownField<String>(
        key: key,
        items: items,
        onChanged: onChanged,
        initialValue: initialValue,
        validator: validator,
        decoration: const InputDecoration(labelText: 'Tipo'),
      );

  testWidgets('plays the selection haptic and reports the choice', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    String? chosen;
    await pumpComponent(tester, field(onChanged: (v) => chosen = v));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Opcao B').last);
    await tester.pumpAndSettle();
    expect(chosen, 'b');
    expect(haptics, contains('HapticFeedbackType.selectionClick'));
  });

  testWidgets('uses the same text style as AppTextField (bodyLarge)', (
    tester,
  ) async {
    await pumpComponent(tester, field(initialValue: 'a'));
    final inner = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    final bodyLarge = Theme.of(
      tester.element(find.byType(DropdownButtonFormField<String>)),
    ).textTheme.bodyLarge;

    expect(inner.style, bodyLarge);
  });

  testWidgets('stays disabled when onChanged is null', (tester) async {
    final haptics = recordHaptics(tester);
    await pumpComponent(tester, field());
    final inner = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(inner.onChanged, isNull);
    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    expect(
      decorator.decoration.fillColor,
      Theme.of(tester.element(find.byType(InputDecorator))).colorScheme.surfaceContainerHighest,
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Opcao A'), findsNothing);
    expect(haptics, isEmpty);
  });

  testWidgets('exposes the inner DropdownButtonFormField', (tester) async {
    const key = Key('dropdown');
    await pumpComponent(tester, field(key: key, onChanged: (_) {}));
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(key),
        matching: find.byType(DropdownButtonFormField<String>),
      ),
      findsOneWidget,
    );
  });

  testWidgets('uses the filled AppTextField decoration', (tester) async {
    await pumpComponent(tester, field(onChanged: (_) {}));
    final decoration = tester.widget<InputDecorator>(find.byType(InputDecorator)).decoration;
    expect(decoration.filled, isTrue);
    expect(decoration.floatingLabelBehavior, FloatingLabelBehavior.always);
    expect(decoration.labelText, 'Tipo');
  });

  testWidgets('does not animate the press with reduce motion', (tester) async {
    await pumpComponent(tester, field(onChanged: (_) {}), reduceMotion: true);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(DropdownButtonFormField<String>)),
    );
    await expectSettledAtOnce(tester);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('forwards initialValue and validator', (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpComponent(
      tester,
      Form(
        key: formKey,
        child: field(
          onChanged: (_) {},
          initialValue: 'a',
          validator: (_) => 'Escolha uma opção',
        ),
      ),
    );
    expect(find.text('Opcao A'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Escolha uma opção'), findsOneWidget);
  });
}
