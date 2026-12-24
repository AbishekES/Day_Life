import 'package:flutter/material.dart';

import 'daylife_colors.dart';

/// DayLife design system applied to Material 3.
///
/// A dark-mode-first surface hierarchy built from [DayLifeColors], with a
/// compact, expressive display tier (Afacad Flux → falls back to the system
/// display face) and a clean body tier (Instrument Sans → system sans-serif).
/// The type scale, corner radii and tonal surface layering follow
/// `daylife_design_system.md`.
class AppTheme {
  AppTheme._();

  /// Tonal surface layers (low → high). Used by cards / schedule blocks.
  static const double cornerLg = 16;
  static const double cornerMd = 12;
  static const double cornerSm = 8;
  static const double cornerXl = 24;
  static const double pageMargin = 16;

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final c = brightness == Brightness.dark ? DayLifeColors.dark : DayLifeColors.light;
    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.onPrimaryContainer,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      secondaryContainer: c.secondaryContainer,
      onSecondaryContainer: c.onSecondaryContainer,
      tertiary: c.tertiary,
      onTertiary: c.onTertiary,
      tertiaryContainer: c.tertiaryContainer,
      onTertiaryContainer: c.onTertiaryContainer,
      error: c.error,
      onError: c.onError,
      errorContainer: c.errorContainer,
      onErrorContainer: c.onErrorContainer,
      surface: c.surface,
      onSurface: c.onSurface,
      onSurfaceVariant: c.onSurfaceVariant,
      surfaceContainerLowest: c.surfaceContainerLowest,
      surfaceContainerLow: c.surfaceContainerLow,
      surfaceContainer: c.surfaceContainer,
      surfaceContainerHigh: c.surfaceContainerHigh,
      surfaceContainerHighest: c.surfaceContainerHighest,
      outline: c.outline,
      outlineVariant: c.outlineVariant,
      inverseSurface: c.inverseSurface,
      inversePrimary: c.inversePrimary,
      onInverseSurface: c.inverseOnSurface,
      shadow: Colors.black,
      surfaceTint: c.primary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: _ts(c, 20, FontWeight.w600),
        actionsIconTheme: IconThemeData(color: c.onSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: c.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cornerLg),
          side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerMd),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerMd),
          borderSide: BorderSide(color: c.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerMd),
          borderSide: BorderSide(color: c.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerMd),
          borderSide: BorderSide(color: c.error, width: 2),
        ),
        labelStyle: _ts(c, 14, FontWeight.w500),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cornerMd),
          ),
          textStyle: _ts(c, 14, FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.onSurface,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: c.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cornerMd),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          textStyle: _ts(c, 14, FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceContainer,
        side: BorderSide(color: c.outlineVariant),
        labelStyle: _ts(c, 12, FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cornerMd)),
        showCheckmark: false,
      ),
      listTileTheme: const ListTileThemeData(dense: false),
      dividerColor: c.outlineVariant,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primaryContainer,
        selectedIconTheme: IconThemeData(color: c.primary),
        unselectedIconTheme: IconThemeData(color: c.onSurfaceVariant),
        selectedLabelTextStyle: _ts(c, 12, FontWeight.w600),
        unselectedLabelTextStyle: _ts(c, 12, FontWeight.w500),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.primary,
        unselectedLabelColor: c.onSurfaceVariant,
        indicatorColor: c.primary,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: _ts(c, 14, FontWeight.w600),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: Color(0xFF22D3EE)),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.onPrimary : c.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.primaryContainer : c.surfaceContainerHigh,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surfaceContainerHighest,
        contentTextStyle: TextStyle(color: c.onSurface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cornerMd),
          side: BorderSide(color: c.outlineVariant),
        ),
      ),
      textTheme: _textTheme(c),
    );
  }

  // ---- Typography (per design-system type scale) ----

  static TextStyle _ts(DayLifeColors c, double size, [FontWeight? w]) =>
      TextStyle(
        fontSize: size,
        fontWeight: w,
        color: c.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextTheme _textTheme(DayLifeColors c) {
    // Display / headline use a condensed "Afacad Flux" style. We keep the
    // metrics but rely on the system display face so the app builds with no
    // bundled font assets.
    const displayFamily = 'Afacad Flux';
    const bodyFamily = 'Instrument Sans';

    TextStyle t({
      required double size,
      required double lineHeight,
      FontWeight? weight,
      double letterSpacing = 0,
      String family = bodyFamily,
      Color? color,
      List<FontFeature> features = const [],
    }) {
      return TextStyle(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color ?? c.onSurface,
        fontFamily: family,
        fontFeatures: features,
      );
    }

    return TextTheme(
      displayLarge: t(size: 40, lineHeight: 44, weight: FontWeight.w700, letterSpacing: -0.5, family: displayFamily),
      displayMedium: t(size: 28, lineHeight: 32, weight: FontWeight.w700, letterSpacing: -0.25, family: displayFamily),
      displaySmall: t(size: 24, lineHeight: 30, weight: FontWeight.w600, letterSpacing: -0.2, family: displayFamily),
      headlineLarge: t(size: 28, lineHeight: 32, weight: FontWeight.w600, letterSpacing: -0.2, family: displayFamily),
      headlineMedium: t(size: 20, lineHeight: 26, weight: FontWeight.w600, letterSpacing: -0.1, family: displayFamily),
      headlineSmall: t(size: 18, lineHeight: 24, weight: FontWeight.w600, family: displayFamily),
      titleLarge: t(size: 18, lineHeight: 26, weight: FontWeight.w600),
      titleMedium: t(size: 16, lineHeight: 22, weight: FontWeight.w600),
      titleSmall: t(size: 14, lineHeight: 20, weight: FontWeight.w600),
      bodyLarge: t(size: 16, lineHeight: 24, weight: FontWeight.w400),
      bodyMedium: t(size: 14, lineHeight: 20, weight: FontWeight.w400),
      bodySmall: t(size: 12, lineHeight: 16, weight: FontWeight.w400),
      labelLarge: t(size: 14, lineHeight: 20, weight: FontWeight.w600, letterSpacing: 0.1),
      labelMedium: t(size: 12, lineHeight: 16, weight: FontWeight.w500, letterSpacing: 0.2),
      labelSmall: t(size: 11, lineHeight: 16, weight: FontWeight.w500, letterSpacing: 0.2),
    ).apply(
      // Monospace numerals are applied ad-hoc where needed; keep theme default.
      bodyColor: c.onSurface,
      displayColor: c.onSurface,
    );
  }

  /// Priority → semantic accent (low = success, medium = tertiary, high = error).
  static Color priorityColor(DayLifeColors c, int priority) {
    switch (priority) {
      case 1:
        return c.success;
      case 3:
        return c.error;
      default:
        return c.tertiary;
    }
  }

  /// Status → semantic accent (pending = tertiary, in-progress = primary,
  /// completed = success, missed/overdue = error, skipped = skipped).
  static Color statusColor(DayLifeColors c, String status) {
    switch (status) {
      case 'pending':
      case 'upcoming':
        return c.tertiary;
      case 'in-progress':
      case 'active':
        return c.primary;
      case 'completed':
      case 'done':
        return c.success;
      case 'missed':
      case 'overdue':
        return c.error;
      case 'skipped':
        return c.skipped;
      default:
        return c.primary;
    }
  }

  /// Corner radius helpers.
  static BorderRadius rSm() => BorderRadius.circular(cornerSm);
  static BorderRadius rMd() => BorderRadius.circular(cornerMd);
  static BorderRadius rLg() => BorderRadius.circular(cornerLg);
  static BorderRadius rXl() => BorderRadius.circular(cornerXl);
  static BorderRadius get rFull => BorderRadius.circular(9999);
}
