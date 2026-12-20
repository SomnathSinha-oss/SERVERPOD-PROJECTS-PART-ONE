// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_theme.dart';

/// 8-week consistency bar chart rendered in the Right Inspector Panel.
class WeeklyConsistencyChart extends StatelessWidget {
  const WeeklyConsistencyChart({
    super.key,
    required this.points,
    this.accentColor = HabitPalette.emerald,
  });

  final List<WeeklyConsistencyPoint> points;
  final Color accentColor;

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
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'WEEKLY CONSISTENCY',
                  overflow: TextOverflow.ellipsis,
                  style: HabitMetricsText.caption(color: HabitPalette.textMuted),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Last 8 wks',
                style: HabitMetricsText.caption(color: HabitPalette.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (var i = 0; i < points.length; i++)
                  Expanded(
                    child: _BarColumn(
                      point: points[i],
                      accentColor: accentColor,
                      isCurrentWeek: i == points.length - 1,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.point,
    required this.accentColor,
    required this.isCurrentWeek,
  });

  final WeeklyConsistencyPoint point;
  final Color accentColor;
  final bool isCurrentWeek;

  @override
  Widget build(BuildContext context) {
    final ratio = point.ratio;
    final barColor = ratio >= 1.0
        ? accentColor
        : ratio >= 0.5
        ? Color.lerp(HabitPalette.heatmapLevel2, accentColor, 0.55)!
        : ratio > 0
        ? HabitPalette.heatmapLevel2
        : HabitPalette.heatmapLevel0;

    return Tooltip(
      message:
          'Week of ${point.label} • ${point.completed}/${point.target} (${point.percent}%)',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Text(
              '${point.percent}',
              style: HabitMetricsText.caption(
                color: isCurrentWeek
                    ? HabitPalette.textPrimary
                    : HabitPalette.textMuted,
              ).copyWith(fontSize: 9),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Container(
                width: double.infinity,
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  color: HabitPalette.heatmapLevel0.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: FractionallySizedBox(
                  heightFactor: ratio == 0 ? 0.04 : ratio,
                  widthFactor: 1.0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(3),
                      border: isCurrentWeek
                          ? Border.all(
                              color: accentColor.withValues(alpha: 0.75),
                              width: 1,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _compactWeekLabel(point.label),
              overflow: TextOverflow.ellipsis,
              style: HabitMetricsText.caption(
                color: isCurrentWeek ? accentColor : HabitPalette.textMuted,
              ).copyWith(fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }

  String _compactWeekLabel(String label) {
    final parts = label.split(' ');
    if (parts.length != 2) return label;
    return parts[1];
  }
}
