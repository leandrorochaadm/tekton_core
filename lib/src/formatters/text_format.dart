/// Non-breaking space: a value and its unit never end up on different lines ("R$ / 7,90").
const nbsp = ' ';

/// Replaces every space with [nbsp]: "4 fatias", "30 min", "Pedido 1043".
String keepTogether(String text) => text.replaceAll(' ', nbsp);

/// Formats cents as Brazilian reais: 4990 -> "R$ 49,90", with a non-breaking space after "R$".
String formatPrice(int cents) {
  final sign = cents < 0 ? '-' : '';
  final abs = cents.abs();
  final reais = abs ~/ 100;
  final rest = (abs % 100).toString().padLeft(2, '0');
  final grouped = reais
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  return '${sign}R\$$nbsp$grouped,$rest';
}
