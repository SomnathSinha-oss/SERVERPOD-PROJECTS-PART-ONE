// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// High-contrast dark-mode retail-terminal color palette for PosPod.
///
/// Surfaces step up from obsidian (`#0B0E14`) -> charcoal (`#121722`) ->
/// elevated (`#181F2E`), bounded by crisp 1px slate borders (`#242D40`).
/// Semantic neons are reserved strictly for operational signal:
/// - [emerald] (`#00FF66`): checkout CTAs, in-stock badges, revenue, synced
/// - [crimson] (`#FF0055`): out-of-stock / critical low-stock, void/remove
/// - [amber]   (`#FFB020`): low-stock warnings, pending sync
/// - [cyan]    (`#00D4FF`): barcode scanner focus rings, UPI/card badges
abstract final class PosColors {
  // Surfaces
  static const Color bgObsidian = Color(0xFF0B0E14);
  static const Color surfaceCharcoal = Color(0xFF121722);
  static const Color surfaceElevated = Color(0xFF181F2E);
  static const Color surfaceHover = Color(0xFF1F283B);

  // Borders
  static const Color border = Color(0xFF242D40);
  static const Color borderStrong = Color(0xFF334059);

  // Semantic accents
  static const Color emerald = Color(0xFF00FF66);
  static const Color emeraldDim = Color(0xFF00C950);
  static const Color crimson = Color(0xFFFF0055);
  static const Color amber = Color(0xFFFFB020);
  static const Color cyan = Color(0xFF00D4FF);

  // Text hierarchy
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textOnAccent = Color(0xFF06110A);
  static const Color textOnDanger = Color(0xFFFFFFFF);

  // Soft semantic surface tints (for badges, alert banners, row highlights)
  static Color get emeraldTint => emerald.withValues(alpha: 0.12);
  static Color get emeraldBorder => emerald.withValues(alpha: 0.35);
  static Color get crimsonTint => crimson.withValues(alpha: 0.14);
  static Color get crimsonBorder => crimson.withValues(alpha: 0.40);
  static Color get amberTint => amber.withValues(alpha: 0.14);
  static Color get amberBorder => amber.withValues(alpha: 0.40);
  static Color get cyanTint => cyan.withValues(alpha: 0.12);
  static Color get cyanBorder => cyan.withValues(alpha: 0.40);

  /// Resolves the stock indicator color for a SKU.
  ///
  /// - `<= 0`: [crimson] (out of stock)
  /// - `<= lowStockThreshold ~/ 2` or `<= 2`: [crimson] (critical low stock)
  /// - `<= lowStockThreshold`: [amber] (low stock warning)
  /// - otherwise: [emerald] (in stock)
  static Color stockStatus(int quantity, int lowStockThreshold) {
    if (quantity <= 0) return crimson;
    final criticalCutoff = lowStockThreshold <= 2
        ? 1
        : (lowStockThreshold ~/ 2);
    if (quantity <= criticalCutoff) return crimson;
    if (quantity <= lowStockThreshold) return amber;
    return emerald;
  }

  /// Resolves the badge color for a payment method (`cash`, `upi`, `card`).
  static Color paymentMethod(String method) {
    return switch (method.toLowerCase()) {
      'upi' || 'card' => cyan,
      'cash' => emerald,
      _ => textSecondary,
    };
  }
}

/// Compact spacing scale tailored for dense desktop/web POS terminals.
abstract final class PosSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Crisp, low-radius corner geometry for industrial terminal chrome.
abstract final class PosRadii {
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 10;
  static const double pill = 999;

  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius borderPill = BorderRadius.all(
    Radius.circular(pill),
  );
}

/// Tabular monospace & UI typography tokens for PosPod.
///
/// Offline-first safe: specifies system-grade fallback stacks so numbers and
/// barcodes stay crisply aligned with `tabular-nums` even with zero network.
abstract final class PosTypography {
  static const String uiFontFamily = 'Inter';
  static const List<String> uiFontFallback = <String>[
    'Segoe UI',
    'Roboto',
    'Helvetica Neue',
    'Arial',
    'sans-serif',
  ];

  static const String monoFontFamily = 'JetBrains Mono';
  static const List<String> monoFontFallback = <String>[
    'Cascadia Mono',
    'SFMono-Regular',
    'Consolas',
    'Liberation Mono',
    'Menlo',
    'monospace',
  ];

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Large KPI / invoice grand total display (tabular monospace).
  static const TextStyle totalHero = TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: monoFontFallback,
    fontFeatures: tabularFigures,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.8,
    color: PosColors.emerald,
  );

  /// Secondary KPI value (revenue, SKU count, tax total).
  static const TextStyle metricValue = TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: monoFontFallback,
    fontFeatures: tabularFigures,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.4,
    color: PosColors.textPrimary,
  );

  /// Price tag / line-item total.
  static const TextStyle price = TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: monoFontFallback,
    fontFeatures: tabularFigures,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: PosColors.textPrimary,
  );

  /// SKU code, barcode, and invoice number.
  static const TextStyle code = TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: monoFontFallback,
    fontFeatures: tabularFigures,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.4,
    color: PosColors.textSecondary,
  );

  /// Small tabular badge / stock quantity readout.
  static const TextStyle badgeMono = TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: monoFontFallback,
    fontFeatures: tabularFigures,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: 0.5,
    color: PosColors.textPrimary,
  );

  /// Helper to build a custom tabular monospace style for prices/codes/totals.
  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color color = PosColors.textPrimary,
    double letterSpacing = 0.0,
    double? height,
  }) {
    return TextStyle(
      fontFamily: monoFontFamily,
      fontFamilyFallback: monoFontFallback,
      fontFeatures: tabularFigures,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Base UI text theme paired with the dark retail-terminal palette.
  static TextTheme buildTextTheme() {
    return const TextTheme(
      displaySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: PosColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: PosColors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: PosColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: PosColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: PosColors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: PosColors.textSecondary,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: PosColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: PosColors.textSecondary,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 11,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: PosColors.textMuted,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: PosColors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: PosColors.textSecondary,
      ),
      labelSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontFamilyFallback: uiFontFallback,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
        color: PosColors.textMuted,
      ),
    );
  }
}

/// Reusable crisp 1px-bordered box decorations for PosPod surfaces.
abstract final class PosDecorations {
  static BoxDecoration panel({
    Color color = PosColors.surfaceCharcoal,
    Color borderColor = PosColors.border,
    BorderRadius borderRadius = PosRadii.borderMd,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: borderRadius,
      border: Border.all(color: borderColor, width: 1),
    );
  }

  static BoxDecoration elevatedPanel({
    Color color = PosColors.surfaceElevated,
    Color borderColor = PosColors.border,
    BorderRadius borderRadius = PosRadii.borderMd,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: borderRadius,
      border: Border.all(color: borderColor, width: 1),
    );
  }

  /// Barcode scanner container with neon cyan focus ring when active.
  static BoxDecoration scannerField({required bool isFocused}) {
    return BoxDecoration(
      color: PosColors.surfaceElevated,
      borderRadius: PosRadii.borderMd,
      border: Border.all(
        color: isFocused ? PosColors.cyan : PosColors.border,
        width: isFocused ? 1.5 : 1,
      ),
      boxShadow: isFocused
          ? [
              BoxShadow(
                color: PosColors.cyan.withValues(alpha: 0.18),
                blurRadius: 12,
                spreadRadius: 0,
              ),
            ]
          : null,
    );
  }

  /// Compact semantic badge/pill decoration (stock state, sync state, UPI/card).
  static BoxDecoration statusPill(Color accent) {
    return BoxDecoration(
      color: accent.withValues(alpha: 0.12),
      borderRadius: PosRadii.borderSm,
      border: Border.all(color: accent.withValues(alpha: 0.38), width: 1),
    );
  }
}

/// Custom [ThemeExtension] exposing PosPod's semantic tokens via `Theme.of`.
@immutable
class PosThemeTokens extends ThemeExtension<PosThemeTokens> {
  const PosThemeTokens({
    required this.bgObsidian,
    required this.surfaceCharcoal,
    required this.surfaceElevated,
    required this.border,
    required this.emerald,
    required this.crimson,
    required this.amber,
    required this.cyan,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.totalHero,
    required this.metricValue,
    required this.price,
    required this.code,
    required this.badgeMono,
  });

  final Color bgObsidian;
  final Color surfaceCharcoal;
  final Color surfaceElevated;
  final Color border;
  final Color emerald;
  final Color crimson;
  final Color amber;
  final Color cyan;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final TextStyle totalHero;
  final TextStyle metricValue;
  final TextStyle price;
  final TextStyle code;
  final TextStyle badgeMono;

  static const PosThemeTokens dark = PosThemeTokens(
    bgObsidian: PosColors.bgObsidian,
    surfaceCharcoal: PosColors.surfaceCharcoal,
    surfaceElevated: PosColors.surfaceElevated,
    border: PosColors.border,
    emerald: PosColors.emerald,
    crimson: PosColors.crimson,
    amber: PosColors.amber,
    cyan: PosColors.cyan,
    textPrimary: PosColors.textPrimary,
    textSecondary: PosColors.textSecondary,
    textMuted: PosColors.textMuted,
    totalHero: PosTypography.totalHero,
    metricValue: PosTypography.metricValue,
    price: PosTypography.price,
    code: PosTypography.code,
    badgeMono: PosTypography.badgeMono,
  );

  @override
  PosThemeTokens copyWith({
    Color? bgObsidian,
    Color? surfaceCharcoal,
    Color? surfaceElevated,
    Color? border,
    Color? emerald,
    Color? crimson,
    Color? amber,
    Color? cyan,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    TextStyle? totalHero,
    TextStyle? metricValue,
    TextStyle? price,
    TextStyle? code,
    TextStyle? badgeMono,
  }) {
    return PosThemeTokens(
      bgObsidian: bgObsidian ?? this.bgObsidian,
      surfaceCharcoal: surfaceCharcoal ?? this.surfaceCharcoal,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      emerald: emerald ?? this.emerald,
      crimson: crimson ?? this.crimson,
      amber: amber ?? this.amber,
      cyan: cyan ?? this.cyan,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      totalHero: totalHero ?? this.totalHero,
      metricValue: metricValue ?? this.metricValue,
      price: price ?? this.price,
      code: code ?? this.code,
      badgeMono: badgeMono ?? this.badgeMono,
    );
  }

  @override
  PosThemeTokens lerp(
    covariant ThemeExtension<PosThemeTokens>? other,
    double t,
  ) {
    if (other is! PosThemeTokens) return this;
    return PosThemeTokens(
      bgObsidian: Color.lerp(bgObsidian, other.bgObsidian, t)!,
      surfaceCharcoal: Color.lerp(surfaceCharcoal, other.surfaceCharcoal, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      crimson: Color.lerp(crimson, other.crimson, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      cyan: Color.lerp(cyan, other.cyan, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      totalHero: TextStyle.lerp(totalHero, other.totalHero, t)!,
      metricValue: TextStyle.lerp(metricValue, other.metricValue, t)!,
      price: TextStyle.lerp(price, other.price, t)!,
      code: TextStyle.lerp(code, other.code, t)!,
      badgeMono: TextStyle.lerp(badgeMono, other.badgeMono, t)!,
    );
  }
}

/// Convenience accessor for PosPod design tokens from any [BuildContext].
extension PosThemeContext on BuildContext {
  PosThemeTokens get posTheme =>
      Theme.of(this).extension<PosThemeTokens>() ?? PosThemeTokens.dark;
}

/// Builds the complete Material 3 dark-mode [ThemeData] for PosPod.
abstract final class PosTheme {
  static ThemeData dark() {
    final textTheme = PosTypography.buildTextTheme();

    const colorScheme = ColorScheme.dark(
      primary: PosColors.emerald,
      onPrimary: PosColors.textOnAccent,
      primaryContainer: Color(0xFF0A2E1A),
      onPrimaryContainer: PosColors.emerald,
      secondary: PosColors.cyan,
      onSecondary: PosColors.textOnAccent,
      secondaryContainer: Color(0xFF082633),
      onSecondaryContainer: PosColors.cyan,
      tertiary: PosColors.amber,
      onTertiary: PosColors.textOnAccent,
      tertiaryContainer: Color(0xFF2E220A),
      onTertiaryContainer: PosColors.amber,
      error: PosColors.crimson,
      onError: PosColors.textOnDanger,
      errorContainer: Color(0xFF330A1A),
      onErrorContainer: PosColors.crimson,
      surface: PosColors.surfaceCharcoal,
      onSurface: PosColors.textPrimary,
      surfaceContainerLowest: PosColors.bgObsidian,
      surfaceContainerLow: PosColors.bgObsidian,
      surfaceContainer: PosColors.surfaceCharcoal,
      surfaceContainerHigh: PosColors.surfaceElevated,
      surfaceContainerHighest: PosColors.surfaceHover,
      onSurfaceVariant: PosColors.textSecondary,
      outline: PosColors.border,
      outlineVariant: PosColors.borderStrong,
    );

    final baseBorder = OutlineInputBorder(
      borderRadius: PosRadii.borderSm,
      borderSide: const BorderSide(color: PosColors.border, width: 1),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PosColors.bgObsidian,
      canvasColor: PosColors.bgObsidian,
      cardColor: PosColors.surfaceCharcoal,
      dividerColor: PosColors.border,
      fontFamily: PosTypography.uiFontFamily,
      fontFamilyFallback: PosTypography.uiFontFallback,
      textTheme: textTheme,
      extensions: const <ThemeExtension<dynamic>>[PosThemeTokens.dark],
      appBarTheme: AppBarTheme(
        backgroundColor: PosColors.surfaceCharcoal,
        foregroundColor: PosColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: const Border(
          bottom: BorderSide(color: PosColors.border, width: 1),
        ),
      ),
      cardTheme: const CardThemeData(
        color: PosColors.surfaceCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: PosRadii.borderMd,
          side: BorderSide(color: PosColors.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: PosColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PosColors.surfaceElevated,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PosSpacing.md,
          vertical: PosSpacing.md,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: PosColors.textMuted),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: PosColors.textSecondary,
        ),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: PosColors.cyan,
        ),
        prefixIconColor: PosColors.textSecondary,
        suffixIconColor: PosColors.textSecondary,
        border: baseBorder,
        enabledBorder: baseBorder,
        focusedBorder: baseBorder.copyWith(
          borderSide: const BorderSide(color: PosColors.cyan, width: 1.5),
        ),
        errorBorder: baseBorder.copyWith(
          borderSide: const BorderSide(color: PosColors.crimson, width: 1),
        ),
        focusedErrorBorder: baseBorder.copyWith(
          borderSide: const BorderSide(color: PosColors.crimson, width: 1.5),
        ),
        disabledBorder: baseBorder.copyWith(
          borderSide: BorderSide(
            color: PosColors.border.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PosColors.emerald,
          foregroundColor: PosColors.textOnAccent,
          disabledBackgroundColor: PosColors.surfaceElevated,
          disabledForegroundColor: PosColors.textMuted,
          elevation: 0,
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(
            horizontal: PosSpacing.lg,
            vertical: PosSpacing.md,
          ),
          shape: const RoundedRectangleBorder(borderRadius: PosRadii.borderSm),
          textStyle: const TextStyle(
            fontFamily: PosTypography.uiFontFamily,
            fontFamilyFallback: PosTypography.uiFontFallback,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PosColors.emerald,
          foregroundColor: PosColors.textOnAccent,
          disabledBackgroundColor: PosColors.surfaceElevated,
          disabledForegroundColor: PosColors.textMuted,
          elevation: 0,
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(
            horizontal: PosSpacing.lg,
            vertical: PosSpacing.md,
          ),
          shape: const RoundedRectangleBorder(borderRadius: PosRadii.borderSm),
          textStyle: const TextStyle(
            fontFamily: PosTypography.uiFontFamily,
            fontFamilyFallback: PosTypography.uiFontFallback,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PosColors.textPrimary,
          backgroundColor: PosColors.surfaceCharcoal,
          side: const BorderSide(color: PosColors.border, width: 1),
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(
            horizontal: PosSpacing.lg,
            vertical: PosSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(borderRadius: PosRadii.borderSm),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PosColors.cyan,
          shape: const RoundedRectangleBorder(borderRadius: PosRadii.borderSm),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: PosColors.textSecondary,
          hoverColor: PosColors.surfaceHover,
          shape: const RoundedRectangleBorder(borderRadius: PosRadii.borderSm),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: PosColors.surfaceElevated,
        selectedColor: PosColors.cyanTint,
        disabledColor: PosColors.surfaceCharcoal,
        labelStyle: textTheme.labelMedium!,
        secondaryLabelStyle: textTheme.labelMedium!.copyWith(
          color: PosColors.cyan,
        ),
        side: const BorderSide(color: PosColors.border, width: 1),
        shape: const RoundedRectangleBorder(borderRadius: PosRadii.borderSm),
        padding: const EdgeInsets.symmetric(
          horizontal: PosSpacing.sm,
          vertical: PosSpacing.xs,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PosColors.surfaceCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: PosRadii.borderLg,
          side: BorderSide(color: PosColors.borderStrong, width: 1),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyLarge,
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(PosColors.surfaceElevated),
        dataRowColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PosColors.cyanTint;
          }
          if (states.contains(WidgetState.hovered)) {
            return PosColors.surfaceHover;
          }
          return PosColors.surfaceCharcoal;
        }),
        headingRowHeight: 40,
        dataRowMinHeight: 44,
        dataRowMaxHeight: 52,
        horizontalMargin: PosSpacing.md,
        columnSpacing: PosSpacing.lg,
        dividerThickness: 1,
        headingTextStyle: textTheme.labelMedium?.copyWith(
          color: PosColors.textSecondary,
          letterSpacing: 0.6,
        ),
        dataTextStyle: textTheme.bodyMedium?.copyWith(
          color: PosColors.textPrimary,
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: PosColors.surfaceCharcoal,
        indicatorColor: PosColors.emerald,
        selectedIconTheme: IconThemeData(color: PosColors.textOnAccent),
        unselectedIconTheme: IconThemeData(color: PosColors.textSecondary),
        selectedLabelTextStyle: TextStyle(
          fontFamily: PosTypography.uiFontFamily,
          fontFamilyFallback: PosTypography.uiFontFallback,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: PosColors.emerald,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: PosTypography.uiFontFamily,
          fontFamilyFallback: PosTypography.uiFontFallback,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: PosColors.textSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PosColors.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: PosColors.textPrimary,
        ),
        actionTextColor: PosColors.emerald,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: PosRadii.borderMd,
          side: BorderSide(color: PosColors.borderStrong, width: 1),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: PosColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: PosRadii.borderMd,
          side: BorderSide(color: PosColors.borderStrong, width: 1),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(color: PosColors.textPrimary),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: PosColors.surfaceElevated,
          borderRadius: PosRadii.borderSm,
          border: Border.all(color: PosColors.borderStrong, width: 1),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: PosColors.textPrimary),
        waitDuration: const Duration(milliseconds: 350),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PosColors.textOnAccent;
          }
          return PosColors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PosColors.emerald;
          }
          return PosColors.surfaceElevated;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PosColors.emerald;
          }
          return PosColors.borderStrong;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PosColors.emerald;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(PosColors.textOnAccent),
        side: const BorderSide(color: PosColors.borderStrong, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(
          PosColors.borderStrong.withValues(alpha: 0.8),
        ),
        radius: const Radius.circular(PosRadii.xs),
        thickness: WidgetStateProperty.all(6),
      ),
    );
  }
}
