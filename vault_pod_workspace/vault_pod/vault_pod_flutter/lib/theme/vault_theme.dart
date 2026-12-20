// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Core color tokens for the VaultPod dark-mode design system.
///
/// Built around deep obsidian/slate surfaces with crisp 1px borders and
/// high-contrast semantic accents tailored for long Markdown editing sessions
/// on Flutter Web.
abstract final class VaultColors {
  // Surfaces
  /// Primary app canvas / editor background (deep obsidian).
  static const Color canvas = Color(0xFF0B0E14);

  /// Secondary recessed surface for sidebars, backlinks rail, and code blocks.
  static const Color surfaceWell = Color(0xFF080A0F);

  /// Elevated panel / card / note-list item surface (deep slate).
  static const Color surface = Color(0xFF131722);

  /// Slightly brighter interactive / hover / active control surface.
  static const Color surfaceElevated = Color(0xFF191F2E);

  /// Selected row / active note tint surface.
  static const Color surfaceSelected = Color(0xFF1E2638);

  // Borders
  /// Subtle 1px structural divider and card border.
  static const Color border = Color(0xFF22293A);

  /// Stronger border for focused inputs, hovered cards, and floating menus.
  static const Color borderStrong = Color(0xFF323C54);

  // Text
  /// High-contrast primary body and heading text (~14.5:1 on [canvas]).
  static const Color textPrimary = Color(0xFFE6EDF7);

  /// Secondary metadata, inactive labels, and preview snippets.
  static const Color textSecondary = Color(0xFF9AA6BD);

  /// Tertiary placeholders, timestamps, and subtle hints.
  static const Color textMuted = Color(0xFF66728C);

  // Brand & Interactive Accent
  /// Primary interactive accent (buttons, active tab indicator, focus ring).
  static const Color accent = Color(0xFF7C93FF);

  /// Muted tint backing for active/selected interactive elements.
  static const Color accentSoft = Color(0xFF1B2340);

  // Knowledge Graph & Markdown Accents
  /// Distinct accent color for `[[wikilinks]]` and graph edges.
  static const Color wikilink = Color(0xFF38BDF8);
  static const Color wikilinkHover = Color(0xFF7DD3FC);
  static const Color wikilinkBg = Color(0xFF0F2638);

  /// Default accent for `#tags` when no custom `colorHex` is set on the Tag.
  static const Color tagDefault = Color(0xFFA78BFA);
  static const Color tagBg = Color(0xFF211A38);

  /// Highlight color for pinned notes.
  static const Color pin = Color(0xFFFBBF24);

  // Sync Status Badges
  /// Connected and fully synced with the server.
  static const Color syncOnline = Color(0xFF34D399);
  static const Color syncOnlineBg = Color(0xFF0C261E);
  static const Color syncOnlineBorder = Color(0xFF184D3D);

  /// Active CRDT merge / push / pull in progress.
  static const Color syncSyncing = Color(0xFFFBBF24);
  static const Color syncSyncingBg = Color(0xFF2B210A);
  static const Color syncSyncingBorder = Color(0xFF574214);

  /// Offline / local-first write mode (changes queued in SQLite).
  static const Color syncOffline = Color(0xFFF59E0B);
  static const Color syncOfflineBg = Color(0xFF281B0A);
  static const Color syncOfflineBorder = Color(0xFF523512);

  /// Sync error or integrity conflict requiring user attention.
  static const Color syncError = Color(0xFFF87171);
  static const Color syncErrorBg = Color(0xFF2E1214);
  static const Color syncErrorBorder = Color(0xFF5C2226);

  /// Curated dark-mode-safe tag swatch palette (used for tag pickers & fallbacks).
  static const List<Color> tagPalette = [
    Color(0xFFA78BFA), // Violet
    Color(0xFF38BDF8), // Sky
    Color(0xFF34D399), // Emerald
    Color(0xFFFBBF24), // Amber
    Color(0xFFFB7185), // Rose
    Color(0xFF2DD4BF), // Teal
    Color(0xFF818CF8), // Indigo
    Color(0xFFFB923C), // Orange
  ];

  /// Parses a tag's optional `colorHex` (e.g. `#38BDF8` or `38BDF8`), falling
  /// back to [tagDefault] if null or invalid.
  static Color parseTagColor(String? colorHex) {
    if (colorHex == null || colorHex.trim().isEmpty) return tagDefault;
    final cleaned = colorHex.trim().replaceFirst('#', '');
    final normalized = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    final value = int.tryParse(normalized, radix: 16);
    if (value == null || normalized.length != 8) return tagDefault;
    return Color(value);
  }
}

/// Spacing constants for consistent VaultPod rhythm.
abstract final class VaultSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Border radius constants for VaultPod surfaces and badges.
abstract final class VaultRadii {
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 12;
  static const double pill = 999;

  static final BorderRadius smAll = BorderRadius.circular(sm);
  static final BorderRadius mdAll = BorderRadius.circular(md);
  static final BorderRadius lgAll = BorderRadius.circular(lg);
  static final BorderRadius pillAll = BorderRadius.circular(pill);
}

/// Semantic theme extension holding VaultPod-specific surfaces, borders,
/// sync badge tokens, and Markdown/monospace typography styles.
@immutable
class VaultThemeExtension extends ThemeExtension<VaultThemeExtension> {
  const VaultThemeExtension({
    required this.canvas,
    required this.surfaceWell,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSelected,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.wikilink,
    required this.wikilinkHover,
    required this.wikilinkBg,
    required this.tagDefault,
    required this.tagBg,
    required this.pin,
    required this.syncOnline,
    required this.syncOnlineBg,
    required this.syncOnlineBorder,
    required this.syncSyncing,
    required this.syncSyncingBg,
    required this.syncSyncingBorder,
    required this.syncOffline,
    required this.syncOfflineBg,
    required this.syncOfflineBorder,
    required this.syncError,
    required this.syncErrorBg,
    required this.syncErrorBorder,
    required this.editorStyle,
    required this.inlineCodeStyle,
    required this.codeBlockStyle,
    required this.wikilinkStyle,
    required this.tagStyle,
    required this.badgeLabelStyle,
  });

  final Color canvas;
  final Color surfaceWell;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSelected;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color wikilink;
  final Color wikilinkHover;
  final Color wikilinkBg;
  final Color tagDefault;
  final Color tagBg;
  final Color pin;
  final Color syncOnline;
  final Color syncOnlineBg;
  final Color syncOnlineBorder;
  final Color syncSyncing;
  final Color syncSyncingBg;
  final Color syncSyncingBorder;
  final Color syncOffline;
  final Color syncOfflineBg;
  final Color syncOfflineBorder;
  final Color syncError;
  final Color syncErrorBg;
  final Color syncErrorBorder;

  /// Monospace style for raw Markdown editing.
  final TextStyle editorStyle;

  /// Monospace style for `` `inline code` `` spans.
  final TextStyle inlineCodeStyle;

  /// Monospace style for fenced code blocks.
  final TextStyle codeBlockStyle;

  /// Highlighted style for `[[wikilink]]` references.
  final TextStyle wikilinkStyle;

  /// Compact pill label style for `#tag` chips.
  final TextStyle tagStyle;

  /// Compact tabular label style for online/offline sync badges.
  final TextStyle badgeLabelStyle;

  /// Standard 1px VaultPod border.
  Border get hairlineBorder => Border.all(color: border, width: 1);

  /// Stronger 1px border for hover/focus states.
  Border get strongBorder => Border.all(color: borderStrong, width: 1);

  /// BoxDecoration for elevated slate panels/cards.
  BoxDecoration get panelDecoration => BoxDecoration(
    color: surface,
    borderRadius: VaultRadii.mdAll,
    border: hairlineBorder,
  );

  /// BoxDecoration for recessed code block containers.
  BoxDecoration get codeBlockDecoration => BoxDecoration(
    color: surfaceWell,
    borderRadius: VaultRadii.mdAll,
    border: hairlineBorder,
  );

  /// Default dark Vault extension instance.
  static VaultThemeExtension dark() {
    final monoFallback = const ['Consolas', 'Menlo', 'Monaco', 'monospace'];

    return VaultThemeExtension(
      canvas: VaultColors.canvas,
      surfaceWell: VaultColors.surfaceWell,
      surface: VaultColors.surface,
      surfaceElevated: VaultColors.surfaceElevated,
      surfaceSelected: VaultColors.surfaceSelected,
      border: VaultColors.border,
      borderStrong: VaultColors.borderStrong,
      textPrimary: VaultColors.textPrimary,
      textSecondary: VaultColors.textSecondary,
      textMuted: VaultColors.textMuted,
      accent: VaultColors.accent,
      accentSoft: VaultColors.accentSoft,
      wikilink: VaultColors.wikilink,
      wikilinkHover: VaultColors.wikilinkHover,
      wikilinkBg: VaultColors.wikilinkBg,
      tagDefault: VaultColors.tagDefault,
      tagBg: VaultColors.tagBg,
      pin: VaultColors.pin,
      syncOnline: VaultColors.syncOnline,
      syncOnlineBg: VaultColors.syncOnlineBg,
      syncOnlineBorder: VaultColors.syncOnlineBorder,
      syncSyncing: VaultColors.syncSyncing,
      syncSyncingBg: VaultColors.syncSyncingBg,
      syncSyncingBorder: VaultColors.syncSyncingBorder,
      syncOffline: VaultColors.syncOffline,
      syncOfflineBg: VaultColors.syncOfflineBg,
      syncOfflineBorder: VaultColors.syncOfflineBorder,
      syncError: VaultColors.syncError,
      syncErrorBg: VaultColors.syncErrorBg,
      syncErrorBorder: VaultColors.syncErrorBorder,
      editorStyle: GoogleFonts.jetBrainsMono(
        fontSize: 14,
        height: 1.65,
        color: VaultColors.textPrimary,
        letterSpacing: -0.1,
      ).copyWith(fontFamilyFallback: monoFallback),
      inlineCodeStyle: GoogleFonts.jetBrainsMono(
        fontSize: 13,
        height: 1.4,
        color: const Color(0xFF93C5FD),
        backgroundColor: VaultColors.surfaceElevated,
      ).copyWith(fontFamilyFallback: monoFallback),
      codeBlockStyle: GoogleFonts.jetBrainsMono(
        fontSize: 13,
        height: 1.6,
        color: const Color(0xFFD8E2F3),
      ).copyWith(fontFamilyFallback: monoFallback),
      wikilinkStyle: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: VaultColors.wikilink,
        decoration: TextDecoration.underline,
        decorationColor: VaultColors.wikilink.withValues(alpha: 0.45),
      ),
      tagStyle: GoogleFonts.jetBrainsMono(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: VaultColors.tagDefault,
      ).copyWith(fontFamilyFallback: monoFallback),
      badgeLabelStyle: GoogleFonts.inter(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: VaultColors.textPrimary,
      ),
    );
  }

  @override
  VaultThemeExtension copyWith({
    Color? canvas,
    Color? surfaceWell,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSelected,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? wikilink,
    Color? wikilinkHover,
    Color? wikilinkBg,
    Color? tagDefault,
    Color? tagBg,
    Color? pin,
    Color? syncOnline,
    Color? syncOnlineBg,
    Color? syncOnlineBorder,
    Color? syncSyncing,
    Color? syncSyncingBg,
    Color? syncSyncingBorder,
    Color? syncOffline,
    Color? syncOfflineBg,
    Color? syncOfflineBorder,
    Color? syncError,
    Color? syncErrorBg,
    Color? syncErrorBorder,
    TextStyle? editorStyle,
    TextStyle? inlineCodeStyle,
    TextStyle? codeBlockStyle,
    TextStyle? wikilinkStyle,
    TextStyle? tagStyle,
    TextStyle? badgeLabelStyle,
  }) {
    return VaultThemeExtension(
      canvas: canvas ?? this.canvas,
      surfaceWell: surfaceWell ?? this.surfaceWell,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSelected: surfaceSelected ?? this.surfaceSelected,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      wikilink: wikilink ?? this.wikilink,
      wikilinkHover: wikilinkHover ?? this.wikilinkHover,
      wikilinkBg: wikilinkBg ?? this.wikilinkBg,
      tagDefault: tagDefault ?? this.tagDefault,
      tagBg: tagBg ?? this.tagBg,
      pin: pin ?? this.pin,
      syncOnline: syncOnline ?? this.syncOnline,
      syncOnlineBg: syncOnlineBg ?? this.syncOnlineBg,
      syncOnlineBorder: syncOnlineBorder ?? this.syncOnlineBorder,
      syncSyncing: syncSyncing ?? this.syncSyncing,
      syncSyncingBg: syncSyncingBg ?? this.syncSyncingBg,
      syncSyncingBorder: syncSyncingBorder ?? this.syncSyncingBorder,
      syncOffline: syncOffline ?? this.syncOffline,
      syncOfflineBg: syncOfflineBg ?? this.syncOfflineBg,
      syncOfflineBorder: syncOfflineBorder ?? this.syncOfflineBorder,
      syncError: syncError ?? this.syncError,
      syncErrorBg: syncErrorBg ?? this.syncErrorBg,
      syncErrorBorder: syncErrorBorder ?? this.syncErrorBorder,
      editorStyle: editorStyle ?? this.editorStyle,
      inlineCodeStyle: inlineCodeStyle ?? this.inlineCodeStyle,
      codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
      wikilinkStyle: wikilinkStyle ?? this.wikilinkStyle,
      tagStyle: tagStyle ?? this.tagStyle,
      badgeLabelStyle: badgeLabelStyle ?? this.badgeLabelStyle,
    );
  }

  @override
  VaultThemeExtension lerp(covariant VaultThemeExtension? other, double t) {
    if (other is! VaultThemeExtension) return this;
    return VaultThemeExtension(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surfaceWell: Color.lerp(surfaceWell, other.surfaceWell, t) ?? surfaceWell,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t) ??
          surfaceElevated,
      surfaceSelected:
          Color.lerp(surfaceSelected, other.surfaceSelected, t) ??
          surfaceSelected,
      border: Color.lerp(border, other.border, t) ?? border,
      borderStrong:
          Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      wikilink: Color.lerp(wikilink, other.wikilink, t) ?? wikilink,
      wikilinkHover:
          Color.lerp(wikilinkHover, other.wikilinkHover, t) ?? wikilinkHover,
      wikilinkBg: Color.lerp(wikilinkBg, other.wikilinkBg, t) ?? wikilinkBg,
      tagDefault: Color.lerp(tagDefault, other.tagDefault, t) ?? tagDefault,
      tagBg: Color.lerp(tagBg, other.tagBg, t) ?? tagBg,
      pin: Color.lerp(pin, other.pin, t) ?? pin,
      syncOnline: Color.lerp(syncOnline, other.syncOnline, t) ?? syncOnline,
      syncOnlineBg:
          Color.lerp(syncOnlineBg, other.syncOnlineBg, t) ?? syncOnlineBg,
      syncOnlineBorder:
          Color.lerp(syncOnlineBorder, other.syncOnlineBorder, t) ??
          syncOnlineBorder,
      syncSyncing: Color.lerp(syncSyncing, other.syncSyncing, t) ?? syncSyncing,
      syncSyncingBg:
          Color.lerp(syncSyncingBg, other.syncSyncingBg, t) ?? syncSyncingBg,
      syncSyncingBorder:
          Color.lerp(syncSyncingBorder, other.syncSyncingBorder, t) ??
          syncSyncingBorder,
      syncOffline: Color.lerp(syncOffline, other.syncOffline, t) ?? syncOffline,
      syncOfflineBg:
          Color.lerp(syncOfflineBg, other.syncOfflineBg, t) ?? syncOfflineBg,
      syncOfflineBorder:
          Color.lerp(syncOfflineBorder, other.syncOfflineBorder, t) ??
          syncOfflineBorder,
      syncError: Color.lerp(syncError, other.syncError, t) ?? syncError,
      syncErrorBg: Color.lerp(syncErrorBg, other.syncErrorBg, t) ?? syncErrorBg,
      syncErrorBorder:
          Color.lerp(syncErrorBorder, other.syncErrorBorder, t) ??
          syncErrorBorder,
      editorStyle: TextStyle.lerp(editorStyle, other.editorStyle, t)!,
      inlineCodeStyle: TextStyle.lerp(
        inlineCodeStyle,
        other.inlineCodeStyle,
        t,
      )!,
      codeBlockStyle: TextStyle.lerp(codeBlockStyle, other.codeBlockStyle, t)!,
      wikilinkStyle: TextStyle.lerp(wikilinkStyle, other.wikilinkStyle, t)!,
      tagStyle: TextStyle.lerp(tagStyle, other.tagStyle, t)!,
      badgeLabelStyle: TextStyle.lerp(
        badgeLabelStyle,
        other.badgeLabelStyle,
        t,
      )!,
    );
  }
}

/// Convenience accessor for VaultPod theme tokens via `context.vault`.
extension VaultThemeContextX on BuildContext {
  VaultThemeExtension get vault =>
      Theme.of(this).extension<VaultThemeExtension>() ??
      VaultThemeExtension.dark();
}

/// Factory for the VaultPod dark-mode [ThemeData].
abstract final class VaultTheme {
  /// Returns the primary high-contrast dark theme tailored for Flutter Web.
  static ThemeData dark() {
    final vaultExt = VaultThemeExtension.dark();

    final colorScheme = const ColorScheme.dark(
      brightness: Brightness.dark,
      primary: VaultColors.accent,
      onPrimary: Color(0xFF0A0F1F),
      primaryContainer: VaultColors.accentSoft,
      onPrimaryContainer: Color(0xFFD6E0FF),
      secondary: VaultColors.wikilink,
      onSecondary: Color(0xFF051824),
      secondaryContainer: VaultColors.wikilinkBg,
      onSecondaryContainer: Color(0xFFBAE6FD),
      tertiary: VaultColors.tagDefault,
      onTertiary: Color(0xFF170D2B),
      tertiaryContainer: VaultColors.tagBg,
      onTertiaryContainer: Color(0xFFDDD6FE),
      error: VaultColors.syncError,
      onError: Color(0xFF2B0A0C),
      errorContainer: VaultColors.syncErrorBg,
      onErrorContainer: Color(0xFFFECACA),
      surface: VaultColors.surface,
      onSurface: VaultColors.textPrimary,
      onSurfaceVariant: VaultColors.textSecondary,
      surfaceContainerLowest: VaultColors.surfaceWell,
      surfaceContainerLow: VaultColors.canvas,
      surfaceContainer: VaultColors.surface,
      surfaceContainerHigh: VaultColors.surfaceElevated,
      surfaceContainerHighest: VaultColors.surfaceSelected,
      outline: VaultColors.borderStrong,
      outlineVariant: VaultColors.border,
    );

    final baseTextTheme = GoogleFonts.interTextTheme(
      ThemeData.dark().textTheme,
    );

    final textTheme = baseTextTheme
        .copyWith(
          displaySmall: baseTextTheme.displaySmall?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            height: 1.2,
            color: VaultColors.textPrimary,
          ),
          headlineMedium: baseTextTheme.headlineMedium?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
            height: 1.28,
            color: VaultColors.textPrimary,
          ),
          headlineSmall: baseTextTheme.headlineSmall?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.25,
            height: 1.32,
            color: VaultColors.textPrimary,
          ),
          titleMedium: baseTextTheme.titleMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
            color: VaultColors.textPrimary,
          ),
          titleSmall: baseTextTheme.titleSmall?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
            color: VaultColors.textPrimary,
          ),
          bodyLarge: baseTextTheme.bodyLarge?.copyWith(
            fontSize: 15,
            height: 1.6,
            color: VaultColors.textPrimary,
          ),
          bodyMedium: baseTextTheme.bodyMedium?.copyWith(
            fontSize: 13.5,
            height: 1.5,
            color: VaultColors.textSecondary,
          ),
          bodySmall: baseTextTheme.bodySmall?.copyWith(
            fontSize: 12,
            height: 1.4,
            color: VaultColors.textMuted,
          ),
          labelLarge: baseTextTheme.labelLarge?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
            color: VaultColors.textPrimary,
          ),
          labelMedium: baseTextTheme.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.15,
            color: VaultColors.textSecondary,
          ),
          labelSmall: baseTextTheme.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: VaultColors.textMuted,
          ),
        )
        .apply(
          bodyColor: VaultColors.textPrimary,
          displayColor: VaultColors.textPrimary,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: VaultColors.canvas,
      canvasColor: VaultColors.canvas,
      textTheme: textTheme,
      visualDensity: VisualDensity.compact,
      splashFactory: NoSplash.splashFactory,
      highlightColor: VaultColors.surfaceElevated.withValues(alpha: 0.5),
      hoverColor: VaultColors.surfaceElevated.withValues(alpha: 0.7),
      focusColor: VaultColors.accentSoft,
      extensions: [vaultExt],
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: VaultColors.accent,
        selectionColor: VaultColors.accent.withValues(alpha: 0.28),
        selectionHandleColor: VaultColors.accent,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: VaultColors.surface,
        foregroundColor: VaultColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(
          bottom: BorderSide(color: VaultColors.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: VaultColors.border,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: VaultColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: VaultRadii.mdAll,
          side: const BorderSide(color: VaultColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VaultColors.surfaceWell,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: VaultSpacing.md,
          vertical: 10,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: VaultColors.textMuted),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: VaultColors.textSecondary,
        ),
        border: OutlineInputBorder(
          borderRadius: VaultRadii.mdAll,
          borderSide: const BorderSide(color: VaultColors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: VaultRadii.mdAll,
          borderSide: const BorderSide(color: VaultColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: VaultRadii.mdAll,
          borderSide: const BorderSide(color: VaultColors.accent, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: VaultRadii.mdAll,
          borderSide: const BorderSide(color: VaultColors.syncError, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: VaultRadii.mdAll,
          borderSide: const BorderSide(color: VaultColors.syncError, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: VaultColors.accent,
          foregroundColor: const Color(0xFF0A0F1F),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: VaultRadii.smAll),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VaultColors.textPrimary,
          side: const BorderSide(color: VaultColors.borderStrong, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: VaultRadii.smAll),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: VaultColors.accent,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: VaultRadii.smAll),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: VaultColors.textSecondary,
          hoverColor: VaultColors.surfaceElevated,
          shape: RoundedRectangleBorder(borderRadius: VaultRadii.smAll),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: VaultColors.tagBg,
        selectedColor: VaultColors.accentSoft,
        side: BorderSide(
          color: VaultColors.tagDefault.withValues(alpha: 0.35),
          width: 1,
        ),
        labelStyle: vaultExt.tagStyle,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: VaultRadii.pillAll),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: VaultColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: VaultRadii.lgAll,
          side: const BorderSide(color: VaultColors.borderStrong, width: 1),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: VaultColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: VaultRadii.mdAll,
          side: const BorderSide(color: VaultColors.borderStrong, width: 1),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(
          color: VaultColors.textPrimary,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 350),
        decoration: BoxDecoration(
          color: VaultColors.surfaceElevated,
          borderRadius: VaultRadii.smAll,
          border: Border.all(color: VaultColors.borderStrong, width: 1),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: VaultColors.textPrimary,
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(3),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return VaultColors.borderStrong;
          }
          return VaultColors.border;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: VaultColors.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: VaultColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: VaultRadii.mdAll,
          side: const BorderSide(color: VaultColors.borderStrong, width: 1),
        ),
      ),
      listTileTheme: ListTileThemeData(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: VaultRadii.smAll),
        iconColor: VaultColors.textSecondary,
        textColor: VaultColors.textPrimary,
        selectedColor: VaultColors.textPrimary,
        selectedTileColor: VaultColors.surfaceSelected,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      ),
    );
  }
}
