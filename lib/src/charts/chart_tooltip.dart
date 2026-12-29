import 'package:flutter/material.dart';

import '../craft/tabular_text.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'chart_motion_reset.dart';

/// Where a tooltip starts growing from: not from zero (nothing on screen pops out of nowhere).
const double _popFrom = 0.9;

/// The bubble over a touched chart item: its label and formatted value.
///
/// Laid out above [anchor] (the top of the bar or the point), and kept whole inside the chart: pushed back
/// in when it would cross an edge. When there is no room above, it goes beside the anchor, vertically
/// centered on it: to the right, or to the left when the right side has no room, so it does not cover the
/// touched item. The side gap from [anchor] is fixed (half of [AppSizes.chartBarMaxWidth], the widest a bar
/// gets, plus [AppSpacing.s8]). Only when neither side fits does it go under the anchor. Pops in with the playful spring each time the
/// highlighted item changes; under reduce motion it shows at once. Colors: [ColorScheme.inverseSurface].
class ChartTooltip extends StatelessWidget {
  const ChartTooltip({
    super.key,
    required this.index,
    required this.anchor,
    required this.label,
    required this.value,
  });

  /// The highlighted item: a new one replays the pop.
  final int index;

  /// Point in the chart (local coordinates) the bubble points at.
  final Offset anchor;
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final bubble = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.inverseSurface,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: context.text.labelSmall?.copyWith(color: colors.onInverseSurface),
              textAlign: TextAlign.center,
            ),
            Text(
              value,
              style: context.text.labelLarge?.copyWith(color: colors.onInverseSurface).tabular,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
    return ExcludeSemantics(
      child: CustomSingleChildLayout(
        delegate: _TooltipLayout(anchor),
        child: ChartMotionReset(
          child: TweenAnimationBuilder<double>(
            key: ValueKey(index),
            tween: Tween(begin: context.reduceMotion ? 1 : _popFrom, end: 1),
            duration: context.duration((m) => m.pressBack),
            curve: motion.pressRelease,
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
            child: bubble,
          ),
        ),
      ),
    );
  }
}

class _TooltipLayout extends SingleChildLayoutDelegate {
  const _TooltipLayout(this.anchor);

  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final maxLeft = (size.width - child.width).clamp(0.0, double.infinity);
    final maxTop = (size.height - child.height).clamp(0.0, double.infinity);
    final centered = (anchor.dx - child.width / 2).clamp(0.0, maxLeft);
    final above = anchor.dy - child.height - AppSpacing.s8;
    if (above >= 0) return Offset(centered, above.clamp(0.0, maxTop));

    const sideGap = AppSizes.chartBarMaxWidth / 2 + AppSpacing.s8;
    final beside = (anchor.dy - child.height / 2).clamp(0.0, maxTop);
    final right = anchor.dx + sideGap;
    if (right <= maxLeft) return Offset(right, beside);
    final left = anchor.dx - sideGap - child.width;
    if (left >= 0) return Offset(left, beside);

    return Offset(centered, (anchor.dy + AppSpacing.s8).clamp(0.0, maxTop));
  }

  @override
  bool shouldRelayout(_TooltipLayout old) => old.anchor != anchor;
}
