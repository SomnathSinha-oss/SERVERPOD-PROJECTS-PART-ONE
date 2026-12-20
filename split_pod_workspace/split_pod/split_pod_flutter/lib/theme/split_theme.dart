// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Core color tokens for SplitPod's high-contrast obsidian dark finance theme.
abstract final class SplitColors {
  /// Primary app canvas background (deep obsidian).
  static const Color obsidian = Color(0xFF0B0E14);

  /// Recessed panel / sidebar / input background.
  static const Color surfaceRecessed = Color(0xFF0F131C);

  /// Primary card and modal surface (deep charcoal).
  static const Color surface = Color(0xFF131722);

  /// Hovered / elevated interactive surface.
  static const Color surfaceElevated = Color(0xFF191F2E);

  /// Crisp 1px structural border.
  static const Color border = Color(0xFF22293A);

  /// Focused or hovered border accent.
  static const Color borderStrong = Color(0xFF34405A);

  /// Primary high-contrast foreground text.
  static const Color textPrimary = Color(0xFFF3F6FC);

  /// Secondary body / metadata text.
  static const Color textSecondary = Color(0xFF98A4BC);

  /// Subtle labels, hints, and inactive icons.
  static const Color textMuted = Color(0xFF64708A);

  /// Positive / owed-to-you balance accent (neon emerald).
  static const Color emerald = Color(0xFF00FF66);
  static const Color emeraldSoft = Color(0x1F00FF66);
  static const Color emeraldBorder = Color(0x5200FF66);

  /// Debt / you-owe balance accent (neon crimson).
  static const Color crimson = Color(0xFFFF0055);
  static const Color crimsonSoft = Color(0x1FFF0055);
  static const Color crimsonBorder = Color(0x52FF0055);

  /// Pending offline sync / warning accent (amber).
  static const Color amber = Color(0xFFFFB020);
  static const Color amberSoft = Color(0x1FFFB020);
  static const Color amberBorder = Color(0x52FFB020);

  /// Neutral interactive / info accent (electric slate-cyan).
  static const Color info = Color(0xFF38BDF8);
  static const Color infoSoft = Color(0x1F38BDF8);

  /// Deterministic member avatar palette tuned for obsidian contrast.
  static const List<Color> avatarPalette = [
    Color(0xFF00FF66),
    Color(0xFF38BDF8),
    Color(0xFFA78BFA),
    Color(0xFFFFB020),
    Color(0xFFFB7185),
    Color(0xFF2DD4BF),
    Color(0xFFF97316),
    Color(0xFFE879F9),
  ];

  /// Returns the semantic balance color for a signed amount in minor units.
  ///
  /// Positive = owed to you ([emerald]), negative = you owe ([crimson]),
  /// zero = settled ([textSecondary]).
  static Color balanceColor(int cents) {
    if (cents > 0) return emerald;
    if (cents < 0) return crimson;
    return textSecondary;
  }

  /// Returns a translucent tint matching the sign of [cents].
  static Color balanceTint(int cents) {
    if (cents > 0) return emeraldSoft;
    if (cents < 0) return crimsonSoft;
    return surfaceElevated;
  }
}

/// Consistent spacing constants across web dashboards and compact sheets.
abstract final class SplitSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Consistent corner radii for crisp financial terminals.
abstract final class SplitRadii {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius inputRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

/// Tabular monospace typography helpers for currency amounts and ledgers.
abstract final class SplitTypography {
  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
    FontFeature.liningFigures(),
  ];

  /// Returns a JetBrains Mono [TextStyle] with strict tabular numerals.
  static TextStyle mono({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color color = SplitColors.textPrimary,
    double letterSpacing = -0.3,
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

  /// Large KPI / hero balance figure.
  static TextStyle heroAmount({Color color = SplitColors.textPrimary}) => mono(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: -1.0,
    height: 1.15,
  );

  /// Card header or summary balance figure.
  static TextStyle cardAmount({Color color = SplitColors.textPrimary}) => mono(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: -0.5,
    height: 1.2,
  );

  /// Ledger row or inline amount.
  static TextStyle rowAmount({Color color = SplitColors.textPrimary}) => mono(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: -0.2,
    height: 1.25,
  );

  /// Compact chip or badge numeric figure.
  static TextStyle badgeAmount({Color color = SplitColors.textPrimary}) => mono(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0,
    height: 1.2,
  );
}

/// Semantic finance color extension attached to [ThemeData].
@immutable
class SplitThemeExtension extends ThemeExtension<SplitThemeExtension> {
  const SplitThemeExtension({
    required this.obsidian,
    required this.surfaceRecessed,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.borderStrong,
    required this.emerald,
    required this.emeraldSoft,
    required this.crimson,
    required this.crimsonSoft,
    required this.amber,
    required this.amberSoft,
    required this.info,
    required this.infoSoft,
    required this.textMuted,
  });

  final Color obsidian;
  final Color surfaceRecessed;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color borderStrong;
  final Color emerald;
  final Color emeraldSoft;
  final Color crimson;
  final Color crimsonSoft;
  final Color amber;
  final Color amberSoft;
  final Color info;
  final Color infoSoft;
  final Color textMuted;

  static const SplitThemeExtension dark = SplitThemeExtension(
    obsidian: SplitColors.obsidian,
    surfaceRecessed: SplitColors.surfaceRecessed,
    surface: SplitColors.surface,
    surfaceElevated: SplitColors.surfaceElevated,
    border: SplitColors.border,
    borderStrong: SplitColors.borderStrong,
    emerald: SplitColors.emerald,
    emeraldSoft: SplitColors.emeraldSoft,
    crimson: SplitColors.crimson,
    crimsonSoft: SplitColors.crimsonSoft,
    amber: SplitColors.amber,
    amberSoft: SplitColors.amberSoft,
    info: SplitColors.info,
    infoSoft: SplitColors.infoSoft,
    textMuted: SplitColors.textMuted,
  );

  @override
  SplitThemeExtension copyWith({
    Color? obsidian,
    Color? surfaceRecessed,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? borderStrong,
    Color? emerald,
    Color? emeraldSoft,
    Color? crimson,
    Color? crimsonSoft,
    Color? amber,
    Color? amberSoft,
    Color? info,
    Color? infoSoft,
    Color? textMuted,
  }) {
    return SplitThemeExtension(
      obsidian: obsidian ?? this.obsidian,
      surfaceRecessed: surfaceRecessed ?? this.surfaceRecessed,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      emerald: emerald ?? this.emerald,
      emeraldSoft: emeraldSoft ?? this.emeraldSoft,
      crimson: crimson ?? this.crimson,
      crimsonSoft: crimsonSoft ?? this.crimsonSoft,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  SplitThemeExtension lerp(covariant SplitThemeExtension? other, double t) {
    if (other is! SplitThemeExtension) return this;
    return SplitThemeExtension(
      obsidian: Color.lerp(obsidian, other.obsidian, t)!,
      surfaceRecessed: Color.lerp(surfaceRecessed, other.surfaceRecessed, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldSoft: Color.lerp(emeraldSoft, other.emeraldSoft, t)!,
      crimson: Color.lerp(crimson, other.crimson, t)!,
      crimsonSoft: Color.lerp(crimsonSoft, other.crimsonSoft, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

/// Convenience accessor for SplitPod semantic colors.
extension SplitThemeContext on BuildContext {
  SplitThemeExtension get splitColors =>
      Theme.of(this).extension<SplitThemeExtension>() ??
      SplitThemeExtension.dark;
}

/// Reusable decorations for crisp 1px-bordered financial cards and badges.
abstract final class SplitDecorations {
  static BoxDecoration card({
    Color color = SplitColors.surface,
    Color borderColor = SplitColors.border,
    double radius = SplitRadii.md,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1),
    );
  }

  static BoxDecoration statusPill({
    required Color background,
    required Color borderColor,
  }) {
    return BoxDecoration(
      color: background,
      borderRadius: SplitRadii.pillRadius,
      border: Border.all(color: borderColor, width: 1),
    );
  }
}

/// SplitPod Material 3 dark theme factory.
abstract final class SplitTheme {
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: SplitColors.emerald,
      onPrimary: SplitColors.obsidian,
      primaryContainer: SplitColors.emeraldSoft,
      onPrimaryContainer: SplitColors.emerald,
      secondary: SplitColors.info,
      onSecondary: SplitColors.obsidian,
      secondaryContainer: SplitColors.infoSoft,
      onSecondaryContainer: SplitColors.info,
      tertiary: SplitColors.amber,
      onTertiary: SplitColors.obsidian,
      error: SplitColors.crimson,
      onError: SplitColors.textPrimary,
      errorContainer: SplitColors.crimsonSoft,
      onErrorContainer: SplitColors.crimson,
      surface: SplitColors.surface,
      onSurface: SplitColors.textPrimary,
      onSurfaceVariant: SplitColors.textSecondary,
      surfaceContainerLowest: SplitColors.obsidian,
      surfaceContainerLow: SplitColors.surfaceRecessed,
      surfaceContainer: SplitColors.surface,
      surfaceContainerHigh: SplitColors.surfaceElevated,
      surfaceContainerHighest: Color(0xFF202738),
      outline: SplitColors.border,
      outlineVariant: SplitColors.border,
    );

    final baseTextTheme = GoogleFonts.interTextTheme(
      ThemeData.dark(useMaterial3: true).textTheme,
    );

    final textTheme = baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall?.copyWith(
        color: SplitColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        color: SplitColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        color: SplitColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        color: SplitColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        color: SplitColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        color: SplitColors.textSecondary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        color: SplitColors.textPrimary,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        color: SplitColors.textSecondary,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        color: SplitColors.textMuted,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        color: SplitColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: baseTextTheme.labelMedium?.copyWith(
        color: SplitColors.textSecondary,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
      labelSmall: baseTextTheme.labelSmall?.copyWith(
        color: SplitColors.textMuted,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
    );

    const cardBorder = RoundedRectangleBorder(
      borderRadius: SplitRadii.cardRadius,
      side: BorderSide(color: SplitColors.border, width: 1),
    );

    const inputBorder = OutlineInputBorder(
      borderRadius: SplitRadii.inputRadius,
      borderSide: BorderSide(color: SplitColors.border, width: 1),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SplitColors.obsidian,
      canvasColor: SplitColors.surface,
      dividerColor: SplitColors.border,
      textTheme: textTheme,
      extensions: const [SplitThemeExtension.dark],
      appBarTheme: AppBarTheme(
        backgroundColor: SplitColors.obsidian,
        surfaceTintColor: Colors.transparent,
        foregroundColor: SplitColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: const Border(
          bottom: BorderSide(color: SplitColors.border, width: 1),
        ),
      ),
      cardTheme: const CardThemeData(
        color: SplitColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardBorder,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: SplitColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: cardBorder,
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SplitColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SplitRadii.lg),
          ),
          side: BorderSide(color: SplitColors.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SplitColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SplitColors.surfaceRecessed,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SplitSpacing.md,
          vertical: SplitSpacing.sm,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: SplitColors.textMuted),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: SplitColors.textSecondary,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: const OutlineInputBorder(
          borderRadius: SplitRadii.inputRadius,
          borderSide: BorderSide(color: SplitColors.emerald, width: 1),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: SplitRadii.inputRadius,
          borderSide: BorderSide(color: SplitColors.crimson, width: 1),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: SplitRadii.inputRadius,
          borderSide: BorderSide(color: SplitColors.crimson, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SplitColors.emerald,
          foregroundColor: SplitColors.obsidian,
          disabledBackgroundColor: SplitColors.surfaceElevated,
          disabledForegroundColor: SplitColors.textMuted,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: SplitSpacing.lg,
            vertical: SplitSpacing.sm + 2,
          ),
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(
            borderRadius: SplitRadii.inputRadius,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SplitColors.emerald,
          foregroundColor: SplitColors.obsidian,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: SplitSpacing.lg,
            vertical: SplitSpacing.sm + 2,
          ),
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(
            borderRadius: SplitRadii.inputRadius,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SplitColors.textPrimary,
          side: const BorderSide(color: SplitColors.border, width: 1),
          padding: const EdgeInsets.symmetric(
            horizontal: SplitSpacing.md,
            vertical: SplitSpacing.sm,
          ),
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(
            borderRadius: SplitRadii.inputRadius,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SplitColors.emerald,
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(
            borderRadius: SplitRadii.inputRadius,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SplitColors.surfaceRecessed,
        selectedColor: SplitColors.emeraldSoft,
        side: const BorderSide(color: SplitColors.border, width: 1),
        labelStyle: textTheme.labelMedium!,
        secondaryLabelStyle: textTheme.labelMedium!.copyWith(
          color: SplitColors.emerald,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: SplitRadii.pillRadius,
        ),
        padding: const EdgeInsets.symmetric(horizontal: SplitSpacing.xs),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: SplitColors.emerald,
        unselectedLabelColor: SplitColors.textSecondary,
        indicatorColor: SplitColors.emerald,
        dividerColor: SplitColors.border,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: SplitColors.surfaceRecessed,
        indicatorColor: SplitColors.emeraldSoft,
        selectedIconTheme: IconThemeData(color: SplitColors.emerald),
        unselectedIconTheme: IconThemeData(color: SplitColors.textMuted),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: const WidgetStatePropertyAll(
          SplitColors.surfaceRecessed,
        ),
        dataRowColor: const WidgetStatePropertyAll(SplitColors.surface),
        dividerThickness: 1,
        headingTextStyle: textTheme.labelSmall,
        dataTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SplitColors.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: SplitColors.textPrimary,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: SplitRadii.inputRadius,
          side: BorderSide(color: SplitColors.borderStrong, width: 1),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: SplitColors.surfaceElevated,
          borderRadius: SplitRadii.inputRadius,
          border: Border.all(color: SplitColors.borderStrong, width: 1),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: SplitColors.textPrimary,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: SplitColors.emerald,
        linearTrackColor: SplitColors.surfaceElevated,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: SplitColors.emerald,
        foregroundColor: SplitColors.obsidian,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SplitRadii.cardRadius,
        ),
      ),
    );
  }
}

/// Formats integer minor units (e.g., paise/cents) into a grouped currency string.
///
/// Uses Indian numbering for `INR` (`₹1,23,456.78`) and standard 3-digit grouping
/// for other currencies (`$1,234.56`).
String formatCurrencyCents(
  int cents, {
  String currencyCode = 'INR',
  bool showSign = false,
}) {
  final isNegative = cents < 0;
  final abs = cents.abs();
  final whole = abs ~/ 100;
  final fraction = (abs % 100).toString().padLeft(2, '0');

  final groupedWhole = currencyCode == 'INR'
      ? _formatIndianGrouping(whole)
      : _formatStandardGrouping(whole);

  final symbol = switch (currencyCode.toUpperCase()) {
    'INR' => '₹',
    'USD' => r'$',
    'EUR' => '€',
    'GBP' => '£',
    'JPY' => '¥',
    _ => '$currencyCode ',
  };

  final sign = isNegative ? '-' : (showSign && cents > 0 ? '+' : '');

  return '$sign$symbol$groupedWhole.$fraction';
}

String _formatStandardGrouping(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String _formatIndianGrouping(int value) {
  final digits = value.toString();
  if (digits.length <= 3) return digits;
  final lastThree = digits.substring(digits.length - 3);
  final prefix = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  for (var i = 0; i < prefix.length; i++) {
    final remaining = prefix.length - i;
    if (i > 0 && remaining % 2 == 0) buffer.write(',');
    buffer.write(prefix[i]);
  }
  return '$buffer,$lastThree';
}
