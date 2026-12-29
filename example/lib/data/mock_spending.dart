import 'package:tekton_core/tekton_core.dart';

/// Fictional monthly spending of a household, in cents. The last month is the current one.
abstract final class MockSpending {
  /// November to October; December and January carry the holidays and the yearly bills.
  static const List<AppChartEntry> lastTwelveMonths = [
    AppChartEntry(label: 'nov', value: 438000),
    AppChartEntry(label: 'dez', value: 612000),
    AppChartEntry(label: 'jan', value: 574500),
    AppChartEntry(label: 'fev', value: 396000),
    AppChartEntry(label: 'mar', value: 421550),
    AppChartEntry(label: 'abr', value: 408000),
    AppChartEntry(label: 'mai', value: 455000),
    AppChartEntry(label: 'jun', value: 389900),
    AppChartEntry(label: 'jul', value: 512000),
    AppChartEntry(label: 'ago', value: 412000),
    AppChartEntry(label: 'set', value: 367500),
    AppChartEntry(label: 'out', value: 448075),
  ];

  /// The end of [lastTwelveMonths].
  static final List<AppChartEntry> lastSixMonths = List.unmodifiable(lastTwelveMonths.skip(6));

  /// Short reais for the axis, from cents: 0 -> "R$ 0", 50000 -> "R$ 500", 120000 -> "R$ 1,2 mil".
  static String compactPrice(num cents) {
    final reais = cents / 100;
    final text = reais.abs() < 1000
        ? 'R\$ ${formatNumber(reais.round())}'
        : 'R\$ ${formatNumber((reais / 100).round() / 10)} mil';
    return keepTogether(text);
  }
}
