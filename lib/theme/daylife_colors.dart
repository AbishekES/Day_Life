import 'dart:ui';

/// The DayLife semantic color palette, faithful to the design system
/// (`daylife_design_system.md`).
///
/// Dark mode is the primary surface tier (never pure black). Every accent is
/// always paired with an icon, label or shape — color alone is never the only
/// signal of state.
class DayLifeColors {
  const DayLifeColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.skipped,
    required this.onSkipped,
    required this.skippedContainer,
    required this.onSkippedContainer,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.surfaceDim,
    required this.surfaceBright,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.inverseSurface,
    required this.inverseOnSurface,
    required this.inversePrimary,
  });

  // Semantic accent roles.
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color skipped;
  final Color onSkipped;
  final Color skippedContainer;
  final Color onSkippedContainer;

  // Neutrals / surfaces.
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color surfaceDim;
  final Color surfaceBright;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color onSurface;
  final Color surfaceVariant;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color inverseSurface;
  final Color inverseOnSurface;
  final Color inversePrimary;

  /// Dark-mode-first palette (primary surface tier).
  static const DayLifeColors dark = DayLifeColors(
    primary: Color(0xFF8AEBFF),
    onPrimary: Color(0xFF00363E),
    primaryContainer: Color(0xFF22D3EE),
    onPrimaryContainer: Color(0xFF005763),
    secondary: Color(0xFFCEBDFF),
    onSecondary: Color(0xFF381385),
    secondaryContainer: Color(0xFF4F319C),
    onSecondaryContainer: Color(0xFFBEA8FF),
    tertiary: Color(0xFFFFD6A7),
    onTertiary: Color(0xFF472A00),
    tertiaryContainer: Color(0xFFFFB147),
    onTertiaryContainer: Color(0xFF704500),
    error: Color(0xFFFFB2B7),
    onError: Color(0xFF67001B),
    errorContainer: Color(0xFF92002A),
    onErrorContainer: Color(0xFFFFDADB),
    success: Color(0xFF45DFA4),
    onSuccess: Color(0xFF003825),
    successContainer: Color(0xFF005137),
    onSuccessContainer: Color(0xFF68FCBF),
    skipped: Color(0xFF9ECAFF),
    onSkipped: Color(0xFF003258),
    skippedContainer: Color(0xFF00497D),
    onSkippedContainer: Color(0xFFD1E4FF),
    background: Color(0xFF0B1326),
    onBackground: Color(0xFFDAE2FD),
    surface: Color(0xFF0B1326),
    surfaceDim: Color(0xFF0B1326),
    surfaceBright: Color(0xFF31394D),
    surfaceContainerLowest: Color(0xFF060E20),
    surfaceContainerLow: Color(0xFF131B2E),
    surfaceContainer: Color(0xFF171F33),
    surfaceContainerHigh: Color(0xFF222A3D),
    surfaceContainerHighest: Color(0xFF2D3449),
    onSurface: Color(0xFFDAE2FD),
    surfaceVariant: Color(0xFF3C494C),
    onSurfaceVariant: Color(0xFFBBC9CD),
    outline: Color(0xFF859397),
    outlineVariant: Color(0xFF3C494C),
    inverseSurface: Color(0xFFDAE2FD),
    inverseOnSurface: Color(0xFF283044),
    inversePrimary: Color(0xFF006877),
  );

  /// Light-mode equivalent.
  static const DayLifeColors light = DayLifeColors(
    primary: Color(0xFF006877),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF22D3EE),
    onPrimaryContainer: Color(0xFF005763),
    secondary: Color(0xFF674BB5),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFAB8FFE),
    onSecondaryContainer: Color(0xFF3F1E8C),
    tertiary: Color(0xFF855300),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFB147),
    onTertiaryContainer: Color(0xFF704500),
    error: Color(0xFFBC0B3B),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDADB),
    onErrorContainer: Color(0xFF92002A),
    success: Color(0xFF006C4B),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFF68FCBF),
    onSuccessContainer: Color(0xFF002114),
    skipped: Color(0xFF0061A3),
    onSkipped: Color(0xFFFFFFFF),
    skippedContainer: Color(0xFFD1E4FF),
    onSkippedContainer: Color(0xFF001D36),
    background: Color(0xFFFAF8FF),
    onBackground: Color(0xFF131B2E),
    surface: Color(0xFFFAF8FF),
    surfaceDim: Color(0xFFD2D9F4),
    surfaceBright: Color(0xFFFAF8FF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF2F3FF),
    surfaceContainer: Color(0xFFEAEDFF),
    surfaceContainerHigh: Color(0xFFE2E7FF),
    surfaceContainerHighest: Color(0xFFDAE2FD),
    onSurface: Color(0xFF131B2E),
    surfaceVariant: Color(0xFFD7E5E9),
    onSurfaceVariant: Color(0xFF3C494C),
    outline: Color(0xFF6C797D),
    outlineVariant: Color(0xFFBBC9CD),
    inverseSurface: Color(0xFF283044),
    inverseOnSurface: Color(0xFFEEF0FF),
    inversePrimary: Color(0xFF2FD9F4),
  );
}
