import 'package:flutter/material.dart';

import 'app_motion.dart';
import 'app_status_colors.dart';

/// Short access to the theme tokens from any widget.
extension ThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// Falls back to the default tokens when the theme has no AppMotion extension.
  AppMotion get motion =>
      Theme.of(this).extension<AppMotion>() ?? const AppMotion();

  /// Success and warning colors; fall back to primary and secondary when the theme has no AppStatusColors.
  AppStatusColors get status =>
      Theme.of(this).extension<AppStatusColors>() ??
      AppStatusColors(success: colors.primary, warning: colors.secondary);

  /// True when the user (or the system) asked to reduce motion.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);

  /// iOS behavior: Cupertino sheets and pickers, Hero instead of OpenContainer.
  bool get isCupertino {
    final platform = Theme.of(this).platform;
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }

  /// A duration from the motion tokens that drops to zero when reduce motion is on.
  Duration duration(Duration Function(AppMotion m) pick) =>
      motionDuration(this, pick(motion));
}
