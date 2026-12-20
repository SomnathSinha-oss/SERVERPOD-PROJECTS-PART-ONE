import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Color tokens for the NavShield dark glassmorphic tactical UI.
abstract final class NavShieldColors {
  static const Color backgroundTop = Color(0xFF090E1A);
  static const Color backgroundBottom = Color(0xFF0E162B);
  static const Color ambientCobalt = Color(0xFF1D4ED8);
  static const Color ambientDeepBlue = Color(0xFF0F295A);

  /// Frosted glassmorphic card fill (#131C33 at ~80% opacity).
  static const Color cardSurface = Color(0xCC131C33);
  static const Color cardSurfaceElevated = Color(0xE616223E);
  static const Color cardBorder = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
  static const Color cardBorderSubtle = Color(0x0DFFFFFF);

  /// Accent & semantic colors.
  static const Color electricLime = Color(0xFFD4FF00);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color darkInk = Color(0xFF090E1A);
  static const Color cobaltPillBg = Color(0x333B82F6);
  static const Color cobaltPillBorder = Color(0x6660A5FA);
  static const Color cobaltAccent = Color(0xFF60A5FA);
  static const Color neonCrimson = Color(0xFFFF3B5C);
  static const Color neonCrimsonBg = Color(0x29FF3B5C);
  static const Color amberWarning = Color(0xFFFBBF24);

  /// Text & neutral slate tones.
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  static const Color slateChannel = Color(0xFF334155);
}

/// Typography helpers enforcing geometric sans-serif and tabular numerals.
abstract final class NavShieldTypography {
  static TextTheme textTheme(TextTheme base) {
    return GoogleFonts.plusJakartaSansTextTheme(base).apply(
      bodyColor: NavShieldColors.textPrimary,
      displayColor: NavShieldColors.textPrimary,
    );
  }

  static TextStyle display({
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color color = NavShieldColors.textPrimary,
    double letterSpacing = -0.4,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body({
    double size = 13,
    FontWeight weight = FontWeight.w500,
    Color color = NavShieldColors.textSecondary,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  /// Tabular numeric style for coordinates, speeds, timestamps, and drift.
  static TextStyle tabular({
    double size = 13,
    FontWeight weight = FontWeight.w600,
    Color color = NavShieldColors.textPrimary,
    double letterSpacing = 0.2,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

/// Frosted glassmorphic container with subtle 1px border and rounded corners.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 20,
    this.gradient,
    this.backgroundColor,
    this.borderColor,
    this.clip = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      color: gradient == null
          ? (backgroundColor ?? NavShieldColors.cardSurface)
          : null,
      gradient: gradient,
      borderRadius: radius,
      border: Border.all(
        color: borderColor ?? NavShieldColors.cardBorder,
        width: 1,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40050811),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    );

    final content = Container(
      decoration: decoration,
      padding: padding,
      child: child,
    );

    if (!clip) {
      return content;
    }

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: content,
      ),
    );
  }
}

/// Crisp pill-shaped CTA button used across the bento dashboard.
class NavShieldPillButton extends StatelessWidget {
  const NavShieldPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = NavShieldColors.pureWhite,
    this.foregroundColor = NavShieldColors.darkInk,
    this.icon,
    this.expanded = false,
    this.verticalPadding = 12,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final bool expanded;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 18,
            vertical: verticalPadding,
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: foregroundColor),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NavShieldTypography.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Compact status pill badge.
class StatusPillBadge extends StatelessWidget {
  const StatusPillBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
    this.dotColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: borderColor ?? foregroundColor.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NavShieldTypography.tabular(
                size: 11,
                weight: FontWeight.w700,
                color: foregroundColor,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
