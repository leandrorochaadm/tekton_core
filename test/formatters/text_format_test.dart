import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

void main() {
  test('should format price with a non-breaking space after R\$', () {
    expect(formatPrice(4990), 'R\$ 49,90');
    expect(formatPrice(123456789), 'R\$ 1.234.567,89');
    expect(formatPrice(-790), '-R\$ 7,90');
  });

  test('should keep words together', () {
    expect(keepTogether('30 min'), '30 min');
  });

  test('keeps text without spaces unchanged', () {
    expect(keepTogether('abc'), 'abc');
    expect(keepTogether(''), '');
  });
}
