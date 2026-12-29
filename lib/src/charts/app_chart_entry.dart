import 'package:flutter/foundation.dart';

/// One item of a chart: a label ("ago", "Mercado") and its value.
@immutable
class AppChartEntry {
  const AppChartEntry({required this.label, required this.value});

  /// Short text shown on the axis, in the tooltip and read by screen readers.
  final String label;

  /// The value; not finite values (NaN, infinity) are drawn as zero.
  final double value;

  /// [value] with NaN and infinity replaced by zero.
  double get safeValue => value.isFinite ? value : 0;

  @override
  bool operator ==(Object other) => other is AppChartEntry && other.label == label && other.value == value;

  @override
  int get hashCode => Object.hash(label, value);

  @override
  String toString() => 'AppChartEntry($label, $value)';
}

/// Turns a chart value into display text. Defaults to `formatNumber` ("1.234,5"); reais from a value in cents:
/// `(v) => formatPrice(v.round())`.
typedef AppChartFormat = String Function(num value);

/// Screen texts of the charts, in pt-BR; the app passes its own to change them.
@immutable
class AppChartTexts {
  const AppChartTexts({
    this.empty = 'Sem dados para mostrar',
    this.total = 'Total',
    this.highest = 'Maior valor',
    this.items = 'itens',
    this.item = 'item',
    this.axisNotFromZero = 'O eixo não começa no zero.',
  });

  /// Shown instead of the chart when there is nothing to draw.
  final String empty;

  /// Label under the total, at the center of a donut.
  final String total;

  /// Read by screen readers before the highest value.
  final String highest;

  /// Plural and singular of the item count read by screen readers.
  final String items, item;

  /// Shown under a line chart whose axis does not start at zero (`startAtZero: false`), so the slope is not
  /// read as bigger than it is.
  final String axisNotFromZero;

  /// Screen reader summary: "Gasto por mês. 3 itens. Maior valor: ago, 4.120".
  String summary(String? title, List<AppChartEntry> entries, AppChartFormat format) {
    final parts = <String>[
      if (title != null && title.isNotEmpty) title,
      '${entries.length} ${entries.length == 1 ? item : items}',
    ];
    if (entries.isNotEmpty) {
      final top = entries.reduce((a, b) => b.safeValue > a.safeValue ? b : a);
      parts.add('$highest: ${top.label}, ${format(top.safeValue)}');
    }
    return parts.join('. ');
  }
}
