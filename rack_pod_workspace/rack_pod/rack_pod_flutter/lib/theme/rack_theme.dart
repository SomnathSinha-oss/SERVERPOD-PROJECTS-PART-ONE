// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for RackPod's dark-mode Home-Lab & IPAM workspace.
abstract final class RackColors {
  static const Color canvas = Color(0xFF0A0E14);
  static const Color sidebar = Color(0xFF0F141D);
  static const Color surface = Color(0xFF141B26);
  static const Color surfaceElevated = Color(0xFF1A2332);
  static const Color surfaceHover = Color(0xFF202B3D);
  static const Color border = Color(0xFF253145);
  static const Color borderStrong = Color(0xFF33445E);

  static const Color textPrimary = Color(0xFFE6EDF7);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static const Color accentCyan = Color(0xFF22D3EE);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentPurple = Color(0xFFA855F7);

  static const Color statusOnline = Color(0xFF10B981);
  static const Color statusMaintenance = Color(0xFFF59E0B);
  static const Color statusOffline = Color(0xFF64748B);
  static const Color statusDecommissioned = Color(0xFF475569);

  /// Neon crimson reserved for port collisions, degraded services, and errors.
  static const Color neonCrimson = Color(0xFFFF2E54);
}

/// Builds the RackPod dark-mode [ThemeData] and typography helpers.
abstract final class RackTheme {
  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color color = RackColors.textPrimary,
    double? height,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData dark() {
    final baseTextTheme =
        GoogleFonts.interTextTheme(
          ThemeData.dark(useMaterial3: true).textTheme,
        ).apply(
          bodyColor: RackColors.textPrimary,
          displayColor: RackColors.textPrimary,
        );

    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: RackColors.accentCyan,
      onPrimary: Color(0xFF06131A),
      primaryContainer: Color(0xFF103341),
      onPrimaryContainer: RackColors.accentCyan,
      secondary: RackColors.accentBlue,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFF172B4D),
      onSecondaryContainer: Color(0xFF93C5FD),
      tertiary: RackColors.accentPurple,
      surface: RackColors.surface,
      onSurface: RackColors.textPrimary,
      onSurfaceVariant: RackColors.textSecondary,
      outline: RackColors.border,
      outlineVariant: RackColors.borderStrong,
      error: RackColors.neonCrimson,
      onError: Colors.white,
      errorContainer: Color(0xFF3F121E),
      onErrorContainer: Color(0xFFFFB4C0),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: RackColors.canvas,
      canvasColor: RackColors.sidebar,
      cardColor: RackColors.surface,
      dividerColor: RackColors.border,
      textTheme: baseTextTheme,
      iconTheme: const IconThemeData(color: RackColors.textSecondary, size: 18),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: WidgetStateProperty.all(true),
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(3),
        thumbColor: WidgetStateProperty.all(RackColors.borderStrong),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: RackColors.canvas,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        hintStyle: const TextStyle(color: RackColors.textMuted, fontSize: 13),
        labelStyle: const TextStyle(
          color: RackColors.textSecondary,
          fontSize: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: RackColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: RackColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: RackColors.accentCyan,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: RackColors.neonCrimson),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: RackColors.accentCyan,
          foregroundColor: const Color(0xFF051319),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: RackColors.textPrimary,
          side: const BorderSide(color: RackColors.borderStrong),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: RackColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: RackColors.borderStrong),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: RackColors.surfaceElevated,
        contentTextStyle: const TextStyle(color: RackColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: RackColors.borderStrong),
        ),
      ),
    );
  }
}
