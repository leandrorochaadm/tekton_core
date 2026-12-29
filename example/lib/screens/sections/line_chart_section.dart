import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart';

import '../../data/mock_weight.dart';
import 'demo_section.dart';

/// The line chart of the gallery: the weight of a fictional person over 7 or 30 days.
class LineChartSection extends StatefulWidget {
  const LineChartSection({super.key});

  @override
  State<LineChartSection> createState() => _LineChartSectionState();
}

class _LineChartSectionState extends State<LineChartSection> {
  WeightRange _range = WeightRange.month;
  int? _touched;

  void _pick(WeightRange range) {
    if (range == _range) return;
    setState(() {
      _range = range;
      _touched = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = MockWeight.entries(_range);
    final touched = _touched;
    return DemoSection(
      id: 'line-chart',
      title: 'Linha',
      description: 'Mostra a tendência no tempo. A linha se desenha e o último ponto pulsa; arraste para ver cada dia.',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoicePicker<WeightRange>(
            options: WeightRange.values,
            selected: _range,
            labelOf: (range) => range.label,
            onChanged: _pick,
          ),
          const SizedBox(height: AppSpacing.s12),
          TouchedLabel(
            text:
                touched == null ? null : 'Dia ${entries[touched].label}: ${MockWeight.format(entries[touched].value)}',
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Peso por dia', style: context.text.titleSmall),
          const SizedBox(height: AppSpacing.s8),
          // A new chart per period: it draws itself again and drops the point touched in the other one.
          AppLineChart(
            key: ValueKey(_range),
            entries: entries,
            valueFormat: MockWeight.format,
            axisFormat: MockWeight.formatAxis,
            // A weight around 80 kg would look flat from zero: the axis spans only the readings and says so.
            startAtZero: false,
            semanticLabel: 'Peso por dia',
            onSelected: (index) => setState(() => _touched = index),
          ),
        ],
      ),
    );
  }
}
