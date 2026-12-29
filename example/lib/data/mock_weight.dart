import 'package:tekton_core/tekton_core.dart';

/// The periods of the fictional health app.
enum WeightRange {
  week('7 dias', 7),
  month('30 dias', 30);

  const WeightRange(this.label, this.days);

  /// Name shown in the period picker.
  final String label;
  final int days;
}

/// Body weight of a fictional person through November, one reading a day.
abstract final class MockWeight {
  static const List<double> _kilos = [
    82.4, 82.3, 82.5, 82.2, 82.0, 82.1, 81.9, 81.7, 81.8, 81.6, //
    81.7, 81.4, 81.2, 81.3, 81.1, 80.9, 81.0, 80.8, 80.9, 80.6,
    80.5, 80.7, 80.4, 80.3, 80.4, 80.1, 80.0, 80.2, 79.9, 79.8,
  ];

  /// Real weights in kg, oldest first: the last [WeightRange.days] readings.
  static List<AppChartEntry> entries(WeightRange range) => [
        for (var i = _kilos.length - range.days; i < _kilos.length; i++)
          AppChartEntry(label: '${i + 1}/11', value: _kilos[i]),
      ];

  /// A weight in kg with at most one decimal: 82.4 -> "82,4 kg".
  static String format(num kilos) => keepTogether('${formatNumber(double.parse(kilos.toStringAsFixed(1)))} kg');

  /// Axis labels, always with exactly one decimal so they line up: 80 -> "80,0 kg".
  static String formatAxis(num kilos) => keepTogether('${kilos.toStringAsFixed(1).replaceAll('.', ',')} kg');
}
