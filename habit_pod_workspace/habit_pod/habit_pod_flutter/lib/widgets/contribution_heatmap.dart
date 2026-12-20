// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_theme.dart';

/// Interactive 52-week GitHub-style contribution heatmap.
///
/// Renders month/weekday labels, the 5-level neon emerald scale, cyan cells
/// for freeze days, hover tooltips, and click-to-toggle for any past/current
/// date.
class ContributionHeatmap extends StatefulWidget {
  const ContributionHeatmap({
    super.key,
    required this.days,
    required this.today,
    required this.isolateToSelected,
    required this.onToggleIsolate,
    required this.onDayTap,
    this.selectedHabitTitle,
    this.selectedHabitColor,
  });

  final List<HeatmapDaySummary> days;
  final DateTime today;
  final bool isolateToSelected;
  final ValueChanged<bool> onToggleIsolate;
  final ValueChanged<DateTime> onDayTap;
  final String? selectedHabitTitle;
  final Color? selectedHabitColor;

  @override
  State<ContributionHeatmap> createState() => _ContributionHeatmapState();
}

class _ContributionHeatmapState extends State<ContributionHeatmap> {
  static const double _cellSize = 11.5;
  static const double _cellGap = 3.0;
  static const double _step = _cellSize + _cellGap;
  static const double _weekdayLabelWidth = 28.0;
  static const double _monthLabelHeight = 18.0;

  HeatmapDaySummary? _hovered;
  Offset? _hoverPosition;

  @override
  Widget build(BuildContext context) {
    final dayByGrid = <int, Map<int, HeatmapDaySummary>>{};
    var maxCol = 0;
    for (final d in widget.days) {
      if (widget.days.isEmpty) break;
      final start = widget.days.first.date;
      final offset = d.date.difference(start).inDays;
      final col = offset ~/ 7;
      final row = d.date.weekday - 1; // 0 = Mon .. 6 = Sun
      dayByGrid.putIfAbsent(col, () => <int, HeatmapDaySummary>{})[row] = d;
      if (col > maxCol) maxCol = col;
    }

    final columns = maxCol + 1;
    final gridWidth = _weekdayLabelWidth + columns * _step;
    final gridHeight = _monthLabelHeight + 7 * _step;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: HabitTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '52-Week Consistency',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.isolateToSelected &&
                              widget.selectedHabitTitle != null
                          ? 'Showing ${widget.selectedHabitTitle} — click any cell to toggle check-in'
                          : 'Showing all active habits — click any cell to toggle selected habit',
                      style: HabitMetricsText.caption(
                        color: HabitPalette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _ScopeToggle(
                isolateToSelected: widget.isolateToSelected,
                habitLabel: widget.selectedHabitTitle ?? 'Selected',
                onChanged: widget.onToggleIsolate,
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    MouseRegion(
                      onHover: (event) {
                        final hit = _hitTest(
                          event.localPosition,
                          dayByGrid,
                          columns,
                        );
                        setState(() {
                          _hovered = hit;
                          _hoverPosition = event.localPosition;
                        });
                      },
                      onExit: (_) {
                        setState(() {
                          _hovered = null;
                          _hoverPosition = null;
                        });
                      },
                      cursor: _hovered != null
                          ? SystemMouseCursors.click
                          : SystemMouseCursors.basic,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (details) {
                          final hit = _hitTest(
                            details.localPosition,
                            dayByGrid,
                            columns,
                          );
                          if (hit != null && !hit.date.isAfter(widget.today)) {
                            widget.onDayTap(hit.date);
                          }
                        },
                        child: CustomPaint(
                          size: Size(gridWidth, gridHeight),
                          painter: _HeatmapPainter(
                            dayByGrid: dayByGrid,
                            columns: columns,
                            hoveredKey: _hovered?.dateKey,
                            todayKey: CalendarDateKey.fromDate(widget.today),
                            accentOverride: widget.isolateToSelected
                                ? widget.selectedHabitColor
                                : null,
                          ),
                        ),
                      ),
                    ),
                    if (_hovered != null && _hoverPosition != null)
                      Positioned(
                        left: (_hoverPosition!.dx - 90).clamp(
                          0.0,
                          (gridWidth - 190).clamp(0.0, gridWidth),
                        ),
                        top: (_hoverPosition!.dy - 46).clamp(
                          -36.0,
                          gridHeight,
                        ),
                        child: IgnorePointer(
                          child: _HeatmapTooltip(summary: _hovered!),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Text(
                '${_countActiveDays(widget.days)} active days logged',
                style: HabitMetricsText.caption(
                  color: HabitPalette.textSecondary,
                ),
              ),
              const Spacer(),
              _LegendSquare(color: HabitPalette.cyan),
              const SizedBox(width: 4),
              Text(
                'Freeze',
                style: HabitMetricsText.caption(
                  color: HabitPalette.textSecondary,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                'Less',
                style: HabitMetricsText.caption(color: HabitPalette.textMuted),
              ),
              const SizedBox(width: 6),
              for (final color in HabitPalette.heatmapScale) ...<Widget>[
                _LegendSquare(color: color),
                const SizedBox(width: 3),
              ],
              const SizedBox(width: 3),
              Text(
                'More',
                style: HabitMetricsText.caption(color: HabitPalette.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  HeatmapDaySummary? _hitTest(
    Offset pos,
    Map<int, Map<int, HeatmapDaySummary>> grid,
    int columns,
  ) {
    final x = pos.dx - _weekdayLabelWidth;
    final y = pos.dy - _monthLabelHeight;
    if (x < 0 || y < 0) return null;
    final col = x ~/ _step;
    final row = y ~/ _step;
    if (col < 0 || col >= columns || row < 0 || row >= 7) return null;
    return grid[col]?[row];
  }

  int _countActiveDays(List<HeatmapDaySummary> days) {
    var count = 0;
    for (final d in days) {
      if (d.completed > 0 || d.isFrozen) count++;
    }
    return count;
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.dayByGrid,
    required this.columns,
    required this.hoveredKey,
    required this.todayKey,
    this.accentOverride,
  });

  final Map<int, Map<int, HeatmapDaySummary>> dayByGrid;
  final int columns;
  final String? hoveredKey;
  final String todayKey;
  final Color? accentOverride;

  static const double _cellSize = 11.5;
  static const double _cellGap = 3.0;
  static const double _step = _cellSize + _cellGap;
  static const double _weekdayLabelWidth = 28.0;
  static const double _monthLabelHeight = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    final textStyle = HabitMetricsText.caption(
      color: HabitPalette.textMuted,
    ).copyWith(fontSize: 9.5);

    // Weekday labels (Mon, Wed, Fri).
    const weekdayIndices = <(int, String)>[
      (0, 'Mon'),
      (2, 'Wed'),
      (4, 'Fri'),
    ];
    for (final (row, label) in weekdayIndices) {
      final tp = TextPainter(
        text: TextSpan(text: label, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          0,
          _monthLabelHeight + row * _step + (_cellSize - tp.height) / 2,
        ),
      );
    }

    // Month labels on columns where month starts.
    int? lastMonth;
    for (var col = 0; col < columns; col++) {
      final firstDay = dayByGrid[col]?[0] ?? dayByGrid[col]?.values.first;
      if (firstDay == null) continue;
      final month = firstDay.date.month;
      if (month != lastMonth) {
        lastMonth = month;
        if (col > 0 || columns < 52) {
          final tp = TextPainter(
            text: TextSpan(
              text: HabitDates.shortMonths[month - 1],
              style: textStyle,
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(_weekdayLabelWidth + col * _step, 0));
        }
      }
    }

    final borderPaint = Paint()
      ..color = HabitPalette.border.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    final hoverPaint = Paint()
      ..color = HabitPalette.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final todayPaint = Paint()
      ..color = HabitPalette.emerald.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (var col = 0; col < columns; col++) {
      final colMap = dayByGrid[col];
      if (colMap == null) continue;
      for (var row = 0; row < 7; row++) {
        final summary = colMap[row];
        if (summary == null) continue;

        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            _weekdayLabelWidth + col * _step,
            _monthLabelHeight + row * _step,
            _cellSize,
            _cellSize,
          ),
          const Radius.circular(2.5),
        );

        final fillColor = _resolveColor(summary);
        canvas.drawRRect(rect, Paint()..color = fillColor);

        if (summary.dateKey == hoveredKey) {
          canvas.drawRRect(rect, hoverPaint);
        } else if (summary.dateKey == todayKey) {
          canvas.drawRRect(rect, todayPaint);
        } else {
          canvas.drawRRect(rect, borderPaint);
        }
      }
    }
  }

  Color _resolveColor(HeatmapDaySummary s) {
    if (s.isFrozen) return HabitPalette.cyan;
    if (s.completed <= 0 || s.target <= 0) {
      return HabitPalette.heatmapLevel0;
    }
    if (accentOverride != null) {
      final ratio = s.ratio;
      if (ratio >= 1.0) return accentOverride!;
      return Color.lerp(
        HabitPalette.heatmapLevel0,
        accentOverride!,
        0.25 + ratio * 0.65,
      )!;
    }
    return HabitPalette.heatmapColorForLevel(s.level);
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter oldDelegate) {
    return oldDelegate.dayByGrid != dayByGrid ||
        oldDelegate.hoveredKey != hoveredKey ||
        oldDelegate.todayKey != todayKey ||
        oldDelegate.accentOverride != accentOverride;
  }
}

class _HeatmapTooltip extends StatelessWidget {
  const _HeatmapTooltip({required this.summary});

  final HeatmapDaySummary summary;

  @override
  Widget build(BuildContext context) {
    final dateStr = HabitDates.formatTooltipDate(summary.date);
    final statusStr = summary.isFrozen
        ? 'Streak freeze applied'
        : summary.target <= 0
        ? 'Rest / unscheduled day'
        : '${summary.completed}/${summary.target} completed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: HabitPalette.surfaceElevated,
        borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
        border: Border.all(color: HabitPalette.borderStrong, width: 1),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        '$dateStr • $statusStr',
        style: HabitMetricsText.caption(color: HabitPalette.textPrimary),
      ),
    );
  }
}

class _ScopeToggle extends StatelessWidget {
  const _ScopeToggle({
    required this.isolateToSelected,
    required this.habitLabel,
    required this.onChanged,
  });

  final bool isolateToSelected;
  final String habitLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: HabitPalette.background,
        borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
        border: Border.all(color: HabitPalette.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _ScopeChip(
            label: 'All Habits',
            selected: !isolateToSelected,
            onTap: () => onChanged(false),
          ),
          _ScopeChip(
            label: habitLabel.length > 16
                ? '${habitLabel.substring(0, 15)}…'
                : habitLabel,
            selected: isolateToSelected,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? HabitPalette.heatmapLevel1 : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: selected
              ? Border.all(
                  color: HabitPalette.emerald.withValues(alpha: 0.4),
                  width: 1,
                )
              : null,
        ),
        child: Text(
          label,
          style: HabitMetricsText.caption(
            color: selected ? HabitPalette.emerald : HabitPalette.textSecondary,
          ).copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
        ),
      ),
    );
  }
}

class _LegendSquare extends StatelessWidget {
  const _LegendSquare({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: HabitPalette.border.withValues(alpha: 0.7),
          width: 0.6,
        ),
      ),
    );
  }
}
