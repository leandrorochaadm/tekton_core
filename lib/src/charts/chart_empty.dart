import 'package:flutter/material.dart';

import '../icons/app_icon_pair.dart';
import '../icons/app_icon_view.dart';
import '../motion/breathe.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// What a chart shows when there is nothing to draw: a breathing chart icon and a short text, at the height
/// least the height the chart would take (the screen does not jump when data arrives); taller only when a
/// large system font needs the room.
class ChartEmpty extends StatelessWidget {
  const ChartEmpty({super.key, required this.icon, required this.text, required this.height});

  final AppIconPair icon;
  final String text;
  final double height;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Breathe(
                child: AppIconView(icon, size: AppSizes.iconXLarge, color: context.colors.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                text,
                style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}
