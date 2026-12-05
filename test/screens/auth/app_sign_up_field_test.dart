import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

const _errors = AppAuthFieldErrorTexts();
const _required = 'Preencha este campo.';
const _invalid = 'CPF inválido.';

void main() {
  test('should require a value when the field is required and blank', () {
    const field = AppSignUpField<String>(key: 'cpf', label: 'CPF');

    expect(field.messageFor('', _errors), _required);
    expect(field.messageFor('   ', _errors), _required);
  });

  test('should accept empty optional field without calling validator', () {
    var calls = 0;
    final field = AppSignUpField<String>(
      key: 'cpf',
      label: 'CPF',
      isRequired: false,
      validator: (_) {
        calls++;
        return _invalid;
      },
    );

    expect(field.messageFor('  ', _errors), isNull);
    expect(calls, 0);
  });

  test('should return the validator message as is', () {
    final field = AppSignUpField<String>(
      key: 'cpf',
      label: 'CPF',
      validator: (_) => _invalid,
    );

    expect(field.messageFor('111', _errors), _invalid);
  });

  test('should give the validator the trimmed value', () {
    final values = <String>[];
    final field = AppSignUpField<String>(
      key: 'cpf',
      label: 'CPF',
      validator: (value) {
        values.add(value);
        return null;
      },
    );

    expect(field.messageFor('  111 ', _errors), isNull);
    expect(values, ['111']);
  });

  test('should accept a filled field without validator', () {
    const field = AppSignUpField<String>(key: 'cpf', label: 'CPF');

    expect(field.messageFor('111', _errors), isNull);
  });
}
