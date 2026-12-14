import 'package:flutter/material.dart';

import '../icons/app_icon_pair.dart';
import '../icons/app_icon_view.dart';
import '../icons/app_icons.dart';
import '../motion/celebrate_pop.dart';
import '../theme/tokens.dart';
import 'list_tiles.dart';

/// Screen label of each [ThemeMode] in pt-BR.
extension ThemeModeLabel on ThemeMode {
  String get label => switch (this) {
        ThemeMode.light => 'Claro',
        ThemeMode.dark => 'Escuro',
        ThemeMode.system => 'Automático',
      };
}

/// Theme choice for the settings (or profile) screen: light, dark or automatic.
///
/// Three radio rows with the sun, moon and half-circle icons. Playful on every choice: the row
/// squashes under the finger, the chosen icon fills in and hops (squash, jump, wiggle), the radio
/// dot grows and a light haptic tick confirms it. Under reduce motion the choice shows at once. Rows, not segments, so long labels never break
/// mid-word on narrow phones or at large text. Pair it with [ThemeModeController.select]; the
/// MaterialApp animates the colors. [labelOf] replaces the pt-BR labels and [systemHint] the
/// line under "Automático" (white label; null hides it).
class AppThemeModeSelector extends StatelessWidget {
  const AppThemeModeSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelOf,
    this.systemHint = 'Segue o tema do aparelho',
  });

  /// Order shown on screen.
  static const options = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;
  final String Function(ThemeMode mode)? labelOf;
  final String? systemHint;

  static AppIconPair _iconOf(ThemeMode mode) => switch (mode) {
        ThemeMode.light => AppIcons.themeLight,
        ThemeMode.dark => AppIcons.themeDark,
        ThemeMode.system => AppIcons.themeAuto,
      };

  @override
  Widget build(BuildContext context) {
    final label = labelOf ?? (ThemeMode mode) => mode.label;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final mode in options)
          AppSelectableTile(
            key: ValueKey(mode),
            mode: AppSelectionMode.radio,
            title: label(mode),
            subtitle: mode == ThemeMode.system ? systemHint : null,
            // Null while not chosen, so each new choice pops its icon once (the row gives the haptic).
            leading: CelebratePop(
              trigger: mode == value ? mode : null,
              haptic: null,
              child: AppIconView(
                _iconOf(mode),
                active: mode == value,
                size: AppSizes.iconLarge,
              ),
            ),
            selected: mode == value,
            onChanged: (_) => onChanged(mode),
          ),
      ],
    );
  }
}
