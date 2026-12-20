// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/pantry_controller.dart';
import '../theme/pantry_theme.dart';

/// Compact uppercase telemetry badge with crisp 1px border.
class TelemetryBadge extends StatelessWidget {
  const TelemetryBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.borderColor,
    this.icon,
    this.dotColor,
  });

  final String label;
  final Color foreground;
  final Color background;
  final Color? borderColor;
  final IconData? icon;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: borderColor ?? foreground.withValues(alpha: 0.35),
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
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 11, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: PantryTypography.badge(color: foreground),
          ),
        ],
      ),
    );
  }
}

/// Live Sync Status Pill displayed in the workspace sidebar.
class SyncStatusPill extends StatelessWidget {
  const SyncStatusPill({
    super.key,
    required this.state,
    this.onTap,
  });

  final SyncConnectionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg, icon) = switch (state) {
      SyncConnectionState.synced => (
        'SYNCED',
        PantryColors.emerald,
        PantryColors.emeraldContainer,
        Icons.cloud_done_outlined,
      ),
      SyncConnectionState.syncing => (
        'SYNCING',
        PantryColors.amber,
        PantryColors.amberContainer,
        Icons.sync,
      ),
      SyncConnectionState.offline => (
        'OFFLINE',
        PantryColors.crimson,
        PantryColors.crimsonContainer,
        Icons.cloud_off_outlined,
      ),
    };

    return Tooltip(
      message: state == SyncConnectionState.syncing
          ? 'Replicating changes...'
          : 'Click to sync now',
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state == SyncConnectionState.syncing)
                  SizedBox(
                    width: 11,
                    height: 11,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: color,
                    ),
                  )
                else
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                const SizedBox(width: 7),
                Text(label, style: PantryTypography.badge(color: color)),
                const SizedBox(width: 6),
                Icon(icon, size: 12, color: color.withValues(alpha: 0.9)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Visual pantry readiness bar showing e.g. `5/6 ingredients in stock`.
class PantryReadinessBar extends StatelessWidget {
  const PantryReadinessBar({
    super.key,
    required this.readiness,
    this.compact = false,
  });

  final RecipeReadiness readiness;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = readiness.canCookNow
        ? PantryColors.emerald
        : readiness.ratio >= 0.5
        ? PantryColors.amber
        : PantryColors.crimson;

    final statusLabel = readiness.totalCount == 0
        ? 'No ingredients'
        : '${readiness.inStockCount}/${readiness.totalCount} in stock';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              statusLabel,
              style: PantryTypography.mono(
                fontSize: compact ? 11 : 11.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            if (readiness.canCookNow)
              Text(
                'READY',
                style: PantryTypography.badge(
                  fontSize: 9.5,
                  color: PantryColors.emerald,
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 5,
            child: LinearProgressIndicator(
              value: readiness.ratio,
              backgroundColor: PantryColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}

/// Live Pantry Match Pill comparing a scaled requirement against pantry stock.
class PantryMatchPill extends StatelessWidget {
  const PantryMatchPill({
    super.key,
    required this.match,
  });

  final IngredientMatch match;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = switch (match.status) {
      PantryMatchStatus.inStock => (
        'IN STOCK',
        PantryColors.emerald,
        PantryColors.emeraldContainer,
      ),
      PantryMatchStatus.low => (
        'LOW',
        PantryColors.amber,
        PantryColors.amberContainer,
      ),
      PantryMatchStatus.missing => (
        'MISSING',
        PantryColors.crimson,
        PantryColors.crimsonContainer,
      ),
    };

    return TelemetryBadge(
      label: label,
      foreground: color,
      background: bg,
      dotColor: color,
    );
  }
}

/// Hover-aware architectural panel card with crisp 1px border illumination.
class TelemetryCard extends StatefulWidget {
  const TelemetryCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(16),
    this.accentColor = PantryColors.cyan,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;
  final Color accentColor;

  @override
  State<TelemetryCard> createState() => _TelemetryCardState();
}

class _TelemetryCardState extends State<TelemetryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.selected
        ? widget.accentColor
        : _hovered
        ? PantryColors.borderStrong
        : PantryColors.border;

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: widget.selected
              ? PantryColors.surfaceElevated
              : _hovered
              ? const Color(0xFF151B28)
              : PantryColors.surface,
          borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
          border: Border.all(
            color: borderColor,
            width: widget.selected ? 1.25 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Crisp empty-state card used when filters return zero results.
class EmptyStatePanel extends StatelessWidget {
  const EmptyStatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: PantryColors.surface,
          borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
          border: Border.fromBorderSide(PantryColors.hairlineBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: PantryColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.fromBorderSide(PantryColors.hairlineBorder),
              ),
              child: Icon(icon, color: PantryColors.cyan, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add, size: 16),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact square icon button with 1px border for steppers and row actions.
class TelemetryIconButton extends StatelessWidget {
  const TelemetryIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.color = PantryColors.textPrimary,
    this.backgroundColor = PantryColors.surfaceElevated,
    this.borderColor = PantryColors.border,
    this.size = 32,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color color;
  final Color backgroundColor;
  final Color borderColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final btn = SizedBox(
      width: size,
      height: size,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Icon(
              icon,
              size: 16,
              color: onPressed == null ? PantryColors.textMuted : color,
            ),
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}
