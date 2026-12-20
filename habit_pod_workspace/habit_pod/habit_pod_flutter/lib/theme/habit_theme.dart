// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Core color palette and surface tokens for HabitPod's high-contrast
/// dark-mode productivity interface.
abstract final class HabitPalette {
  // Surfaces & borders
  static const Color background = Color(0xFF0B0E14);
  static const Color surface = Color(0xFF131722);
  static const Color surfaceElevated = Color(0xFF181D2B);
  static const Color surfaceHover = Color(0xFF1E2435);
  static const Color border = Color(0xFF22293A);
  static const Color borderStrong = Color(0xFF2F384F);

  // Typography
  static const Color textPrimary = Color(0xFFE6EDF3);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textMuted = Color(0xFF636C7B);

  // Accent & semantic states
  static const Color emerald = Color(0xFF00FF66);
  static const Color emeraldMuted = Color(0xFF26A641);
  static const Color crimson = Color(0xFFFF0055);
  static const Color crimsonSurface = Color(0x22FF0055);
  static const Color cyan = Color(0xFF00D4FF);
  static const Color cyanSurface = Color(0x2200D4FF);
  static const Color amber = Color(0xFFFFB020);
  static const Color amberSurface = Color(0x22FFB020);

  // 5-level GitHub-style neon emerald heatmap scale
  static const Color heatmapLevel0 = Color(0xFF161B22);
  static const Color heatmapLevel1 = Color(0xFF0E4429);
  static const Color heatmapLevel2 = Color(0xFF006D32);
  static const Color heatmapLevel3 = Color(0xFF26A641);
  static const Color heatmapLevel4 = Color(0xFF00FF66);

  /// Ordered 5-step intensity scale from empty (0) to peak completion (4).
  static const List<Color> heatmapScale = <Color>[
    heatmapLevel0,
    heatmapLevel1,
    heatmapLevel2,
    heatmapLevel3,
    heatmapLevel4,
  ];

  /// Maps a discrete heatmap level (`0`..`4`) to its neon emerald color.
  /// Values outside the range are clamped.
  static Color heatmapColorForLevel(int level) {
    return heatmapScale[level.clamp(0, heatmapScale.length - 1)];
  }

  /// Maps a completion ratio (`0.0`..`1.0`) to the 5-level heatmap scale.
  /// Any strictly positive ratio below `0.25` maps to level 1 so partial
  /// progress remains visually distinct from an empty cell.
  static Color heatmapColorForRatio(double ratio, {bool isFrozen = false}) {
    if (isFrozen) return cyan;
    if (ratio <= 0) return heatmapLevel0;
    if (ratio < 0.25) return heatmapLevel1;
    if (ratio < 0.5) return heatmapLevel2;
    if (ratio < 1.0) return heatmapLevel3;
    return heatmapLevel4;
  }

  /// Parses a hex color string such as `#00FF66` or `00FF66`.
  /// Falls back to [emerald] if parsing fails.
  static Color parseHex(String hex, {Color fallback = emerald}) {
    final normalized = hex.trim().replaceFirst('#', '');
    if (normalized.length != 6 && normalized.length != 8) return fallback;
    final value = int.tryParse(
      normalized.length == 6 ? 'FF$normalized' : normalized,
      radix: 16,
    );
    return value == null ? fallback : Color(value);
  }
}

/// Semantic color extension attached to [ThemeData.extensions].
@immutable
class HabitColors extends ThemeExtension<HabitColors> {
  const HabitColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceHover,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.heatmapScale,
    required this.missedStreak,
    required this.missedStreakSurface,
    required this.freezeDay,
    required this.freezeDaySurface,
    required this.pendingSync,
    required this.pendingSyncSurface,
    required this.onlineSync,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceHover;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final List<Color> heatmapScale;
  final Color missedStreak;
  final Color missedStreakSurface;
  final Color freezeDay;
  final Color freezeDaySurface;
  final Color pendingSync;
  final Color pendingSyncSurface;
  final Color onlineSync;

  static const HabitColors dark = HabitColors(
    background: HabitPalette.background,
    surface: HabitPalette.surface,
    surfaceElevated: HabitPalette.surfaceElevated,
    surfaceHover: HabitPalette.surfaceHover,
    border: HabitPalette.border,
    borderStrong: HabitPalette.borderStrong,
    textPrimary: HabitPalette.textPrimary,
    textSecondary: HabitPalette.textSecondary,
    textMuted: HabitPalette.textMuted,
    heatmapScale: HabitPalette.heatmapScale,
    missedStreak: HabitPalette.crimson,
    missedStreakSurface: HabitPalette.crimsonSurface,
    freezeDay: HabitPalette.cyan,
    freezeDaySurface: HabitPalette.cyanSurface,
    pendingSync: HabitPalette.amber,
    pendingSyncSurface: HabitPalette.amberSurface,
    onlineSync: HabitPalette.emerald,
  );

  Color heatmapColor(int level) =>
      heatmapScale[level.clamp(0, heatmapScale.length - 1)];

  @override
  HabitColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceHover,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    List<Color>? heatmapScale,
    Color? missedStreak,
    Color? missedStreakSurface,
    Color? freezeDay,
    Color? freezeDaySurface,
    Color? pendingSync,
    Color? pendingSyncSurface,
    Color? onlineSync,
  }) {
    return HabitColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      heatmapScale: heatmapScale ?? this.heatmapScale,
      missedStreak: missedStreak ?? this.missedStreak,
      missedStreakSurface: missedStreakSurface ?? this.missedStreakSurface,
      freezeDay: freezeDay ?? this.freezeDay,
      freezeDaySurface: freezeDaySurface ?? this.freezeDaySurface,
      pendingSync: pendingSync ?? this.pendingSync,
      pendingSyncSurface: pendingSyncSurface ?? this.pendingSyncSurface,
      onlineSync: onlineSync ?? this.onlineSync,
    );
  }

  @override
  HabitColors lerp(covariant ThemeExtension<HabitColors>? other, double t) {
    if (other is! HabitColors) return this;
    return HabitColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      heatmapScale: List<Color>.generate(
        heatmapScale.length,
        (i) => Color.lerp(heatmapScale[i], other.heatmapScale[i], t)!,
      ),
      missedStreak: Color.lerp(missedStreak, other.missedStreak, t)!,
      missedStreakSurface: Color.lerp(
        missedStreakSurface,
        other.missedStreakSurface,
        t,
      )!,
      freezeDay: Color.lerp(freezeDay, other.freezeDay, t)!,
      freezeDaySurface: Color.lerp(
        freezeDaySurface,
        other.freezeDaySurface,
        t,
      )!,
      pendingSync: Color.lerp(pendingSync, other.pendingSync, t)!,
      pendingSyncSurface: Color.lerp(
        pendingSyncSurface,
        other.pendingSyncSurface,
        t,
      )!,
      onlineSync: Color.lerp(onlineSync, other.onlineSync, t)!,
    );
  }
}

/// Tabular monospace typography styles for streaks, ratios, dates, and heatmaps.
abstract final class HabitMetricsText {
  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle _mono({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = HabitPalette.textPrimary,
    double letterSpacing = -0.2,
    double height = 1.2,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: _tabular,
    );
  }

  /// Large KPI metric (e.g. `42d` current streak, `94.2%` completion rate).
  static TextStyle kpi({Color color = HabitPalette.textPrimary}) => _mono(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: -0.8,
    height: 1.1,
  );

  /// Medium metric used in habit cards and streak badges.
  static TextStyle value({Color color = HabitPalette.textPrimary}) => _mono(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: -0.3,
  );

  /// Compact counter, fraction (`3/4`), or heatmap legend label.
  static TextStyle label({Color color = HabitPalette.textSecondary}) => _mono(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: color,
    letterSpacing: 0.1,
  );

  /// Micro date key / sync badge caption.
  static TextStyle caption({Color color = HabitPalette.textMuted}) => _mono(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: color,
    letterSpacing: 0.2,
  );
}

/// HabitPod theme builder and convenience constants.
abstract final class HabitTheme {
  static const double radiusSm = 6;
  static const double radiusMd = 10;
  static const double radiusLg = 12;

  static const BorderSide hairlineBorder = BorderSide(
    color: HabitPalette.border,
    width: 1,
  );

  static const BorderSide focusedBorder = BorderSide(
    color: HabitPalette.emerald,
    width: 1,
  );

  /// Reusable crisp 1px bordered container decoration for dashboard cards.
  static BoxDecoration cardDecoration({
    Color color = HabitPalette.surface,
    Color borderColor = HabitPalette.border,
    double radius = radiusMd,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1),
      boxShadow: boxShadow,
    );
  }

  /// High-contrast dark-mode [ThemeData] tailored for Flutter Web.
  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: HabitPalette.emerald,
      onPrimary: HabitPalette.background,
      primaryContainer: HabitPalette.heatmapLevel1,
      onPrimaryContainer: HabitPalette.emerald,
      secondary: HabitPalette.cyan,
      onSecondary: HabitPalette.background,
      secondaryContainer: HabitPalette.cyanSurface,
      onSecondaryContainer: HabitPalette.cyan,
      tertiary: HabitPalette.amber,
      onTertiary: HabitPalette.background,
      tertiaryContainer: HabitPalette.amberSurface,
      onTertiaryContainer: HabitPalette.amber,
      error: HabitPalette.crimson,
      onError: HabitPalette.textPrimary,
      errorContainer: HabitPalette.crimsonSurface,
      onErrorContainer: HabitPalette.crimson,
      surface: HabitPalette.surface,
      onSurface: HabitPalette.textPrimary,
      onSurfaceVariant: HabitPalette.textSecondary,
      surfaceContainerLowest: HabitPalette.background,
      surfaceContainerLow: HabitPalette.surface,
      surfaceContainer: HabitPalette.surfaceElevated,
      surfaceContainerHigh: HabitPalette.surfaceHover,
      surfaceContainerHighest: HabitPalette.borderStrong,
      outline: HabitPalette.border,
      outlineVariant: HabitPalette.borderStrong,
    );

    final baseTextTheme =
        GoogleFonts.interTextTheme(
          ThemeData.dark(useMaterial3: true).textTheme,
        ).apply(
          bodyColor: HabitPalette.textPrimary,
          displayColor: HabitPalette.textPrimary,
        );

    final textTheme = baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 14,
        color: HabitPalette.textPrimary,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 13,
        color: HabitPalette.textSecondary,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelSmall: baseTextTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: HabitPalette.textMuted,
        letterSpacing: 0.3,
      ),
    );

    final shapeMd = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMd),
      side: hairlineBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: HabitPalette.background,
      canvasColor: HabitPalette.background,
      dividerColor: HabitPalette.border,
      textTheme: textTheme,
      extensions: const <ThemeExtension<dynamic>>[HabitColors.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: HabitPalette.background,
        foregroundColor: HabitPalette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        shape: Border(bottom: hairlineBorder),
      ),
      cardTheme: CardThemeData(
        color: HabitPalette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: shapeMd,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: HabitPalette.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: HabitPalette.borderStrong, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: HabitPalette.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: HabitPalette.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        hintStyle: const TextStyle(color: HabitPalette.textMuted),
        labelStyle: const TextStyle(color: HabitPalette.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: hairlineBorder,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: hairlineBorder,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: focusedBorder,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: HabitPalette.crimson, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: HabitPalette.crimson, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HabitPalette.emerald,
          foregroundColor: HabitPalette.background,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HabitPalette.emerald,
          foregroundColor: HabitPalette.background,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HabitPalette.textPrimary,
          backgroundColor: HabitPalette.surface,
          side: hairlineBorder,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: HabitPalette.textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: HabitPalette.surfaceElevated,
        selectedColor: HabitPalette.heatmapLevel1,
        disabledColor: HabitPalette.surface,
        labelStyle: textTheme.labelSmall?.copyWith(
          color: HabitPalette.textPrimary,
        ),
        secondaryLabelStyle: textTheme.labelSmall?.copyWith(
          color: HabitPalette.emerald,
        ),
        side: hairlineBorder,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: HabitPalette.surfaceElevated,
          borderRadius: BorderRadius.circular(radiusSm),
          border: Border.all(color: HabitPalette.borderStrong, width: 1),
        ),
        textStyle: HabitMetricsText.caption(color: HabitPalette.textPrimary),
        waitDuration: const Duration(milliseconds: 250),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: HabitPalette.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: HabitPalette.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          side: const BorderSide(color: HabitPalette.borderStrong, width: 1),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(HabitPalette.borderStrong),
        radius: const Radius.circular(4),
        thickness: WidgetStateProperty.all(6),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: HabitPalette.surface,
        indicatorColor: HabitPalette.heatmapLevel1,
        selectedIconTheme: IconThemeData(color: HabitPalette.emerald),
        unselectedIconTheme: IconThemeData(color: HabitPalette.textSecondary),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: HabitPalette.surfaceElevated,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          side: const BorderSide(color: HabitPalette.borderStrong, width: 1),
        ),
      ),
    );
  }
}

/// Convenience getter for accessing [HabitColors] from a [BuildContext].
extension HabitThemeContext on BuildContext {
  HabitColors get habitColors =>
      Theme.of(this).extension<HabitColors>() ?? HabitColors.dark;
}
