// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Core color palette for QuantPod's dark quantitative terminal UI.
abstract final class QuantColors {
  /// Primary terminal canvas background (deep obsidian).
  static const Color obsidian = Color(0xFF0B0E14);

  /// Secondary panel and card surface (charcoal).
  static const Color charcoal = Color(0xFF121722);

  /// Elevated interactive surface, table header, and input background.
  static const Color slate = Color(0xFF181F2E);

  /// Crisp 1px structural hairline border.
  static const Color border = Color(0xFF242D40);

  /// Highlighted border for focused inputs or active panels.
  static const Color borderStrong = Color(0xFF34415C);

  /// Primary high-contrast foreground text.
  static const Color textPrimary = Color(0xFFE6EDF6);

  /// Secondary supporting labels and axis legends.
  static const Color textSecondary = Color(0xFF94A3B8);

  /// Muted metadata, gridlines, and inactive controls.
  static const Color textMuted = Color(0xFF64748B);

  /// Positive returns, profit trades, equity curve line, and synced status.
  static const Color emerald = Color(0xFF00FF66);
  static const Color emeraldDim = Color(0x1A00FF66);
  static const Color emeraldBorder = Color(0x4D00FF66);

  /// Drawdowns, loss trades, and stop-loss triggers.
  static const Color crimson = Color(0xFFFF0055);
  static const Color crimsonDim = Color(0x1AFF0055);
  static const Color crimsonBorder = Color(0x4DFF0055);

  /// Pending sync, benchmark overlay, and parameter warnings.
  static const Color amber = Color(0xFFFFB020);
  static const Color amberDim = Color(0x1AFFB020);
  static const Color amberBorder = Color(0x4DFFB020);

  /// Active datasets, strategy badges, and chart crosshairs.
  static const Color cyan = Color(0xFF00D4FF);
  static const Color cyanDim = Color(0x1A00D4FF);
  static const Color cyanBorder = Color(0x4D00D4FF);
}

/// Tabular monospace and quantitative terminal typography helpers.
abstract final class QuantTypography {
  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const List<String> _monoFallbacks = <String>[
    'JetBrains Mono',
    'Fira Code',
    'Consolas',
    'SF Mono',
    'monospace',
  ];

  static const List<String> _sansFallbacks = <String>[
    'Inter',
    'Segoe UI',
    'Roboto',
    'sans-serif',
  ];

  /// Builds a tabular-figure monospace [TextStyle] for numeric readouts,
  /// prices, PnL, percentages, Sharpe ratios, and trade timestamps.
  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color color = QuantColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontFamily: 'JetBrains Mono',
        fontFamilyFallback: _monoFallbacks,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        fontFeatures: tabularFeatures,
      );
    }
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    ).copyWith(
      fontFamilyFallback: _monoFallbacks,
      fontFeatures: tabularFeatures,
    );
  }

  /// Builds a clean sans-serif [TextStyle] for navigation, headings, and labels.
  static TextStyle sans({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color color = QuantColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: _sansFallbacks,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    ).copyWith(
      fontFamilyFallback: _sansFallbacks,
    );
  }

  static TextStyle get kpiValue => mono(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.4,
  );

  static TextStyle get metricValue => mono(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static TextStyle get price => mono(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.25,
  );

  static TextStyle get timestamp => mono(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: QuantColors.textSecondary,
    height: 1.25,
  );

  static TextStyle get tableHeader => mono(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: QuantColors.textSecondary,
    letterSpacing: 0.7,
    height: 1.2,
  );

  static TextStyle get badge => mono(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    height: 1.1,
  );

  static TextStyle get panelTitle => sans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.25,
  );

  static TextStyle get labelMuted => sans(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: QuantColors.textSecondary,
    letterSpacing: 0.3,
    height: 1.2,
  );

  /// Maps a signed numeric metric to emerald (positive), crimson (negative),
  /// or secondary muted gray (zero).
  static Color pnlColor(num value) {
    if (value > 0) return QuantColors.emerald;
    if (value < 0) return QuantColors.crimson;
    return QuantColors.textSecondary;
  }
}

/// Reusable terminal container and badge decorations with crisp 1px borders.
abstract final class QuantDecorations {
  static BoxDecoration panel({
    Color color = QuantColors.charcoal,
    Color borderColor = QuantColors.border,
    double radius = 8,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1),
    );
  }

  static BoxDecoration pill({
    required Color backgroundColor,
    required Color borderColor,
    double radius = 4,
  }) {
    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1),
    );
  }
}

/// Theme extension exposing QuantPod semantic terminal tokens via [ThemeData].
@immutable
class QuantTerminalPalette extends ThemeExtension<QuantTerminalPalette> {
  const QuantTerminalPalette({
    required this.obsidian,
    required this.charcoal,
    required this.slate,
    required this.border,
    required this.emerald,
    required this.crimson,
    required this.amber,
    required this.cyan,
    required this.textMuted,
  });

  final Color obsidian;
  final Color charcoal;
  final Color slate;
  final Color border;
  final Color emerald;
  final Color crimson;
  final Color amber;
  final Color cyan;
  final Color textMuted;

  static const QuantTerminalPalette dark = QuantTerminalPalette(
    obsidian: QuantColors.obsidian,
    charcoal: QuantColors.charcoal,
    slate: QuantColors.slate,
    border: QuantColors.border,
    emerald: QuantColors.emerald,
    crimson: QuantColors.crimson,
    amber: QuantColors.amber,
    cyan: QuantColors.cyan,
    textMuted: QuantColors.textMuted,
  );

  @override
  QuantTerminalPalette copyWith({
    Color? obsidian,
    Color? charcoal,
    Color? slate,
    Color? border,
    Color? emerald,
    Color? crimson,
    Color? amber,
    Color? cyan,
    Color? textMuted,
  }) {
    return QuantTerminalPalette(
      obsidian: obsidian ?? this.obsidian,
      charcoal: charcoal ?? this.charcoal,
      slate: slate ?? this.slate,
      border: border ?? this.border,
      emerald: emerald ?? this.emerald,
      crimson: crimson ?? this.crimson,
      amber: amber ?? this.amber,
      cyan: cyan ?? this.cyan,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  QuantTerminalPalette lerp(
    covariant ThemeExtension<QuantTerminalPalette>? other,
    double t,
  ) {
    if (other is! QuantTerminalPalette) return this;
    return QuantTerminalPalette(
      obsidian: Color.lerp(obsidian, other.obsidian, t) ?? obsidian,
      charcoal: Color.lerp(charcoal, other.charcoal, t) ?? charcoal,
      slate: Color.lerp(slate, other.slate, t) ?? slate,
      border: Color.lerp(border, other.border, t) ?? border,
      emerald: Color.lerp(emerald, other.emerald, t) ?? emerald,
      crimson: Color.lerp(crimson, other.crimson, t) ?? crimson,
      amber: Color.lerp(amber, other.amber, t) ?? amber,
      cyan: Color.lerp(cyan, other.cyan, t) ?? cyan,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
    );
  }
}

/// High-contrast dark-mode quantitative terminal [ThemeData] for QuantPod.
abstract final class QuantTheme {
  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: QuantColors.cyan,
      onPrimary: QuantColors.obsidian,
      primaryContainer: QuantColors.slate,
      onPrimaryContainer: QuantColors.cyan,
      secondary: QuantColors.emerald,
      onSecondary: QuantColors.obsidian,
      secondaryContainer: QuantColors.emeraldDim,
      onSecondaryContainer: QuantColors.emerald,
      tertiary: QuantColors.amber,
      onTertiary: QuantColors.obsidian,
      tertiaryContainer: QuantColors.amberDim,
      onTertiaryContainer: QuantColors.amber,
      error: QuantColors.crimson,
      onError: QuantColors.textPrimary,
      errorContainer: QuantColors.crimsonDim,
      onErrorContainer: QuantColors.crimson,
      surface: QuantColors.charcoal,
      onSurface: QuantColors.textPrimary,
      surfaceContainerLowest: QuantColors.obsidian,
      surfaceContainerLow: QuantColors.charcoal,
      surfaceContainer: QuantColors.slate,
      surfaceContainerHigh: QuantColors.slate,
      surfaceContainerHighest: Color(0xFF1F283B),
      onSurfaceVariant: QuantColors.textSecondary,
      outline: QuantColors.border,
      outlineVariant: QuantColors.border,
    );

    final baseTextTheme = ThemeData.dark().textTheme;
    final seededTextTheme = GoogleFonts.config.allowRuntimeFetching
        ? GoogleFonts.interTextTheme(baseTextTheme)
        : baseTextTheme;
    final textTheme = seededTextTheme.copyWith(
      headlineLarge: QuantTypography.mono(
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: QuantTypography.mono(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: QuantTypography.sans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: QuantTypography.sans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: QuantTypography.panelTitle,
      titleSmall: QuantTypography.sans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: QuantColors.textSecondary,
      ),
      bodyLarge: QuantTypography.sans(fontSize: 14),
      bodyMedium: QuantTypography.sans(fontSize: 13),
      bodySmall: QuantTypography.sans(
        fontSize: 12,
        color: QuantColors.textSecondary,
      ),
      labelLarge: QuantTypography.mono(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: QuantTypography.tableHeader,
      labelSmall: QuantTypography.mono(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: QuantColors.textMuted,
      ),
    );

    final borderShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: const BorderSide(color: QuantColors.border, width: 1),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: QuantColors.obsidian,
      canvasColor: QuantColors.obsidian,
      dividerColor: QuantColors.border,
      textTheme: textTheme,
      extensions: const <ThemeExtension<dynamic>>[
        QuantTerminalPalette.dark,
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: QuantColors.charcoal,
        foregroundColor: QuantColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: QuantTypography.panelTitle.copyWith(fontSize: 15),
        shape: const Border(
          bottom: BorderSide(color: QuantColors.border, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: QuantColors.charcoal,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: borderShape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: QuantColors.charcoal,
        elevation: 0,
        shape: borderShape,
        titleTextStyle: QuantTypography.panelTitle.copyWith(fontSize: 16),
      ),
      dividerTheme: const DividerThemeData(
        color: QuantColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: QuantColors.slate,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        labelStyle: QuantTypography.sans(
          fontSize: 12,
          color: QuantColors.textSecondary,
        ),
        hintStyle: QuantTypography.mono(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: QuantColors.textMuted,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: QuantColors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: QuantColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: QuantColors.cyan, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: QuantColors.crimson, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: QuantColors.crimson, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: QuantColors.cyan,
          foregroundColor: QuantColors.obsidian,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: QuantTypography.mono(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: QuantColors.obsidian,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: QuantColors.textPrimary,
          backgroundColor: QuantColors.slate,
          side: const BorderSide(color: QuantColors.border, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: QuantTypography.mono(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: QuantColors.cyan,
          textStyle: QuantTypography.mono(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: QuantColors.cyan,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: QuantColors.slate,
        selectedColor: QuantColors.cyanDim,
        side: const BorderSide(color: QuantColors.border, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        labelStyle: QuantTypography.badge,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: QuantColors.cyan,
        unselectedLabelColor: QuantColors.textSecondary,
        indicatorColor: QuantColors.cyan,
        dividerColor: QuantColors.border,
        labelStyle: QuantTypography.mono(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: QuantTypography.mono(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(QuantColors.slate),
        dataRowColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return QuantColors.slate.withValues(alpha: 0.7);
          }
          return QuantColors.charcoal;
        }),
        headingTextStyle: QuantTypography.tableHeader,
        dataTextStyle: QuantTypography.price,
        dividerThickness: 1,
        headingRowHeight: 36,
        dataRowMinHeight: 34,
        dataRowMaxHeight: 40,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: QuantDecorations.panel(
          color: QuantColors.slate,
          borderColor: QuantColors.cyanBorder,
          radius: 6,
        ),
        textStyle: QuantTypography.mono(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: QuantColors.slate,
        contentTextStyle: QuantTypography.sans(
          fontSize: 13,
          color: QuantColors.textPrimary,
        ),
        shape: borderShape,
        behavior: SnackBarBehavior.floating,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(QuantColors.borderStrong),
        trackColor: WidgetStateProperty.all(QuantColors.obsidian),
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(3),
      ),
    );
  }
}
