import 'package:flutter/material.dart';

/// Status colors the [ColorScheme] does not have (success, warning), switching with the mode.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({required this.success, required this.warning});

  /// Amber used when a palette gives no warning color, per mode (4.5:1 on white / near-black).
  static const fallbackWarningLight = Color(0xFF9A6700);
  static const fallbackWarningDark = Color(0xFFE0A93B);

  final Color success;

  /// "Attention" (due soon, low balance, unsaved): never the only signal, always with an icon or text.
  final Color warning;

  @override
  AppStatusColors copyWith({Color? success, Color? warning}) => AppStatusColors(
        success: success ?? this.success,
        warning: warning ?? this.warning,
      );

  @override
  AppStatusColors lerp(
    covariant ThemeExtension<AppStatusColors>? other,
    double t,
  ) {
    if (other is! AppStatusColors) return this;
    return AppStatusColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}
