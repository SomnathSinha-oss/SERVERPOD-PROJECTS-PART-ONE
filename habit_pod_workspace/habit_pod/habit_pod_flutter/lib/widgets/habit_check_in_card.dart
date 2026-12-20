// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:habit_pod_client/habit_pod_client.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_theme.dart';

/// Interactive Today check-in card with one-click check-in / multi-rep
/// increment counter, streak-freeze toggle, inline journal note, and
/// 7-day rolling backfill strip.
class HabitCheckInCard extends StatefulWidget {
  const HabitCheckInCard({
    super.key,
    required this.habit,
    required this.analytics,
    required this.today,
    required this.isSelected,
    required this.todayCheckIn,
    required this.checkInForDate,
    required this.onSelect,
    required this.onToggleDay,
    required this.onIncrement,
    required this.onDecrement,
    required this.onToggleFreeze,
    required this.onSaveNote,
    required this.onEdit,
  });

  final Habit habit;
  final HabitAnalytics analytics;
  final DateTime today;
  final bool isSelected;
  final HabitCheckIn? todayCheckIn;
  final HabitCheckIn? Function(DateTime date) checkInForDate;
  final VoidCallback onSelect;
  final ValueChanged<DateTime> onToggleDay;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onToggleFreeze;
  final ValueChanged<String> onSaveNote;
  final VoidCallback onEdit;

  @override
  State<HabitCheckInCard> createState() => _HabitCheckInCardState();
}

class _HabitCheckInCardState extends State<HabitCheckInCard> {
  late final TextEditingController _noteController;
  bool _noteFocused = false;
  String _lastSavedNote = '';

  @override
  void initState() {
    super.initState();
    _lastSavedNote = widget.todayCheckIn?.note ?? '';
    _noteController = TextEditingController(text: _lastSavedNote);
  }

  @override
  void didUpdateWidget(covariant HabitCheckInCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.todayCheckIn?.note ?? '';
    if (!_noteFocused && _noteController.text != incoming) {
      _lastSavedNote = incoming;
      _noteController.text = incoming;
    }
  }

  void _commitNote(String raw) {
    final trimmed = raw.trim();
    if (trimmed == _lastSavedNote.trim()) return;
    _lastSavedNote = trimmed;
    widget.onSaveNote(trimmed);
  }

  @override
  void dispose() {
    _commitNote(_noteController.text);
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final accent = HabitPalette.parseHex(habit.colorHex);
    final target = HabitDates.dailyTarget(habit);
    final completedCount = widget.todayCheckIn?.completedCount ?? 0;
    final isDone = completedCount >= target;
    final isFrozen = widget.todayCheckIn?.isFrozen ?? false;
    final isMultiRep = target > 1;
    final canFreeze = isFrozen || widget.analytics.freezesRemaining > 0;
    final borderColor = widget.isSelected
        ? accent.withValues(alpha: 0.7)
        : isDone
        ? HabitPalette.emeraldMuted.withValues(alpha: 0.55)
        : isFrozen
        ? HabitPalette.cyan.withValues(alpha: 0.5)
        : HabitPalette.border;

    return GestureDetector(
      onTap: widget.onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: HabitTheme.cardDecoration(
          color: widget.isSelected
              ? HabitPalette.surfaceElevated
              : HabitPalette.surface,
          borderColor: borderColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // One-click completion check button
                _CheckButton(
                  isDone: isDone,
                  isFrozen: isFrozen,
                  accent: accent,
                  onTap: () => widget.onToggleDay(widget.today),
                ),
                const SizedBox(width: 12),
                // Title, schedule badge, streak
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              habit.title,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: isDone
                                        ? HabitPalette.textPrimary
                                        : HabitPalette.textPrimary,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _BadgePill(
                            label: HabitDates.scheduleBadge(habit),
                            color: HabitPalette.textSecondary,
                            background: HabitPalette.background,
                          ),
                          const SizedBox(width: 6),
                          _BadgePill(
                            label: habit.category,
                            color: accent,
                            background: accent.withValues(alpha: 0.12),
                          ),
                        ],
                      ),
                      if (habit.description != null &&
                          habit.description!.trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          habit.description!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // Multi-rep counter or flame streak indicator
                if (isMultiRep) ...<Widget>[
                  _RepStepper(
                    count: completedCount,
                    target: target,
                    accent: accent,
                    onDecrement: widget.onDecrement,
                    onIncrement: widget.onIncrement,
                  ),
                  const SizedBox(width: 8),
                ],
                // Freeze button
                Tooltip(
                  message: isFrozen
                      ? 'Remove streak freeze for today'
                      : canFreeze
                      ? 'Apply streak freeze (${widget.analytics.freezesRemaining} left this month)'
                      : 'No freeze days remaining this month',
                  child: InkWell(
                    onTap: canFreeze ? widget.onToggleFreeze : null,
                    borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isFrozen
                            ? HabitPalette.cyanSurface
                            : HabitPalette.background,
                        borderRadius: BorderRadius.circular(
                          HabitTheme.radiusSm,
                        ),
                        border: Border.all(
                          color: isFrozen
                              ? HabitPalette.cyan.withValues(alpha: 0.7)
                              : HabitPalette.border,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.ac_unit_rounded,
                        size: 15,
                        color: isFrozen
                            ? HabitPalette.cyan
                            : canFreeze
                            ? HabitPalette.textSecondary
                            : HabitPalette.textMuted.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Streak badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: widget.analytics.currentStreak > 0
                        ? HabitPalette.background
                        : HabitPalette.crimsonSurface,
                    borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
                    border: Border.all(
                      color: widget.analytics.currentStreak > 0
                          ? HabitPalette.border
                          : HabitPalette.crimson.withValues(alpha: 0.45),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 14,
                        color: widget.analytics.currentStreak > 0
                            ? accent
                            : HabitPalette.crimson,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${widget.analytics.currentStreak}',
                        style: HabitMetricsText.label(
                          color: widget.analytics.currentStreak > 0
                              ? HabitPalette.textPrimary
                              : HabitPalette.crimson,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Edit habit',
                  onPressed: widget.onEdit,
                  visualDensity: VisualDensity.compact,
                  iconSize: 17,
                  color: HabitPalette.textSecondary,
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Bottom bar: 7-day rolling backfill strip + quick note input
            Row(
              children: <Widget>[
                Expanded(
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      setState(() => _noteFocused = hasFocus);
                      if (!hasFocus) {
                        _commitNote(_noteController.text);
                      }
                    },
                    child: TextField(
                      controller: _noteController,
                      style: HabitMetricsText.caption(
                        color: HabitPalette.textPrimary,
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: _commitNote,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Add a quick note for today…',
                        hintStyle: HabitMetricsText.caption(
                          color: HabitPalette.textMuted,
                        ),
                        prefixIcon: const Icon(
                          Icons.notes_rounded,
                          size: 14,
                          color: HabitPalette.textMuted,
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 28,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                _SevenDayStrip(
                  habit: habit,
                  today: widget.today,
                  accent: accent,
                  target: target,
                  checkInForDate: widget.checkInForDate,
                  onToggleDay: widget.onToggleDay,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  const _CheckButton({
    required this.isDone,
    required this.isFrozen,
    required this.accent,
    required this.onTap,
  });

  final bool isDone;
  final bool isFrozen;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isDone
        ? accent
        : isFrozen
        ? HabitPalette.cyanSurface
        : HabitPalette.background;
    final border = isDone
        ? accent
        : isFrozen
        ? HabitPalette.cyan
        : HabitPalette.borderStrong;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 1.5),
          boxShadow: isDone
              ? <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: 0.35),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Icon(
          isDone
              ? Icons.check_rounded
              : isFrozen
              ? Icons.ac_unit_rounded
              : Icons.add_rounded,
          size: 18,
          color: isDone
              ? HabitPalette.background
              : isFrozen
              ? HabitPalette.cyan
              : HabitPalette.textSecondary,
        ),
      ),
    );
  }
}

class _RepStepper extends StatelessWidget {
  const _RepStepper({
    required this.count,
    required this.target,
    required this.accent,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int count;
  final int target;
  final Color accent;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final done = count >= target;
    return Container(
      decoration: BoxDecoration(
        color: HabitPalette.background,
        borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
        border: Border.all(
          color: done ? accent.withValues(alpha: 0.5) : HabitPalette.border,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          InkWell(
            onTap: count > 0 ? onDecrement : null,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Icon(
                Icons.remove_rounded,
                size: 14,
                color: count > 0
                    ? HabitPalette.textSecondary
                    : HabitPalette.textMuted.withValues(alpha: 0.4),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '$count/$target',
              style: HabitMetricsText.label(
                color: done ? accent : HabitPalette.textPrimary,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          InkWell(
            onTap: onIncrement,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Icon(
                Icons.add_rounded,
                size: 14,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SevenDayStrip extends StatelessWidget {
  const _SevenDayStrip({
    required this.habit,
    required this.today,
    required this.accent,
    required this.target,
    required this.checkInForDate,
    required this.onToggleDay,
  });

  final Habit habit;
  final DateTime today;
  final Color accent;
  final int target;
  final HabitCheckIn? Function(DateTime date) checkInForDate;
  final ValueChanged<DateTime> onToggleDay;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(7, (index) {
        final day = today.subtract(Duration(days: 6 - index));
        final entry = checkInForDate(day);
        final done = (entry?.completedCount ?? 0) >= target;
        final partial = !done && (entry?.completedCount ?? 0) > 0;
        final frozen = entry?.isFrozen ?? false;
        final isToday = index == 6;
        final initial = HabitDates.initialWeekdays[day.weekday - 1];
        final scheduled = HabitDates.isScheduledOn(habit, day);

        final bg = frozen
            ? HabitPalette.cyan
            : done
            ? accent
            : partial
            ? accent.withValues(alpha: 0.45)
            : scheduled
            ? HabitPalette.heatmapLevel0
            : HabitPalette.background;

        return Padding(
          padding: EdgeInsets.only(left: index == 0 ? 0 : 4),
          child: Tooltip(
            message:
                '${HabitDates.formatTooltipDate(day)} • ${frozen
                    ? 'Frozen'
                    : done
                    ? 'Done'
                    : partial
                    ? '${entry!.completedCount}/$target'
                    : 'Click to log'}',
            child: InkWell(
              onTap: () => onToggleDay(day),
              borderRadius: BorderRadius.circular(5),
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: isToday
                        ? HabitPalette.textPrimary.withValues(alpha: 0.75)
                        : HabitPalette.border,
                    width: isToday ? 1.2 : 0.8,
                  ),
                ),
                child: Text(
                  initial,
                  style:
                      HabitMetricsText.caption(
                        color: (done || frozen)
                            ? HabitPalette.background
                            : HabitPalette.textSecondary,
                      ).copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: HabitPalette.border, width: 0.8),
      ),
      child: Text(
        label,
        style: HabitMetricsText.caption(color: color).copyWith(fontSize: 10),
      ),
    );
  }
}
