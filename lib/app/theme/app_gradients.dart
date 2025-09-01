import 'package:flutter/material.dart';

class AppGradients extends ThemeExtension<AppGradients> {
  final LinearGradient primary;
  final LinearGradient secondary;
  final LinearGradient success;
  final LinearGradient warning;

  const AppGradients({
    required this.primary,
    required this.secondary,
    required this.success,
    required this.warning,
  });

  @override
  AppGradients copyWith({
    LinearGradient? primary,
    LinearGradient? secondary,
    LinearGradient? success,
    LinearGradient? warning,
  }) {
    return AppGradients(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppGradients lerp(ThemeExtension<AppGradients>? other, double t) {
    if (other is! AppGradients) {
      return this;
    }
    return AppGradients(
      primary: LinearGradient.lerp(primary, other.primary, t)!,
      secondary: LinearGradient.lerp(secondary, other.secondary, t)!,
      success: LinearGradient.lerp(success, other.success, t)!,
      warning: LinearGradient.lerp(warning, other.warning, t)!,
    );
  }
}