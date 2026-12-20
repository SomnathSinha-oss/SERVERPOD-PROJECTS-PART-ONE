// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Semantic color palette for RecallPod's nocturnal charcoal design system.
abstract final class AppColors {
  // Charcoal surface hierarchy (lowest to highest elevation)
  static const Color canvas = Color(0xFF0C0E13);
  static const Color surface = Color(0xFF13161E);
  static const Color surfaceElevated = Color(0xFF1A1E29);
  static const Color surfaceHighest = Color(0xFF232836);

  // High-contrast flashcard & panel surfaces
  static const Color cardSurface = Color(0xFF181C26);
  static const Color cardSurfaceFlipped = Color(0xFF1D2230);
  static const Color cardBorder = Color(0xFF2B3142);
  static const Color cardBorderFocus = Color(0xFF4F5A78);
  static const Color divider = Color(0xFF232837);

  // Ink / typography hierarchy
  static const Color textPrimary = Color(0xFFF3F5FA);
  static const Color textSecondary = Color(0xFFA0A9BD);
  static const Color textTertiary = Color(0xFF6B7489);

  // Primary interactive accent (electric indigo)
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryBright = Color(0xFF818CF8);
  static const Color primaryMuted = Color(0x266366F1);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // SM-2 rating semantic colors
  static const Color ratingAgain = Color(0xFFEF4444); // Red
  static const Color ratingAgainBg = Color(0x1FEF4444);
  static const Color ratingHard = Color(0xFFF59E0B); // Amber
  static const Color ratingHardBg = Color(0x1FF59E0B);
  static const Color ratingGood = Color(0xFF10B981); // Emerald
  static const Color ratingGoodBg = Color(0x1F10B981);
  static const Color ratingEasy = Color(0xFF06B6D4); // Cyan
  static const Color ratingEasyBg = Color(0x1F06B6D4);

  // General status tokens
  static const Color success = ratingGood;
  static const Color warning = ratingHard;
  static const Color error = ratingAgain;
  static const Color info = ratingEasy;
}

/// Consistent spacing scale (4px baseline grid).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: xl,
    vertical: xl,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(xl);
  static const EdgeInsets compactCardPadding = EdgeInsets.all(lg);
}

/// Consistent border-radius tokens.
abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Typography tokens pairing Outfit (display), Plus Jakarta Sans (body),
/// and JetBrains Mono (numeric metrics and interval badges).
abstract final class AppTypography {
  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextTheme buildTextTheme() {
    final base = ThemeData.dark().textTheme;
    final bodyTheme = GoogleFonts.plusJakartaSansTextTheme(base);

    return bodyTheme.copyWith(
      displayLarge: GoogleFonts.outfit(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
        height: 1.15,
        color: AppColors.textPrimary,
      ),
      displayMedium: GoogleFonts.outfit(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.75,
        height: 1.2,
        color: AppColors.textPrimary,
      ),
      displaySmall: GoogleFonts.outfit(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        height: 1.25,
        color: AppColors.textPrimary,
      ),
      headlineLarge: GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.25,
        color: AppColors.textPrimary,
      ),
      headlineMedium: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.3,
        color: AppColors.textPrimary,
      ),
      headlineSmall: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
        height: 1.35,
        color: AppColors.textPrimary,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: AppColors.textPrimary,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: AppColors.textPrimary,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.4,
        color: AppColors.textSecondary,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: AppColors.textPrimary,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textSecondary,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.textTertiary,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: AppColors.textPrimary,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
        color: AppColors.textSecondary,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AppColors.textTertiary,
      ),
    );
  }
}

/// Theme extension carrying SM-2 rating semantic colors and custom surface tokens.
@immutable
class RecallThemeColors extends ThemeExtension<RecallThemeColors> {
  const RecallThemeColors({
    required this.cardSurface,
    required this.cardSurfaceFlipped,
    required this.cardBorder,
    required this.ratingAgain,
    required this.ratingAgainBg,
    required this.ratingHard,
    required this.ratingHardBg,
    required this.ratingGood,
    required this.ratingGoodBg,
    required this.ratingEasy,
    required this.ratingEasyBg,
  });

  final Color cardSurface;
  final Color cardSurfaceFlipped;
  final Color cardBorder;
  final Color ratingAgain;
  final Color ratingAgainBg;
  final Color ratingHard;
  final Color ratingHardBg;
  final Color ratingGood;
  final Color ratingGoodBg;
  final Color ratingEasy;
  final Color ratingEasyBg;

  static const RecallThemeColors dark = RecallThemeColors(
    cardSurface: AppColors.cardSurface,
    cardSurfaceFlipped: AppColors.cardSurfaceFlipped,
    cardBorder: AppColors.cardBorder,
    ratingAgain: AppColors.ratingAgain,
    ratingAgainBg: AppColors.ratingAgainBg,
    ratingHard: AppColors.ratingHard,
    ratingHardBg: AppColors.ratingHardBg,
    ratingGood: AppColors.ratingGood,
    ratingGoodBg: AppColors.ratingGoodBg,
    ratingEasy: AppColors.ratingEasy,
    ratingEasyBg: AppColors.ratingEasyBg,
  );

  @override
  RecallThemeColors copyWith({
    Color? cardSurface,
    Color? cardSurfaceFlipped,
    Color? cardBorder,
    Color? ratingAgain,
    Color? ratingAgainBg,
    Color? ratingHard,
    Color? ratingHardBg,
    Color? ratingGood,
    Color? ratingGoodBg,
    Color? ratingEasy,
    Color? ratingEasyBg,
  }) {
    return RecallThemeColors(
      cardSurface: cardSurface ?? this.cardSurface,
      cardSurfaceFlipped: cardSurfaceFlipped ?? this.cardSurfaceFlipped,
      cardBorder: cardBorder ?? this.cardBorder,
      ratingAgain: ratingAgain ?? this.ratingAgain,
      ratingAgainBg: ratingAgainBg ?? this.ratingAgainBg,
      ratingHard: ratingHard ?? this.ratingHard,
      ratingHardBg: ratingHardBg ?? this.ratingHardBg,
      ratingGood: ratingGood ?? this.ratingGood,
      ratingGoodBg: ratingGoodBg ?? this.ratingGoodBg,
      ratingEasy: ratingEasy ?? this.ratingEasy,
      ratingEasyBg: ratingEasyBg ?? this.ratingEasyBg,
    );
  }

  @override
  RecallThemeColors lerp(ThemeExtension<RecallThemeColors>? other, double t) {
    if (other is! RecallThemeColors) return this;
    return RecallThemeColors(
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      cardSurfaceFlipped: Color.lerp(
        cardSurfaceFlipped,
        other.cardSurfaceFlipped,
        t,
      )!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      ratingAgain: Color.lerp(ratingAgain, other.ratingAgain, t)!,
      ratingAgainBg: Color.lerp(ratingAgainBg, other.ratingAgainBg, t)!,
      ratingHard: Color.lerp(ratingHard, other.ratingHard, t)!,
      ratingHardBg: Color.lerp(ratingHardBg, other.ratingHardBg, t)!,
      ratingGood: Color.lerp(ratingGood, other.ratingGood, t)!,
      ratingGoodBg: Color.lerp(ratingGoodBg, other.ratingGoodBg, t)!,
      ratingEasy: Color.lerp(ratingEasy, other.ratingEasy, t)!,
      ratingEasyBg: Color.lerp(ratingEasyBg, other.ratingEasyBg, t)!,
    );
  }
}

/// RecallPod Material 3 dark theme configuration.
abstract final class AppTheme {
  static ThemeData get darkTheme {
    final textTheme = AppTypography.buildTextTheme();

    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryMuted,
      onPrimaryContainer: AppColors.primaryBright,
      secondary: AppColors.ratingEasy,
      onSecondary: AppColors.canvas,
      secondaryContainer: AppColors.ratingEasyBg,
      onSecondaryContainer: AppColors.ratingEasy,
      tertiary: AppColors.ratingGood,
      onTertiary: AppColors.canvas,
      tertiaryContainer: AppColors.ratingGoodBg,
      onTertiaryContainer: AppColors.ratingGood,
      error: AppColors.error,
      onError: AppColors.onPrimary,
      errorContainer: AppColors.ratingAgainBg,
      onErrorContainer: AppColors.ratingAgain,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerLowest: AppColors.canvas,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceElevated,
      surfaceContainerHigh: AppColors.surfaceHighest,
      surfaceContainerHighest: AppColors.cardSurfaceFlipped,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.cardBorder,
      outlineVariant: AppColors.divider,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.canvas,
      textTheme: textTheme,
      extensions: const <ThemeExtension<dynamic>>[
        RecallThemeColors.dark,
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
        surfaceTintColor: Colors.transparent,
        shape: const Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.surfaceHighest,
          disabledForegroundColor: AppColors.textTertiary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.cardBorder),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryBright,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.smAll,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceElevated,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textTertiary,
        ),
        labelStyle: textTheme.bodyMedium,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.primaryBright, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.xlAll,
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        titleTextStyle: textTheme.headlineMedium,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHighest,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceElevated,
        side: const BorderSide(color: AppColors.cardBorder),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.pillAll,
        ),
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceHighest,
          borderRadius: AppRadius.smAll,
          border: Border.all(color: AppColors.cardBorder),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: AppColors.textPrimary),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.surfaceHighest,
      ),
    );
  }
}

/// Convenience extension to access [RecallThemeColors] from [BuildContext].
extension RecallThemeContext on BuildContext {
  RecallThemeColors get recallColors =>
      Theme.of(this).extension<RecallThemeColors>() ?? RecallThemeColors.dark;
}
