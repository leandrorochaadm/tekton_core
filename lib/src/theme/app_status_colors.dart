import 'package:flutter/material.dart';

/// Status colors the [ColorScheme] does not have (success), switching with the mode.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({required this.success});

  final Color success;

  @override
  AppStatusColors copyWith({Color? success}) =>
      AppStatusColors(success: success ?? this.success);

  @override
  AppStatusColors lerp(
    covariant ThemeExtension<AppStatusColors>? other,
    double t,
  ) {
    if (other is! AppStatusColors) return this;
    return AppStatusColors(success: Color.lerp(success, other.success, t)!);
  }
}
