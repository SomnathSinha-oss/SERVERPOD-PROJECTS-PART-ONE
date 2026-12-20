// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/split_types.dart';
import '../theme/split_theme.dart';

/// Live Sync Status Pill (`Offline`, `Syncing`, `Synced`) for SplitPod's header.
class SyncStatusPill extends StatelessWidget {
  const SyncStatusPill({
    super.key,
    required this.state,
    this.pendingOpsCount = 0,
    this.onTap,
  });

  final SyncConnectionState state;
  final int pendingOpsCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg, border, icon) = switch (state) {
      SyncConnectionState.offline => (
        pendingOpsCount > 0 ? 'Offline · $pendingOpsCount' : 'Offline',
        SplitColors.amber,
        SplitColors.amberSoft,
        SplitColors.amberBorder,
        Icons.cloud_off_rounded,
      ),
      SyncConnectionState.syncing => (
        'Syncing',
        SplitColors.info,
        SplitColors.infoSoft,
        const Color(0x5238BDF8),
        Icons.sync_rounded,
      ),
      SyncConnectionState.synced => (
        'Synced',
        SplitColors.emerald,
        SplitColors.emeraldSoft,
        SplitColors.emeraldBorder,
        Icons.cloud_done_rounded,
      ),
    };

    return Tooltip(
      message: switch (state) {
        SyncConnectionState.offline =>
          pendingOpsCount > 0
              ? '$pendingOpsCount local change(s) queued — click to sync'
              : 'Working offline — click to attempt sync',
        SyncConnectionState.syncing => 'Exchanging CRDT deltas with server…',
        SyncConnectionState.synced => 'All changes synced — click to refresh',
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: SplitRadii.pillRadius,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: SplitDecorations.statusPill(
              background: bg,
              borderColor: border,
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
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.65),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(width: 6),
                Icon(icon, size: 12, color: color),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
