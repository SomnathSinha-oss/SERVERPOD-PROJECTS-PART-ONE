// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Core color tokens for PantryPod's dark culinary-telemetry design system.
abstract final class PantryColors {
  // Obsidian & charcoal structural surfaces.
  static const Color canvas = Color(0xFF0B0E14);
  static const Color surface = Color(0xFF121722);
  static const Color surfaceElevated = Color(0xFF181F2E);
  static const Color border = Color(0xFF242D40);
  static const Color borderStrong = Color(0xFF334059);

  // High-contrast telemetry accents.
  /// In-stock pantry badges, primary actions, and synced status.
  static const Color emerald = Color(0xFF00FF66);
  static const Color emeraldContainer = Color(0xFF0A2A1A);

  /// Out-of-stock / expired alerts and destructive actions.
  static const Color crimson = Color(0xFFFF0055);
  static const Color crimsonContainer = Color(0xFF2E0B18);

  /// Low-stock warnings and pending sync indicators.
  static const Color amber = Color(0xFFFFB020);
  static const Color amberContainer = Color(0xFF2D2008);

  /// Serving-scale controls, multipliers, and active filter states.
  static const Color cyan = Color(0xFF00D4FF);
  static const Color cyanContainer = Color(0xFF072633);

  // High-contrast foreground inks.
  static const Color textPrimary = Color(0xFFF2F5FA);
  static const Color textSecondary = Color(0xFF9AA6BC);
  static const Color textMuted = Color(0xFF647189);
  static const Color inkOnAccent = Color(0xFF060A0F);

  /// Crisp 1px structural border used across panels, cards, and inputs.
  static const BorderSide hairlineBorder = BorderSide(
    color: border,
    width: 1,
  );
}

/// Tabular monospace and UI typography tokens for culinary telemetry.
abstract final class PantryTypography {
  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  /// Monospace text style with strict tabular figures for scaled ingredient
  /// quantities, timers, and pantry stock counts.
  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color color = PantryColors.textPrimary,
    double letterSpacing = 0.0,
    double? height,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: tabularFeatures,
    );
  }

  /// Large telemetry figure for serving multipliers and headline KPI counts.
  static TextStyle metric({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    Color color = PantryColors.textPrimary,
  }) {
    return mono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: -0.5,
      height: 1.1,
    );
  }

  /// Compact uppercase status badge label (e.g., IN STOCK, SYNCED, LOW).
  static TextStyle badge({
    double fontSize = 10.5,
    FontWeight fontWeight = FontWeight.w700,
    Color color = PantryColors.textPrimary,
  }) {
    return mono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: 0.8,
      height: 1.1,
    );
  }

  /// Base UI sans-serif text theme paired with the dark obsidian palette.
  static TextTheme buildTextTheme() {
    final base = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        color: PantryColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        color: PantryColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        color: PantryColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: PantryColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
      ),
      titleMedium: base.titleMedium?.copyWith(
        color: PantryColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: base.titleSmall?.copyWith(
        color: PantryColors.textSecondary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        color: PantryColors.textPrimary,
        height: 1.45,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        color: PantryColors.textSecondary,
        height: 1.4,
      ),
      bodySmall: base.bodySmall?.copyWith(
        color: PantryColors.textMuted,
        height: 1.35,
      ),
      labelLarge: mono(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: PantryColors.textPrimary,
        letterSpacing: 0.3,
      ),
      labelMedium: mono(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: PantryColors.textSecondary,
        letterSpacing: 0.4,
      ),
      labelSmall: badge(color: PantryColors.textMuted),
    );
  }
}

/// ThemeExtension exposing PantryPod's domain telemetry colors and mono styles.
@immutable
class PantrySemanticTheme extends ThemeExtension<PantrySemanticTheme> {
  const PantrySemanticTheme({
    required this.inStock,
    required this.inStockContainer,
    required this.outOfStock,
    required this.outOfStockContainer,
    required this.lowStock,
    required this.lowStockContainer,
    required this.scaleAccent,
    required this.scaleAccentContainer,
    required this.border,
    required this.surfaceElevated,
    required this.quantityStyle,
  });

  final Color inStock;
  final Color inStockContainer;
  final Color outOfStock;
  final Color outOfStockContainer;
  final Color lowStock;
  final Color lowStockContainer;
  final Color scaleAccent;
  final Color scaleAccentContainer;
  final Color border;
  final Color surfaceElevated;
  final TextStyle quantityStyle;

  static PantrySemanticTheme get dark => PantrySemanticTheme(
    inStock: PantryColors.emerald,
    inStockContainer: PantryColors.emeraldContainer,
    outOfStock: PantryColors.crimson,
    outOfStockContainer: PantryColors.crimsonContainer,
    lowStock: PantryColors.amber,
    lowStockContainer: PantryColors.amberContainer,
    scaleAccent: PantryColors.cyan,
    scaleAccentContainer: PantryColors.cyanContainer,
    border: PantryColors.border,
    surfaceElevated: PantryColors.surfaceElevated,
    quantityStyle: PantryTypography.mono(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: PantryColors.textPrimary,
    ),
  );

  @override
  PantrySemanticTheme copyWith({
    Color? inStock,
    Color? inStockContainer,
    Color? outOfStock,
    Color? outOfStockContainer,
    Color? lowStock,
    Color? lowStockContainer,
    Color? scaleAccent,
    Color? scaleAccentContainer,
    Color? border,
    Color? surfaceElevated,
    TextStyle? quantityStyle,
  }) {
    return PantrySemanticTheme(
      inStock: inStock ?? this.inStock,
      inStockContainer: inStockContainer ?? this.inStockContainer,
      outOfStock: outOfStock ?? this.outOfStock,
      outOfStockContainer: outOfStockContainer ?? this.outOfStockContainer,
      lowStock: lowStock ?? this.lowStock,
      lowStockContainer: lowStockContainer ?? this.lowStockContainer,
      scaleAccent: scaleAccent ?? this.scaleAccent,
      scaleAccentContainer: scaleAccentContainer ?? this.scaleAccentContainer,
      border: border ?? this.border,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      quantityStyle: quantityStyle ?? this.quantityStyle,
    );
  }

  @override
  PantrySemanticTheme lerp(
    covariant ThemeExtension<PantrySemanticTheme>? other,
    double t,
  ) {
    if (other is! PantrySemanticTheme) return this;
    return PantrySemanticTheme(
      inStock: Color.lerp(inStock, other.inStock, t)!,
      inStockContainer: Color.lerp(
        inStockContainer,
        other.inStockContainer,
        t,
      )!,
      outOfStock: Color.lerp(outOfStock, other.outOfStock, t)!,
      outOfStockContainer: Color.lerp(
        outOfStockContainer,
        other.outOfStockContainer,
        t,
      )!,
      lowStock: Color.lerp(lowStock, other.lowStock, t)!,
      lowStockContainer: Color.lerp(
        lowStockContainer,
        other.lowStockContainer,
        t,
      )!,
      scaleAccent: Color.lerp(scaleAccent, other.scaleAccent, t)!,
      scaleAccentContainer: Color.lerp(
        scaleAccentContainer,
        other.scaleAccentContainer,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      quantityStyle: TextStyle.lerp(quantityStyle, other.quantityStyle, t)!,
    );
  }
}

/// PantryPod's high-contrast dark-mode culinary-telemetry [ThemeData] builder.
abstract final class PantryTheme {
  static const double radiusSm = 6;
  static const double radiusMd = 10;
  static const double radiusLg = 14;

  static ThemeData dark() {
    final colorScheme = const ColorScheme.dark(
      brightness: Brightness.dark,
      primary: PantryColors.emerald,
      onPrimary: PantryColors.inkOnAccent,
      primaryContainer: PantryColors.emeraldContainer,
      onPrimaryContainer: PantryColors.emerald,
      secondary: PantryColors.cyan,
      onSecondary: PantryColors.inkOnAccent,
      secondaryContainer: PantryColors.cyanContainer,
      onSecondaryContainer: PantryColors.cyan,
      tertiary: PantryColors.amber,
      onTertiary: PantryColors.inkOnAccent,
      tertiaryContainer: PantryColors.amberContainer,
      onTertiaryContainer: PantryColors.amber,
      error: PantryColors.crimson,
      onError: PantryColors.textPrimary,
      errorContainer: PantryColors.crimsonContainer,
      onErrorContainer: PantryColors.crimson,
      surface: PantryColors.surface,
      onSurface: PantryColors.textPrimary,
      onSurfaceVariant: PantryColors.textSecondary,
      surfaceContainerLowest: PantryColors.canvas,
      surfaceContainerLow: PantryColors.surface,
      surfaceContainer: PantryColors.surface,
      surfaceContainerHigh: PantryColors.surfaceElevated,
      surfaceContainerHighest: Color(0xFF1F283B),
      outline: PantryColors.border,
      outlineVariant: PantryColors.border,
    );

    final textTheme = PantryTypography.buildTextTheme();
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMd),
      side: PantryColors.hairlineBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PantryColors.canvas,
      canvasColor: PantryColors.canvas,
      textTheme: textTheme,
      extensions: [PantrySemanticTheme.dark],
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      dividerColor: PantryColors.border,
      dividerTheme: const DividerThemeData(
        color: PantryColors.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: PantryColors.surface,
        foregroundColor: PantryColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: const Border(
          bottom: PantryColors.hairlineBorder,
        ),
      ),
      cardTheme: CardThemeData(
        color: PantryColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PantryColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: PantryColors.borderStrong, width: 1),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PantryColors.surfaceElevated,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: PantryColors.textMuted,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: PantryColors.textSecondary,
        ),
        floatingLabelStyle: PantryTypography.mono(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: PantryColors.cyan,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: PantryColors.hairlineBorder,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: PantryColors.hairlineBorder,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: PantryColors.cyan, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: PantryColors.crimson, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: PantryColors.crimson, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PantryColors.emerald,
          foregroundColor: PantryColors.inkOnAccent,
          disabledBackgroundColor: PantryColors.surfaceElevated,
          disabledForegroundColor: PantryColors.textMuted,
          elevation: 0,
          textStyle: PantryTypography.mono(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: PantryColors.inkOnAccent,
            letterSpacing: 0.4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PantryColors.emerald,
          foregroundColor: PantryColors.inkOnAccent,
          disabledBackgroundColor: PantryColors.surfaceElevated,
          disabledForegroundColor: PantryColors.textMuted,
          elevation: 0,
          textStyle: PantryTypography.mono(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: PantryColors.inkOnAccent,
            letterSpacing: 0.4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PantryColors.textPrimary,
          side: const BorderSide(color: PantryColors.borderStrong, width: 1),
          textStyle: PantryTypography.mono(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PantryColors.cyan,
          textStyle: PantryTypography.mono(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: PantryColors.cyan,
            letterSpacing: 0.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: PantryColors.surfaceElevated,
        selectedColor: PantryColors.cyanContainer,
        disabledColor: PantryColors.surface,
        secondarySelectedColor: PantryColors.cyanContainer,
        labelStyle: PantryTypography.mono(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: PantryColors.textSecondary,
        ),
        secondaryLabelStyle: PantryTypography.mono(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: PantryColors.cyan,
        ),
        side: PantryColors.hairlineBorder,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PantryColors.emerald;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(PantryColors.inkOnAccent),
        side: const BorderSide(color: PantryColors.borderStrong, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: PantryColors.cyan,
        inactiveTrackColor: PantryColors.border,
        thumbColor: PantryColors.cyan,
        overlayColor: PantryColors.cyan.withValues(alpha: 0.16),
        valueIndicatorColor: PantryColors.cyanContainer,
        valueIndicatorTextStyle: PantryTypography.mono(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: PantryColors.cyan,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: PantryColors.cyan,
        unselectedLabelColor: PantryColors.textSecondary,
        indicatorColor: PantryColors.cyan,
        dividerColor: PantryColors.border,
        labelStyle: PantryTypography.mono(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
        unselectedLabelStyle: PantryTypography.mono(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: PantryColors.surface,
        indicatorColor: PantryColors.emeraldContainer,
        selectedIconTheme: const IconThemeData(color: PantryColors.emerald),
        unselectedIconTheme: const IconThemeData(
          color: PantryColors.textSecondary,
        ),
        selectedLabelTextStyle: PantryTypography.mono(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: PantryColors.emerald,
        ),
        unselectedLabelTextStyle: PantryTypography.mono(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: PantryColors.textSecondary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: PantryColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: PantryColors.emeraldContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return PantryTypography.mono(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? PantryColors.emerald
                : PantryColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? PantryColors.emerald
                : PantryColors.textSecondary,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PantryColors.surfaceElevated,
        contentTextStyle: PantryTypography.mono(
          fontSize: 12.5,
          color: PantryColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          side: const BorderSide(color: PantryColors.borderStrong, width: 1),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: PantryColors.surfaceElevated,
          borderRadius: BorderRadius.circular(radiusSm),
          border: Border.fromBorderSide(PantryColors.hairlineBorder),
        ),
        textStyle: PantryTypography.mono(
          fontSize: 11.5,
          color: PantryColors.textPrimary,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: PantryColors.emerald,
        linearTrackColor: PantryColors.border,
        circularTrackColor: PantryColors.border,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: PantryColors.textSecondary,
        textColor: PantryColors.textPrimary,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: PantryColors.emerald,
        foregroundColor: PantryColors.inkOnAccent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
    );
  }
}

/// Convenience accessor for PantryPod's theme extension on [BuildContext].
extension PantryThemeContext on BuildContext {
  PantrySemanticTheme get pantryTheme =>
      Theme.of(this).extension<PantrySemanticTheme>() ??
      PantrySemanticTheme.dark;
}
