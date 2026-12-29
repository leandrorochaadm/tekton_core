import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart';

/// Frame of one chart of the gallery: a card with a title, a line saying what the chart shows, the chart and,
/// below it, an optional [footer] (controls or what was touched).
///
/// Enters once per visit with [Reveal] when it scrolls into view.
class DemoSection extends StatelessWidget {
  const DemoSection({
    super.key,
    required this.id,
    required this.title,
    required this.description,
    required this.child,
    this.footer,
    this.tile,
  });

  /// Unique on the screen: the entrance plays once per visit.
  final String id;
  final String title;
  final String description;
  final Widget child;
  final Widget? footer;

  /// A list tile closing the card. It spans the whole card, so its own inner padding aligns it with the texts.
  final Widget? tile;

  @override
  Widget build(BuildContext context) {
    final footer = this.footer;
    final tile = this.tile;
    return Reveal(
      id: id,
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleMedium),
                  const SizedBox(height: AppSpacing.s4),
                  Text(description, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.s16),
                  child,
                  if (footer != null) ...[
                    const SizedBox(height: AppSpacing.s16),
                    footer,
                  ],
                ],
              ),
            ),
            if (tile != null) tile,
          ],
        ),
      ),
    );
  }
}

/// Line under a chart telling what was touched ("Você tocou em ago: R$ 4.120,00"), swapped with motion.
class TouchedLabel extends StatelessWidget {
  const TouchedLabel({super.key, required this.text});

  /// `null` shows the hint to touch the chart.
  final String? text;

  @override
  Widget build(BuildContext context) => ValueSwitcher(
        valueKey: text ?? '',
        child: Text(
          text ?? 'Toque ou arraste o dedo no gráfico para ver os valores.',
          style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
        ),
      );
}
