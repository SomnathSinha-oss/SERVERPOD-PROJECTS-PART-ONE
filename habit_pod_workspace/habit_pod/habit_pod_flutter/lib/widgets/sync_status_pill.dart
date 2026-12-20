// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_theme.dart';

/// Compact pill displaying live CRDT sync status (`Offline`, `Syncing`, `Synced`).
class SyncStatusPill extends StatelessWidget {
  const SyncStatusPill({
    super.key,
    required this.status,
    this.onTap,
  });

  final SyncStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = switch (status) {
      SyncStatus.offline => (
        'Offline',
        HabitPalette.amber,
        HabitPalette.amberSurface,
      ),
      SyncStatus.syncing => (
        'Syncing',
        HabitPalette.amber,
        HabitPalette.amberSurface,
      ),
      SyncStatus.synced => (
        'Synced',
        HabitPalette.emerald,
        HabitPalette.heatmapLevel1,
      ),
    };

    return Tooltip(
      message: status == SyncStatus.synced
          ? 'Local SQLite & server in sync — click to sync now'
          : status == SyncStatus.syncing
          ? 'Replicating CRDT changes...'
          : 'Working offline — changes queued locally',
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: color.withValues(alpha: 0.45),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (status == SyncStatus.syncing)
                  SizedBox(
                    width: 8,
                    height: 8,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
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
                      boxShadow: status == SyncStatus.synced
                          ? <BoxShadow>[
                              BoxShadow(
                                color: color.withValues(alpha: 0.65),
                                blurRadius: 6,
                              ),
                            ]
                          : null,
                    ),
                  ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: HabitMetricsText.caption(color: color).copyWith(
                    fontWeight: FontWeight.w600,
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
