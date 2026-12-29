import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart';

import '../../data/mock_sales.dart';
import 'demo_section.dart';

/// The ranking of the gallery: best sellers of a fictional store, by week or month.
class RankingSection extends StatefulWidget {
  const RankingSection({super.key});

  @override
  State<RankingSection> createState() => _RankingSectionState();
}

class _RankingSectionState extends State<RankingSection> {
  SalesPeriod _period = SalesPeriod.month;
  bool _keepOrder = false;
  AppChartEntry? _picked;

  void _changePeriod(SalesPeriod period) {
    if (period == _period) return;
    setState(() {
      _period = period;
      // The touched value belongs to the old period.
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    return DemoSection(
      id: 'ranking',
      title: 'Ranking',
      description: 'Ordena itens de nome longo. As barras enchem em cascata e os números contam.',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TouchedLabel(
            text: picked == null
                ? 'Toque num item da lista.'
                : 'Você escolheu ${picked.label}: ${MockSales.formatUnits(picked.value)}',
          ),
          const SizedBox(height: AppSpacing.s16),
          ChoicePicker<SalesPeriod>(
            options: SalesPeriod.values,
            selected: _period,
            labelOf: (period) => period.label,
            onChanged: _changePeriod,
          ),
        ],
      ),
      tile: AppSwitchTile(
        title: 'Manter a ordem da lista',
        subtitle: 'Mostra os produtos sem reorganizar pelas vendas.',
        value: _keepOrder,
        onChanged: (value) => setState(() => _keepOrder = value),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueSwitcher(
            valueKey: _period,
            child: Text(_period.heading, style: context.text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.s12),
          AppRankingBars(
            semanticLabel: _period.heading,
            entries: MockSales.entriesOf(_period),
            valueFormat: MockSales.formatUnits,
            maxItems: 5,
            sort: !_keepOrder,
            onTap: (entry) => setState(() => _picked = entry),
          ),
        ],
      ),
    );
  }
}
