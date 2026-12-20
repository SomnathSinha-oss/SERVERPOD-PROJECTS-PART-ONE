// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:habit_pod_client/habit_pod_client.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_theme.dart';
import 'weekly_consistency_chart.dart';

/// Right Inspector Panel showing selected habit streak analytics, 8-week
/// consistency bar chart, freeze days remaining, unlocked milestones, and
/// recent check-in history notes.
class HabitInspectorPanel extends StatelessWidget {
  const HabitInspectorPanel({
    super.key,
    required this.habit,
    required this.analytics,
    required this.onEditHabit,
  });

  final Habit? habit;
  final HabitAnalytics? analytics;
  final VoidCallback onEditHabit;

  @override
  Widget build(BuildContext context) {
    final currentHabit = habit;
    final currentAnalytics = analytics;
    if (currentHabit == null || currentAnalytics == null) {
      return Container(
        color: HabitPalette.surface,
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Select a habit to inspect streaks, milestones, and history.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final accent = HabitPalette.parseHex(currentHabit.colorHex);
    final ratePercent = (currentAnalytics.completionRate30d * 100).round();
    final streakUnit = currentHabit.scheduleType == HabitScheduleType.weekly
        ? 'wk'
        : 'd';

    final unlockedTypes = <String, HabitMilestone>{
      for (final m in currentAnalytics.unlockedMilestones) m.milestoneType: m,
    };

    return Container(
      color: HabitPalette.surface,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: accent.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      currentHabit.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${currentHabit.category} • ${HabitDates.scheduleBadge(currentHabit)}',
                      style: HabitMetricsText.caption(
                        color: HabitPalette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit habit',
                onPressed: onEditHabit,
                visualDensity: VisualDensity.compact,
                iconSize: 17,
                color: HabitPalette.textSecondary,
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 2x2 Stats Grid
          Row(
            children: <Widget>[
              Expanded(
                child: _StatTile(
                  label: 'CURRENT STREAK',
                  value: '${currentAnalytics.currentStreak}$streakUnit',
                  color: currentAnalytics.currentStreak > 0
                      ? accent
                      : HabitPalette.crimson,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: 'LONGEST STREAK',
                  value: '${currentAnalytics.longestStreak}$streakUnit',
                  color: HabitPalette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: _StatTile(
                  label: '30-DAY RATE',
                  value: '$ratePercent%',
                  color: ratePercent >= 75
                      ? HabitPalette.emerald
                      : ratePercent >= 45
                      ? HabitPalette.amber
                      : HabitPalette.crimson,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: 'TOTAL CHECK-INS',
                  value: '${currentAnalytics.totalCheckIns}',
                  color: HabitPalette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 8-week consistency chart
          WeeklyConsistencyChart(
            points: currentAnalytics.weeklyConsistency,
            accentColor: accent,
          ),
          const SizedBox(height: 14),

          // Freeze days remaining indicator
          _FreezeAllowanceCard(
            remaining: currentAnalytics.freezesRemaining,
            allowance: currentAnalytics.freezeAllowancePerMonth,
          ),
          const SizedBox(height: 14),

          // Unlocked Milestones
          Container(
            padding: const EdgeInsets.all(12),
            decoration: HabitTheme.cardDecoration(
              color: HabitPalette.background,
              borderColor: HabitPalette.border,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'MILESTONES',
                  style: HabitMetricsText.caption(
                    color: HabitPalette.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final type in const <String>[
                      HabitMilestoneType.streak7,
                      HabitMilestoneType.streak30,
                      HabitMilestoneType.streak100,
                      HabitMilestoneType.total50,
                    ])
                      _MilestoneBadge(
                        type: type,
                        milestone: unlockedTypes[type],
                        accent: accent,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Recent Check-In History Notes
          Container(
            padding: const EdgeInsets.all(12),
            decoration: HabitTheme.cardDecoration(
              color: HabitPalette.background,
              borderColor: HabitPalette.border,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'RECENT CHECK-INS',
                  style: HabitMetricsText.caption(
                    color: HabitPalette.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                if (currentAnalytics.recentCheckIns.isEmpty)
                  Text(
                    'No recent logs yet. Click today to start your streak.',
                    style: HabitMetricsText.caption(
                      color: HabitPalette.textSecondary,
                    ),
                  )
                else
                  for (final entry in currentAnalytics.recentCheckIns)
                    _HistoryRow(
                      entry: entry,
                      target: HabitDates.dailyTarget(currentHabit),
                      accent: accent,
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: HabitTheme.cardDecoration(
        color: HabitPalette.background,
        borderColor: HabitPalette.border,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: HabitMetricsText.caption(
              color: HabitPalette.textMuted,
            ).copyWith(fontSize: 9.5),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: HabitMetricsText.kpi(color: color).copyWith(fontSize: 22),
          ),
        ],
      ),
    );
  }
}

class _FreezeAllowanceCard extends StatelessWidget {
  const _FreezeAllowanceCard({
    required this.remaining,
    required this.allowance,
  });

  final int remaining;
  final int allowance;

  @override
  Widget build(BuildContext context) {
    final safeAllowance = allowance <= 0 ? 1 : allowance;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: HabitTheme.cardDecoration(
        color: HabitPalette.background,
        borderColor: HabitPalette.border,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.ac_unit_rounded,
                size: 14,
                color: HabitPalette.cyan,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'FREEZE DAYS REMAINING',
                  overflow: TextOverflow.ellipsis,
                  style: HabitMetricsText.caption(color: HabitPalette.textMuted),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$remaining / $allowance',
                style: HabitMetricsText.label(
                  color: remaining > 0
                      ? HabitPalette.cyan
                      : HabitPalette.crimson,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: allowance <= 0
                  ? 0
                  : (remaining / safeAllowance).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: HabitPalette.heatmapLevel0,
              valueColor: AlwaysStoppedAnimation<Color>(
                remaining > 0 ? HabitPalette.cyan : HabitPalette.crimson,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MilestoneBadge extends StatelessWidget {
  const _MilestoneBadge({
    required this.type,
    required this.milestone,
    required this.accent,
  });

  final String type;
  final HabitMilestone? milestone;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final unlocked = milestone != null;
    final badgeText = HabitMilestoneType.shortBadge(type);
    final subtitle = unlocked
        ? HabitMilestoneType.label(type)
        : '${HabitMilestoneType.label(type)} (locked)';

    return Tooltip(
      message: unlocked ? '$subtitle • Unlocked' : subtitle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: unlocked
              ? accent.withValues(alpha: 0.14)
              : HabitPalette.surface,
          borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
          border: Border.all(
            color: unlocked
                ? accent.withValues(alpha: 0.6)
                : HabitPalette.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              unlocked
                  ? Icons.workspace_premium_rounded
                  : Icons.lock_outline_rounded,
              size: 14,
              color: unlocked ? accent : HabitPalette.textMuted,
            ),
            const SizedBox(width: 5),
            Text(
              badgeText,
              style: HabitMetricsText.label(
                color: unlocked ? accent : HabitPalette.textMuted,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.entry,
    required this.target,
    required this.accent,
  });

  final HabitCheckIn entry;
  final int target;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final date = CalendarDateKey.parse(entry.dateKey);
    final dotColor = entry.isFrozen
        ? HabitPalette.cyan
        : entry.completedCount >= target
        ? accent
        : HabitPalette.amber;

    final statusLabel = entry.isFrozen
        ? 'Freeze'
        : target > 1
        ? '${entry.completedCount}/$target'
        : entry.completedCount > 0
        ? 'Done'
        : 'Note';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      HabitDates.formatShortDate(date),
                      style: HabitMetricsText.caption(
                        color: HabitPalette.textPrimary,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: HabitMetricsText.caption(color: dotColor),
                    ),
                  ],
                ),
                if (entry.note != null &&
                    entry.note!.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    entry.note!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: HabitPalette.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
