// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/vault_models.dart';
import '../theme/vault_theme.dart';

/// Compact live badge displaying the current CRDT replication state.
class SyncStatusPill extends StatelessWidget {
  const SyncStatusPill({
    super.key,
    required this.status,
    this.lastSyncedAt,
    this.onTap,
  });

  final VaultSyncStatus status;
  final DateTime? lastSyncedAt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;

    final (
      String label,
      Color fg,
      Color bg,
      Color border,
      String tooltip,
    ) = switch (status) {
      VaultSyncStatus.online => (
        'Synced',
        v.syncOnline,
        v.syncOnlineBg,
        v.syncOnlineBorder,
        lastSyncedAt != null
            ? 'Online • Last synced ${VaultTextUtils.formatRelative(lastSyncedAt!)} (click to sync)'
            : 'Online & synced (click to sync)',
      ),
      VaultSyncStatus.syncing => (
        'Syncing',
        v.syncSyncing,
        v.syncSyncingBg,
        v.syncSyncingBorder,
        'Merging CRDT changes with server…',
      ),
      VaultSyncStatus.offline => (
        'Offline',
        v.syncOffline,
        v.syncOfflineBg,
        v.syncOfflineBorder,
        'Local-first mode • Writes queued in SQLite (click to retry)',
      ),
      VaultSyncStatus.error => (
        'Sync error',
        v.syncError,
        v.syncErrorBg,
        v.syncErrorBorder,
        'Sync paused • Click to retry',
      ),
    };

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: VaultRadii.pillAll,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: VaultRadii.pillAll,
              border: Border.all(color: border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (status == VaultSyncStatus.syncing)
                  SizedBox(
                    width: 10,
                    height: 10,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: fg,
                    ),
                  )
                else
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: fg,
                      shape: BoxShape.circle,
                      boxShadow: status == VaultSyncStatus.online
                          ? [
                              BoxShadow(
                                color: fg.withValues(alpha: 0.55),
                                blurRadius: 5,
                              ),
                            ]
                          : null,
                    ),
                  ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: v.badgeLabelStyle.copyWith(color: fg, height: 1.1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable dark-mode `#tag` chip that honors an optional tag `colorHex`.
class VaultTagChip extends StatelessWidget {
  const VaultTagChip({
    super.key,
    required this.tag,
    this.selected = false,
    this.compact = false,
    this.onTap,
    this.onRemove,
  });

  final VaultTag tag;
  final bool selected;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final color = VaultColors.parseTagColor(tag.colorHex);
    final bg = selected
        ? color.withValues(alpha: 0.22)
        : color.withValues(alpha: 0.11);
    final borderColor = selected
        ? color.withValues(alpha: 0.72)
        : color.withValues(alpha: 0.28);

    final chip = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: VaultRadii.pillAll,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 5 : 6,
            height: compact ? 5 : 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: compact ? 4 : 5),
          Text(
            tag.name,
            style: v.tagStyle.copyWith(
              color: selected ? v.textPrimary : color,
              fontSize: compact ? 10.5 : 11.5,
              height: 1.1,
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: onRemove,
              borderRadius: VaultRadii.pillAll,
              child: Icon(
                Icons.close_rounded,
                size: 12,
                color: color.withValues(alpha: 0.85),
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return chip;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: VaultRadii.pillAll,
        child: chip,
      ),
    );
  }
}
