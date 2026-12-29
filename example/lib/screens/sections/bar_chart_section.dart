import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart';

import '../../data/mock_spending.dart';
import 'demo_section.dart';

/// How many months the bar chart shows.
enum _Period {
  six('6 meses'),
  twelve('12 meses');

  const _Period(this.label);

  final String label;

  List<AppChartEntry> get entries => switch (this) {
        six => MockSpending.lastSixMonths,
        twelve => MockSpending.lastTwelveMonths,
      };
}

/// The bar chart of the gallery: the monthly spending of a fictional household.
class BarChartSection extends StatefulWidget {
  const BarChartSection({super.key});

  @override
  State<BarChartSection> createState() => _BarChartSectionState();
}

class _BarChartSectionState extends State<BarChartSection> {
  _Period _period = _Period.six;
  int? _touched;

  static String _price(num cents) => formatPrice(cents.round());

  void _changePeriod(_Period period) {
    if (period == _period) return;
    setState(() {
      _period = period;
      // The touched month belongs to the old period.
      _touched = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = _period.entries;
    final touched = _touched;
    return DemoSection(
      id: 'bar-chart',
      title: 'Barras',
      description: 'Compara poucos períodos. As barras crescem em cascata; toque e arraste para ver cada mês.',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoicePicker<_Period>(
            options: _Period.values,
            selected: _period,
            labelOf: (period) => period.label,
            onChanged: _changePeriod,
          ),
          const SizedBox(height: AppSpacing.s12),
          TouchedLabel(
            text: touched == null ? null : 'Você tocou em ${entries[touched].label}: ${_price(entries[touched].value)}',
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gasto por mês', style: context.text.titleSmall),
          const SizedBox(height: AppSpacing.s8),
          AppBarChart(
            // A new chart per period: the chart keeps its selection by position, which would be another month.
            key: ValueKey(_period),
            entries: entries,
            valueFormat: _price,
            axisFormat: MockSpending.compactPrice,
            highlightIndex: entries.length - 1,
            onSelected: (index) => setState(() => _touched = index),
            semanticLabel: 'Gasto por mês',
          ),
        ],
      ),
    );
  }
}
