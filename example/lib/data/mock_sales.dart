import 'package:tekton_core/tekton_core.dart';

/// Periods of the fictional store ranking.
enum SalesPeriod {
  week('Esta semana', 'Mais vendidos da semana'),
  month('Este mês', 'Mais vendidos do mês');

  const SalesPeriod(this.label, this.heading);

  /// Name shown in the period picker.
  final String label;

  /// Title of the ranking of this period.
  final String heading;
}

/// Units sold by a fictional grocery store. Both periods list the same products in the store's catalog order
/// (not sorted by sales), and the month always includes the week.
abstract final class MockSales {
  static final List<AppChartEntry> week = [
    AppChartEntry(label: 'Café torrado em grãos ${keepTogether('1 kg')}', value: 186),
    AppChartEntry(label: 'Pão de queijo congelado ${keepTogether('400 g')}', value: 318),
    AppChartEntry(label: 'Leite integral longa vida ${keepTogether('1 L')}', value: 301),
    AppChartEntry(label: 'Arroz integral agulhinha ${keepTogether('5 kg')}', value: 64),
    AppChartEntry(label: 'Azeite de oliva extra virgem ${keepTogether('500 ml')}', value: 42),
    AppChartEntry(label: 'Doce de leite artesanal ${keepTogether('350 g')}', value: 143),
    AppChartEntry(label: 'Queijo minas meia cura ${keepTogether('500 g')}', value: 131),
    AppChartEntry(label: 'Mel de flores silvestres ${keepTogether('280 g')}', value: 23),
  ];

  static final List<AppChartEntry> month = [
    AppChartEntry(label: 'Café torrado em grãos ${keepTogether('1 kg')}', value: 742),
    AppChartEntry(label: 'Pão de queijo congelado ${keepTogether('400 g')}', value: 968),
    AppChartEntry(label: 'Leite integral longa vida ${keepTogether('1 L')}', value: 1240),
    AppChartEntry(label: 'Arroz integral agulhinha ${keepTogether('5 kg')}', value: 305),
    AppChartEntry(label: 'Azeite de oliva extra virgem ${keepTogether('500 ml')}', value: 198),
    AppChartEntry(label: 'Doce de leite artesanal ${keepTogether('350 g')}', value: 407),
    AppChartEntry(label: 'Queijo minas meia cura ${keepTogether('500 g')}', value: 564),
    AppChartEntry(label: 'Mel de flores silvestres ${keepTogether('280 g')}', value: 96),
  ];

  static List<AppChartEntry> entriesOf(SalesPeriod period) => switch (period) {
        SalesPeriod.week => week,
        SalesPeriod.month => month,
      };

  /// "1.240 un.", never broken between the number and the unit.
  static String formatUnits(num value) => keepTogether('${formatNumber(value)} un.');
}
