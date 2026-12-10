import 'package:flutter/material.dart';

/// Semantic colors that carry meaning across the app.
///
/// Gold is reserved for trophies and monthly points, success for completed
/// stages, and error for mistakes. Everything else comes from [ColorScheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.gold,
    required this.goldContainer,
    required this.onGoldContainer,
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
  });

  final Color gold;
  final Color goldContainer;
  final Color onGoldContainer;
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith({
    Color? gold,
    Color? goldContainer,
    Color? onGoldContainer,
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
  }) {
    return AppColors(
      gold: gold ?? this.gold,
      goldContainer: goldContainer ?? this.goldContainer,
      onGoldContainer: onGoldContainer ?? this.onGoldContainer,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      gold: Color.lerp(gold, other.gold, t)!,
      goldContainer: Color.lerp(goldContainer, other.goldContainer, t)!,
      onGoldContainer: Color.lerp(onGoldContainer, other.onGoldContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
    );
  }
}