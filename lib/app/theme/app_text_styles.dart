// DayLife Typography Scale
// Clean, modern, readable — optimized for dark mode

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App text styles using Google Fonts (Inter for UI, JetBrains Mono for numbers/time)
class AppTextStyles {
  AppTextStyles._();

  // =========================================================================
  // FONT FAMILIES
  // =========================================================================
  static const String fontFamilyUI = 'Inter';
  static const String fontFamilyMono = 'JetBrains Mono';

  // =========================================================================
  // DISPLAY / HEADLINE (Large titles)
  // =========================================================================
  static TextStyle displayLarge(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.12,
        color: color,
      );

  static TextStyle displayMedium(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        height: 1.16,
        color: color,
      );

  static TextStyle displaySmall(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.22,
        color: color,
      );

  // =========================================================================
  // HEADLINE (Screen titles)
  // =========================================================================
  static TextStyle headlineLarge(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        height: 1.25,
        color: color,
      );

  static TextStyle headlineMedium(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.29,
        color: color,
      );

  static TextStyle headlineSmall(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.33,
        color: color,
      );

// =========================================================================
// TITLE (Section headers, card titles)
// =========================================================================
  static TextStyle titleLarge(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.27,
        color: color,
      );

  static TextStyle titleMedium(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        height: 1.33,
        color: color,
      );

  static TextStyle titleSmall(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.5,
        color: color,
      );

  // =========================================================================
  // BODY (Main content)
  // =========================================================================
  static TextStyle bodyLarge(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        height: 1.5,
        color: color,
      );

  static TextStyle bodyMedium(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        height: 1.43,
        color: color,
      );

  static TextStyle bodySmall(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        height: 1.33,
        color: color,
      );

  // =========================================================================
  // LABEL (Buttons, chips, small UI)
  // =========================================================================
  static TextStyle labelLarge(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.43,
        color: color,
      );

  static TextStyle labelMedium(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.33,
        color: color,
      );

  static TextStyle labelSmall(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.45,
        color: color,
      );

  // =========================================================================
  // MONOSPACE (Time, numbers, code)
  // =========================================================================
  static TextStyle monoLarge(BuildContext context, {Color? color}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.4,
        color: color,
      );

  static TextStyle monoMedium(BuildContext context, {Color? color}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        height: 1.5,
        color: color,
      );

  static TextStyle monoSmall(BuildContext context, {Color? color}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.5,
        color: color,
      );

  // =========================================================================
  // OVERRIDES FOR SPECIFIC CONTEXTS
  // =========================================================================

  // Time display (timeline, alarms)
  static TextStyle timeDisplay(BuildContext context, {Color? color}) =>
      monoLarge(context, color: color).copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: [const FontFeature.tabularFigures()],
      );

  // Statistics numbers
  static TextStyle statNumber(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.1,
        color: color,
      );

  // Routine progress
  static TextStyle routineProgress(BuildContext context, {Color? color}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.3,
        color: color,
      );
}