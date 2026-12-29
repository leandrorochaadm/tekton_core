import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart';

import '../../data/mock_budget.dart';
import 'demo_section.dart';

/// The donut chart of the gallery: a monthly budget split by category, for two months.
class DonutChartSection extends StatefulWidget {
  const DonutChartSection({super.key});

  @override
  State<DonutChartSection> createState() => _DonutChartSectionState();
}

class _DonutChartSectionState extends State<DonutChartSection> {
  BudgetMonth _month = BudgetMonth.october;
  int? _touched;

  static String _money(num cents) => formatPrice(cents.round());

  @override
  Widget build(BuildContext context) {
    final entries = MockBudget.of(_month);
    final touched = _touched;
    return DemoSection(
      id: 'donut-chart',
      title: 'Rosca',
      description: 'Mostra partes de um todo, com até 4 fatias. Toque numa fatia ou na legenda para ver o valor '
          'no centro.',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoicePicker<BudgetMonth>(
            options: BudgetMonth.values,
            selected: _month,
            labelOf: (month) => month.label,
            onChanged: (month) => setState(() => _month = month),
          ),
          const SizedBox(height: AppSpacing.s8),
          TouchedLabel(
            text: touched == null
                ? null
                : '${entries[touched].label}: ${_money(entries[touched].value)} '
                    '(${MockBudget.percentOf(entries, touched)}%)',
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text('Para onde foi o dinheiro', style: context.text.titleSmall, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.s8),
            AppDonutChart(
              entries: entries,
              valueFormat: _money,
              semanticLabel: 'Para onde foi o dinheiro em ${_month.label}',
              onSelected: (index) => setState(() => _touched = index),
            ),
          ],
        ),
      ),
    );
  }
}
