import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart';

import '../app/demo_settings.dart';
import '../data/demo_brands.dart';
import 'sections/bar_chart_section.dart';
import 'sections/donut_chart_section.dart';
import 'sections/line_chart_section.dart';
import 'sections/ranking_section.dart';

/// The gallery: the settings card on top (brand, light or dark, reduce motion) and one card per chart.
class ChartsGalleryScreen extends StatelessWidget {
  const ChartsGalleryScreen({super.key, required this.settings});

  final DemoSettings settings;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      const _Header(),
      _SettingsCard(settings: settings),
      const BarChartSection(),
      const LineChartSection(),
      const DonutChartSection(),
      const RankingSection(),
    ];
    return Scaffold(
      body: SafeArea(
        child: AppListView.separated(
          padding: const EdgeInsets.all(AppSpacing.s16),
          itemCount: items.length,
          itemBuilder: (context, index) => items[index],
          separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.s16),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenTitle('Gráficos'),
          const SizedBox(height: AppSpacing.s8),
          Text(
            'Dados de exemplo, para ver como cada gráfico se comporta. Troque a marca e o modo escuro para ver '
            'os gráficos seguirem o tema do app.',
            style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
      );
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.settings});

  final DemoSettings settings;

  /// Side padding of what is not a list tile; the tiles bring their own, so everything lines up.
  static Widget _inset(Widget child) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16), child: child);

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _inset(Text('Marca', style: context.text.titleSmall)),
            const SizedBox(height: AppSpacing.s8),
            _inset(
              ChoicePicker<DemoBrand>(
                options: DemoBrand.values,
                selected: settings.brand,
                labelOf: (brand) => brand.label,
                onChanged: (brand) => settings.brand = brand,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            _inset(Text('Aparência', style: context.text.titleSmall)),
            const SizedBox(height: AppSpacing.s8),
            AppThemeModeSelector(
              value: settings.themeMode,
              onChanged: (mode) => settings.themeMode = mode,
            ),
            const SizedBox(height: AppSpacing.s8),
            AppSwitchTile(
              title: 'Reduzir movimento',
              subtitle: 'Mostra os gráficos prontos, sem animação, como pede essa opção do aparelho.',
              value: settings.reduceMotion,
              onChanged: (value) => settings.reduceMotion = value,
            ),
          ],
        ),
      );
}
