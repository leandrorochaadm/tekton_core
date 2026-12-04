import 'package:flutter/widgets.dart';

import '../motion/icon_swap.dart';
import 'app_icon_pair.dart';
import 'app_icon_weight.dart';

/// Draws an [AppIconPair]: outline by default, filled when [active], swapped through [IconSwap].
///
/// - [weight]: when null, follows the ambient [DefaultTextStyle] weight (a button label at 500
///   gives regular, a 600 title gives bold), so the stroke matches the text beside it.
/// - [size]: one of `AppSizes.iconSmall/iconMedium/iconLarge/iconXLarge` (16/20/24/32); when null,
///   the ambient [IconTheme] size.
/// - [color]: when null, the ambient [IconTheme] color, i.e. the role of the surrounding text.
///   Never give each row its own color.
/// - [semanticLabel]: pt-BR text for screen readers when the icon carries meaning on its own.
///   When null the icon is decorative and excluded from semantics (the text beside it speaks).
///
/// Under reduce motion the swap is instant (handled by [IconSwap]).
///
/// ```dart
/// AppIconView(AppIcons.home, active: selected, size: AppSizes.iconLarge)
/// ```
class AppIconView extends StatelessWidget {
  const AppIconView(
    this.icon, {
    super.key,
    this.active = false,
    this.weight,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final AppIconPair icon;
  final bool active;
  final AppIconWeight? weight;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolvedWeight = weight ??
        AppIconWeight.forText(DefaultTextStyle.of(context).style.fontWeight);
    final data = icon.of(active: active, weight: resolvedWeight);
    final swap = ExcludeSemantics(
      child: IconSwap(
        child: Icon(data, key: ValueKey(active), size: size, color: color),
      ),
    );
    final label = semanticLabel;
    if (label == null) return swap;
    return Semantics(label: label, child: swap);
  }
}
