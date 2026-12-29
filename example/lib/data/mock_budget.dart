import 'package:tekton_core/tekton_core.dart';

/// Months of the fictional budget.
enum BudgetMonth {
  october('Outubro'),
  november('Novembro');

  const BudgetMonth(this.label);

  /// Name shown in the month picker.
  final String label;
}

/// Fictional monthly budget of one person, by category, in cents.
abstract final class MockBudget {
  /// R$ 5.000,00 in total.
  static const List<AppChartEntry> october = [
    AppChartEntry(label: 'Moradia', value: 220000),
    AppChartEntry(label: 'Mercado', value: 125000),
    AppChartEntry(label: 'Transporte', value: 60000),
    AppChartEntry(label: 'Outros', value: 95000),
  ];

  /// R$ 5.500,00 in total: same rent, more groceries and other spending, less transport.
  static const List<AppChartEntry> november = [
    AppChartEntry(label: 'Moradia', value: 220000),
    AppChartEntry(label: 'Mercado', value: 154000),
    AppChartEntry(label: 'Transporte', value: 49500),
    AppChartEntry(label: 'Outros', value: 126500),
  ];

  static List<AppChartEntry> of(BudgetMonth month) => switch (month) {
        BudgetMonth.october => october,
        BudgetMonth.november => november,
      };

  /// Whole percentage of the total taken by the entry at [index]; zero when the total is zero.
  static int percentOf(List<AppChartEntry> entries, int index) {
    final total = entries.fold(0.0, (sum, entry) => sum + entry.safeValue);
    return total > 0 ? (entries[index].safeValue / total * 100).round() : 0;
  }
}
