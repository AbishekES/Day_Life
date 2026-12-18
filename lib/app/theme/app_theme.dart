// DayLife Theme Configuration
// Dark mode first, with light mode support

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_enums.dart';

@immutable
class DayLifeThemeExtension extends ThemeExtension<DayLifeThemeExtension> {
  const DayLifeThemeExtension({
    required this.primaryCyan,
    required this.warmAmber,
    required this.softGreen,
    required this.softPurple,
    required this.errorRed,
    required this.neutralGray,
    required this.statusColors,
    required this.priorityColors,
    required this.routineColors,
  });

  final Color primaryCyan;
  final Color warmAmber;
  final Color softGreen;
  final Color softPurple;
  final Color errorRed;
  final Color neutralGray;
  final Map<TaskStatus, Color> statusColors;
  final Map<Priority, Color> priorityColors;
  final Map<RoutineType, Color> routineColors;

  @override
  DayLifeThemeExtension copyWith({
    Color? primaryCyan,
    Color? warmAmber,
    Color? softGreen,
    Color? softPurple,
    Color? errorRed,
    Color? neutralGray,
    Map<TaskStatus, Color>? statusColors,
    Map<Priority, Color>? priorityColors,
    Map<RoutineType, Color>? routineColors,
  }) {
    return DayLifeThemeExtension(
      primaryCyan: primaryCyan ?? this.primaryCyan,
      warmAmber: warmAmber ?? this.warmAmber,
      softGreen: softGreen ?? this.softGreen,
      softPurple: softPurple ?? this.softPurple,
      errorRed: errorRed ?? this.errorRed,
      neutralGray: neutralGray ?? this.neutralGray,
      statusColors: statusColors ?? this.statusColors,
      priorityColors: priorityColors ?? this.priorityColors,
      routineColors: routineColors ?? this.routineColors,
    );
  }

  @override
  DayLifeThemeExtension lerp(ThemeExtension<DayLifeThemeExtension>? other, double t) {
    if (other is! DayLifeThemeExtension) return this;
    return DayLifeThemeExtension(
      primaryCyan: Color.lerp(primaryCyan, other.primaryCyan, t)!,
      warmAmber: Color.lerp(warmAmber, other.warmAmber, t)!,
      softGreen: Color.lerp(softGreen, other.softGreen, t)!,
      softPurple: Color.lerp(softPurple, other.softPurple, t)!,
      errorRed: Color.lerp(errorRed, other.errorRed, t)!,
      neutralGray: Color.lerp(neutralGray, other.neutralGray, t)!,
      statusColors: _lerpMap(statusColors, other.statusColors, t),
      priorityColors: _lerpMap(priorityColors, other.priorityColors, t),
      routineColors: _lerpMap(routineColors, other.routineColors, t),
    );
  }

  Map<K, Color> _lerpMap<K>(
    Map<K, Color> a,
    Map<K, Color> b,
    double t,
  ) {
    final result = <K, Color>{};
    for (final key in a.keys) {
      result[key] = Color.lerp(a[key], b[key], t)!;
    }
    return result;
  }
}

class AppTheme {
  AppTheme._();
  static ThemeData darkTheme = _buildDarkTheme();
  static ThemeData lightTheme = _buildLightTheme();

  static ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      canvasColor: AppColors.darkSurface,
      cardColor: AppColors.darkSurface,
      dividerColor: AppColors.darkOutlineVariant,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryCyan,
        secondary: AppColors.softPurple,
        tertiary: AppColors.warmAmber,
        surface: AppColors.darkSurface,
        error: AppColors.errorRed,
        outline: AppColors.darkOutline,
      ),
      extensions: <ThemeExtension<dynamic>>[
        DayLifeThemeExtension(
          primaryCyan: AppColors.primaryCyan,
          warmAmber: AppColors.warmAmber,
          softGreen: AppColors.softGreen,
          softPurple: AppColors.softPurple,
          errorRed: AppColors.errorRed,
          neutralGray: AppColors.neutralGray,
          statusColors: AppColors.statusColorsDark,
          priorityColors: AppColors.priorityColorsDark,
          routineColors: AppColors.routineColorsDark,
        ),
      ],
    );
  }

  static ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      canvasColor: AppColors.lightSurface,
      cardColor: AppColors.lightSurface,
      dividerColor: AppColors.lightOutlineVariant,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF00B8D4),
        brightness: Brightness.light,
      ),
      extensions: <ThemeExtension<dynamic>>[
        DayLifeThemeExtension(
          primaryCyan: const Color(0xFF00B8D4),
          warmAmber: const Color(0xFFF59E0B),
          softGreen: const Color(0xFF10B981),
          softPurple: const Color(0xFF8B5CF6),
          errorRed: const Color(0xFFEF4444),
          neutralGray: const Color(0xFF9CA3AF),
          statusColors: AppColors.statusColorsLight,
          priorityColors: AppColors.priorityColorsLight,
          routineColors: AppColors.routineColorsLight,
        ),
      ],
    );
  }
}