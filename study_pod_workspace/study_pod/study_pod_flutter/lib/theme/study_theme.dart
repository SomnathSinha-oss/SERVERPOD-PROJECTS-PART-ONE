// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Core high-contrast dark-mode color tokens for StudyPod.
abstract final class StudyColors {
  // Surfaces (obsidian -> charcoal -> elevated slate)
  static const Color canvas = Color(0xFF0B0E14);
  static const Color surface = Color(0xFF121722);
  static const Color surfaceElevated = Color(0xFF181F2E);
  static const Color surfaceHover = Color(0xFF1E273A);

  // Borders
  static const Color border = Color(0xFF242D40);
  static const Color borderSubtle = Color(0xFF1C2434);
  static const Color borderStrong = Color(0xFF33405B);

  // Typography
  static const Color textPrimary = Color(0xFFE6ECF5);
  static const Color textSecondary = Color(0xFF9AA8BF);
  static const Color textMuted = Color(0xFF64738E);
  static const Color textInverse = Color(0xFF0B0E14);

  // Semantic accents
  /// Accepted answers, resolved badges, upvote highlights, and synced status.
  static const Color emerald = Color(0xFF00FF66);
  static const Color emeraldDim = Color(0xFF00C952);
  static const Color emeraldTint = Color(0x1A00FF66);
  static const Color emeraldBorder = Color(0x5900FF66);

  /// Downvotes, unresolved high-priority doubts, and delete actions.
  static const Color crimson = Color(0xFFFF0055);
  static const Color crimsonDim = Color(0xFFD10046);
  static const Color crimsonTint = Color(0x1AFF0055);
  static const Color crimsonBorder = Color(0x59FF0055);

  /// Reputation point deltas and pending sync status.
  static const Color amber = Color(0xFFFFB020);
  static const Color amberDim = Color(0xFFD9900B);
  static const Color amberTint = Color(0x1AFFB020);
  static const Color amberBorder = Color(0x59FFB020);

  /// LaTeX formula containers, subject tags, and active filters.
  static const Color cyan = Color(0xFF00D4FF);
  static const Color cyanDim = Color(0xFF00A8CC);
  static const Color cyanTint = Color(0x1A00D4FF);
  static const Color cyanBorder = Color(0x5900D4FF);

  // Formula / code container fill
  static const Color mathSurface = Color(0xFF0E1420);
}

/// Shared border radii and spacing constants.
abstract final class StudyRadii {
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 12;

  static final BorderRadius smAll = BorderRadius.circular(sm);
  static final BorderRadius mdAll = BorderRadius.circular(md);
  static final BorderRadius lgAll = BorderRadius.circular(lg);
}

/// Shared tabular monospace and academic reading typography styles.
abstract final class StudyTypography {
  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  /// Large vote score readout with tabular alignment.
  static TextStyle voteCount({
    Color color = StudyColors.textPrimary,
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w700,
  }) => GoogleFonts.jetBrainsMono(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: 1.1,
    letterSpacing: -0.3,
    fontFeatures: tabularFeatures,
  );

  /// Reputation score and delta readout with tabular alignment.
  static TextStyle reputation({
    Color color = StudyColors.amber,
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
  }) => GoogleFonts.jetBrainsMono(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: 1.1,
    letterSpacing: 0.1,
    fontFeatures: tabularFeatures,
  );

  /// Compact answer / question / accepted count style.
  static TextStyle answerCount({
    Color color = StudyColors.textSecondary,
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
  }) => GoogleFonts.jetBrainsMono(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: 1.1,
    fontFeatures: tabularFeatures,
  );

  /// Uppercase mono badge label (e.g. RESOLVED, SYNCED, PENDING, ECE).
  static TextStyle badge({
    Color color = StudyColors.textPrimary,
    double fontSize = 10.5,
    FontWeight fontWeight = FontWeight.w700,
  }) => GoogleFonts.jetBrainsMono(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: 1.0,
    letterSpacing: 0.7,
    fontFeatures: tabularFeatures,
  );

  /// Inline code and LaTeX source editor monospace style.
  static TextStyle monoCode({
    Color color = StudyColors.cyan,
    double fontSize = 13,
    double height = 1.5,
  }) => GoogleFonts.jetBrainsMono(
    color: color,
    fontSize: fontSize,
    height: height,
    fontFeatures: tabularFeatures,
  );

  /// Timestamp and metadata line style.
  static TextStyle meta({
    Color color = StudyColors.textMuted,
    double fontSize = 12,
  }) => GoogleFonts.jetBrainsMono(
    color: color,
    fontSize: fontSize,
    height: 1.25,
    fontFeatures: tabularFeatures,
  );
}

/// Reusable crisp 1px bordered container decorations for StudyPod widgets.
abstract final class StudyDecorations {
  static BoxDecoration panel({
    Color color = StudyColors.surface,
    Color borderColor = StudyColors.border,
    double radius = StudyRadii.md,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: 1),
  );

  static BoxDecoration elevatedPanel({
    Color borderColor = StudyColors.border,
    double radius = StudyRadii.md,
  }) => panel(
    color: StudyColors.surfaceElevated,
    borderColor: borderColor,
    radius: radius,
  );

  static BoxDecoration acceptedAnswer({double radius = StudyRadii.md}) =>
      BoxDecoration(
        color: StudyColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: StudyColors.emeraldBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1400FF66),
            blurRadius: 16,
            offset: Offset(0, 2),
          ),
        ],
      );

  static BoxDecoration latexBlock({double radius = StudyRadii.sm}) =>
      BoxDecoration(
        color: StudyColors.mathSurface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: StudyColors.cyanBorder, width: 1),
      );

  static BoxDecoration pill({
    required Color backgroundColor,
    required Color borderColor,
    double radius = StudyRadii.xs,
  }) => BoxDecoration(
    color: backgroundColor,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: 1),
  );
}

/// High-contrast dark academic Q&A theme builder for StudyPod.
abstract final class StudyTheme {
  static ThemeData get dark {
    final baseTextTheme = GoogleFonts.interTextTheme(
      ThemeData.dark(useMaterial3: true).textTheme,
    );

    final textTheme = baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall?.copyWith(
        color: StudyColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        color: StudyColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        color: StudyColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        color: StudyColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        color: StudyColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        color: StudyColors.textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        color: StudyColors.textPrimary,
        fontSize: 15,
        height: 1.55,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        color: StudyColors.textPrimary,
        fontSize: 14,
        height: 1.5,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        color: StudyColors.textSecondary,
        fontSize: 12.5,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.jetBrainsMono(
        color: StudyColors.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        fontFeatures: StudyTypography.tabularFeatures,
      ),
      labelMedium: GoogleFonts.jetBrainsMono(
        color: StudyColors.textSecondary,
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        fontFeatures: StudyTypography.tabularFeatures,
      ),
      labelSmall: GoogleFonts.jetBrainsMono(
        color: StudyColors.textMuted,
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        fontFeatures: StudyTypography.tabularFeatures,
      ),
    );

    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: StudyColors.cyan,
      onPrimary: StudyColors.textInverse,
      primaryContainer: StudyColors.cyanTint,
      onPrimaryContainer: StudyColors.cyan,
      secondary: StudyColors.emerald,
      onSecondary: StudyColors.textInverse,
      secondaryContainer: StudyColors.emeraldTint,
      onSecondaryContainer: StudyColors.emerald,
      tertiary: StudyColors.amber,
      onTertiary: StudyColors.textInverse,
      tertiaryContainer: StudyColors.amberTint,
      onTertiaryContainer: StudyColors.amber,
      error: StudyColors.crimson,
      onError: StudyColors.textPrimary,
      errorContainer: StudyColors.crimsonTint,
      onErrorContainer: StudyColors.crimson,
      surface: StudyColors.surface,
      onSurface: StudyColors.textPrimary,
      surfaceContainerLowest: StudyColors.canvas,
      surfaceContainerLow: StudyColors.surface,
      surfaceContainer: StudyColors.surface,
      surfaceContainerHigh: StudyColors.surfaceElevated,
      surfaceContainerHighest: StudyColors.surfaceHover,
      onSurfaceVariant: StudyColors.textSecondary,
      outline: StudyColors.border,
      outlineVariant: StudyColors.borderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: StudyColors.canvas,
      canvasColor: StudyColors.canvas,
      textTheme: textTheme,
      dividerColor: StudyColors.border,
      dividerTheme: const DividerThemeData(
        color: StudyColors.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: StudyColors.surface,
        foregroundColor: StudyColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: const Border(
          bottom: BorderSide(color: StudyColors.border, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: StudyColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: StudyRadii.mdAll,
          side: const BorderSide(color: StudyColors.border, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: StudyColors.surfaceElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: StudyRadii.lgAll,
          side: const BorderSide(color: StudyColors.borderStrong, width: 1),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: StudyColors.canvas,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        hintStyle: const TextStyle(
          color: StudyColors.textMuted,
          fontSize: 13.5,
        ),
        labelStyle: const TextStyle(color: StudyColors.textSecondary),
        floatingLabelStyle: const TextStyle(color: StudyColors.cyan),
        enabledBorder: OutlineInputBorder(
          borderRadius: StudyRadii.smAll,
          borderSide: const BorderSide(color: StudyColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: StudyRadii.smAll,
          borderSide: const BorderSide(color: StudyColors.cyan, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: StudyRadii.smAll,
          borderSide: const BorderSide(color: StudyColors.crimson, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: StudyRadii.smAll,
          borderSide: const BorderSide(color: StudyColors.crimson, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: StudyColors.surfaceElevated,
        selectedColor: StudyColors.cyanTint,
        disabledColor: StudyColors.surface,
        side: const BorderSide(color: StudyColors.border, width: 1),
        shape: RoundedRectangleBorder(borderRadius: StudyRadii.smAll),
        labelStyle: StudyTypography.badge(
          color: StudyColors.textSecondary,
          fontSize: 11,
        ),
        secondaryLabelStyle: StudyTypography.badge(
          color: StudyColors.cyan,
          fontSize: 11,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: StudyColors.cyan,
          foregroundColor: StudyColors.textInverse,
          elevation: 0,
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: StudyRadii.smAll),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: StudyColors.emerald,
          foregroundColor: StudyColors.textInverse,
          elevation: 0,
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: StudyRadii.smAll),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: StudyColors.textPrimary,
          side: const BorderSide(color: StudyColors.border, width: 1),
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: RoundedRectangleBorder(borderRadius: StudyRadii.smAll),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: StudyColors.cyan,
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(borderRadius: StudyRadii.smAll),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: StudyColors.textSecondary,
          shape: RoundedRectangleBorder(borderRadius: StudyRadii.smAll),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: StudyColors.surfaceElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: StudyRadii.mdAll,
          side: const BorderSide(color: StudyColors.border, width: 1),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: StudyColors.surfaceElevated,
          borderRadius: StudyRadii.smAll,
          border: Border.all(color: StudyColors.borderStrong, width: 1),
        ),
        textStyle: StudyTypography.meta(
          color: StudyColors.textPrimary,
          fontSize: 11.5,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: StudyColors.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: StudyRadii.mdAll,
          side: const BorderSide(color: StudyColors.borderStrong, width: 1),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: StudyColors.cyan,
        linearTrackColor: StudyColors.surfaceElevated,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(StudyColors.borderStrong),
        radius: const Radius.circular(StudyRadii.xs),
        thickness: WidgetStateProperty.all(6),
      ),
    );
  }
}
