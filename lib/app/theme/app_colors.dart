// DayLife Color Palette — Dark Mode First
// Deep dark backgrounds, crisp dark surfaces, vibrant status accents

import 'package:flutter/material.dart';

import 'app_enums.dart';

/// Core brand & accent colors
class AppColors {
  // Private constructor
  AppColors._();

  // =========================================================================
  // BRAND COLORS
  // =========================================================================
  static const Color primaryCyan = Color(0xFF00E5FF); // Vibrant cyan - active/in-progress
  static const Color primaryCyanDark = Color(0xFF00B8D4);
  static const Color primaryCyanLight = Color(0xFF84FFFF);

  static const Color warmAmber = Color(0xFFFFB300); // Warm amber/orange - upcoming/pending
  static const Color warmAmberDark = Color(0xFFF57F17);
  static const Color warmAmberLight = Color(0xFFFFE57F);

  static const Color softGreen = Color(0xFF69F0AE); // Soft green - completed/success
  static const Color softGreenDark = Color(0xFF2E7D32);
  static const Color softGreenLight = Color(0xFFB9F6CA);

  static const Color softPurple = Color(0xFFBB86FC); // Purple - routines/focus
  static const Color softPurpleDark = Color(0xFF7C4DFF);
  static const Color softPurpleLight = Color(0xFFE1BEE7);

  static const Color errorRed = Color(0xFFCF6679); // Red/pink - missed/overdue
  static const Color errorRedDark = Color(0xFFB00020);
  static const Color errorRedLight = Color(0xFFF8BBD0);

  static const Color neutralGray = Color(0xFF9E9E9E); // Gray - skipped/disabled
  static const Color neutralGrayDark = Color(0xFF616161);
  static const Color neutralGrayLight = Color(0xFFE0E0E0);

  // =========================================================================
  // DARK MODE SURFACES
  // =========================================================================
  static const Color darkBackground = Color(0xFF0A0E12); // Deepest background
  static const Color darkSurface = Color(0xFF12181E); // Primary card/surface
  static const Color darkSurfaceVariant = Color(0xFF1A222E); // Elevated surface
  static const Color darkSurfaceHigh = Color(0xFF222A38); // Highest elevation
  static const Color darkOutline = Color(0xFF2D3A4A); // Subtle borders/dividers
  static const Color darkOutlineVariant = Color(0xFF1E2A3A); // Very subtle borders

  // =========================================================================
  // LIGHT MODE SURFACES (for completeness)
  // =========================================================================
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightSurfaceHigh = Color(0xFFE2E8F0);
  static const Color lightOutline = Color(0xFFCBD5E1);
  static const Color lightOutlineVariant = Color(0xFFE2E8F0);

  // =========================================================================
  // TEXT COLORS
  // =========================================================================
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextTertiary = Color(0xFF64748B);
  static const Color darkTextInverse = Color(0xFF0A0E12);

  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextTertiary = Color(0xFF94A3B8);
  static const Color lightTextInverse = Color(0xFFFFFFFF);

  // =========================================================================
  // SEMANTIC STATUS COLORS (for badges, indicators, progress)
  // =========================================================================
  static const Map<TaskStatus, Color> statusColorsDark = {
    TaskStatus.upcoming: warmAmber,
    TaskStatus.inProgress: primaryCyan,
    TaskStatus.completed: softGreen,
    TaskStatus.missed: errorRed,
    TaskStatus.skipped: neutralGray,
  };

  static const Map<TaskStatus, Color> statusColorsLight = {
    TaskStatus.upcoming: Color(0xFFF59E0B),
    TaskStatus.inProgress: Color(0xFF06B6D4),
    TaskStatus.completed: Color(0xFF10B981),
    TaskStatus.missed: Color(0xFFEF4444),
    TaskStatus.skipped: Color(0xFF9CA3AF),
  };

  // Priority colors
  static const Map<Priority, Color> priorityColorsDark = {
    Priority.low: neutralGray,
    Priority.medium: warmAmber,
    Priority.high: primaryCyan,
    Priority.critical: errorRed,
  };

  static const Map<Priority, Color> priorityColorsLight = {
    Priority.low: Color(0xFF9CA3AF),
    Priority.medium: Color(0xFFF59E0B),
    Priority.high: Color(0xFF06B6D4),
    Priority.critical: Color(0xFFEF4444),
  };

  // Routine type colors
  static const Map<RoutineType, Color> routineColorsDark = {
    RoutineType.morning: warmAmber,
    RoutineType.night: softPurple,
    RoutineType.study: primaryCyan,
    RoutineType.workout: errorRed,
    RoutineType.custom: softGreen,
  };

  static const Map<RoutineType, Color> routineColorsLight = {
    RoutineType.morning: Color(0xFFF59E0B),
    RoutineType.night: Color(0xFF8B5CF6),
    RoutineType.study: Color(0xFF06B6D4),
    RoutineType.workout: Color(0xFFEF4444),
    RoutineType.custom: Color(0xFF10B981),
  };
}