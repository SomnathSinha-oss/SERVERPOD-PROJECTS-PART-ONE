// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:habit_pod_client/habit_pod_client.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_theme.dart';

/// Opens the Create / Edit Habit modal dialog.
/// Returns `null` if dismissed, or a [HabitFormData] payload on save.
Future<HabitFormData?> showHabitFormModal(
  BuildContext context, {
  Habit? existing,
  VoidCallback? onDelete,
}) {
  return showDialog<HabitFormData>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (context) => _HabitFormDialog(
      existing: existing,
      onDelete: onDelete,
    ),
  );
}

class _HabitFormDialog extends StatefulWidget {
  const _HabitFormDialog({
    this.existing,
    this.onDelete,
  });

  final Habit? existing;
  final VoidCallback? onDelete;

  @override
  State<_HabitFormDialog> createState() => _HabitFormDialogState();
}

class _HabitFormDialogState extends State<_HabitFormDialog> {
  static const List<String> _accentOptions = <String>[
    '#00FF66',
    '#26A641',
    '#00D4FF',
    '#38BDF8',
    '#FFB020',
    '#F97316',
    '#FF0055',
    '#A855F7',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late String _category;
  late String _colorHex;
  late String _scheduleType;
  late int _targetPerPeriod;
  late Set<int> _selectedWeekdays;
  late int _freezeAllowance;
  late bool _isArchived;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _category = existing?.category ?? HabitCategories.engineering;
    if (!HabitCategories.editable.contains(_category)) {
      _category = HabitCategories.engineering;
    }
    _colorHex = existing?.colorHex ?? '#00FF66';
    _scheduleType = existing?.scheduleType ?? HabitScheduleType.daily;
    _targetPerPeriod = existing?.targetPerPeriod ?? 1;
    _selectedWeekdays = HabitDates.parseWeekdays(existing?.targetWeekdays);
    if (_selectedWeekdays.isEmpty) {
      _selectedWeekdays = <int>{1, 3, 5};
    }
    _freezeAllowance = existing?.freezeAllowancePerMonth ?? 2;
    _isArchived = existing?.isArchived ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_scheduleType == HabitScheduleType.specificDays &&
        _selectedWeekdays.isEmpty) {
      return;
    }
    final weekdays = (_selectedWeekdays.toList()..sort()).join(',');
    Navigator.of(context).pop(
      HabitFormData(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        colorHex: _colorHex,
        scheduleType: _scheduleType,
        targetPerPeriod: _targetPerPeriod,
        targetWeekdays: _scheduleType == HabitScheduleType.specificDays
            ? weekdays
            : null,
        freezeAllowancePerMonth: _freezeAllowance,
        isArchived: _isArchived,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final targetLabel = _scheduleType == HabitScheduleType.weekly
        ? 'Times per week'
        : 'Reps per day';

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        isEdit ? 'Edit Habit' : 'New Habit',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: HabitPalette.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('TITLE', style: HabitMetricsText.caption()),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _titleController,
                    autofocus: true,
                    style: Theme.of(context).textTheme.bodyLarge,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Deep Work Block, Zone 2 Run',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a habit title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'DESCRIPTION (OPTIONAL)',
                    style: HabitMetricsText.caption(),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _descriptionController,
                    style: Theme.of(context).textTheme.bodyLarge,
                    decoration: const InputDecoration(
                      hintText: 'Short cue or minimum viable goal',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('CATEGORY', style: HabitMetricsText.caption()),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HabitCategories.editable.map((cat) {
                      final selected = cat == _category;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) => setState(() => _category = cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text('ACCENT COLOR', style: HabitMetricsText.caption()),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: _accentOptions.map((hex) {
                      final color = HabitPalette.parseHex(hex);
                      final selected =
                          hex.toUpperCase() == _colorHex.toUpperCase();
                      return InkWell(
                        onTap: () => setState(() => _colorHex = hex),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? HabitPalette.textPrimary
                                  : Colors.transparent,
                              width: 2.2,
                            ),
                            boxShadow: selected
                                ? <BoxShadow>[
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.5),
                                      blurRadius: 10,
                                    ),
                                  ]
                                : null,
                          ),
                          child: selected
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: HabitPalette.background,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text('SCHEDULE MODE', style: HabitMetricsText.caption()),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _ModeButton(
                          label: 'Daily',
                          selected: _scheduleType == HabitScheduleType.daily,
                          onTap: () => setState(
                            () => _scheduleType = HabitScheduleType.daily,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ModeButton(
                          label: 'X / week',
                          selected: _scheduleType == HabitScheduleType.weekly,
                          onTap: () => setState(() {
                            _scheduleType = HabitScheduleType.weekly;
                            if (_targetPerPeriod < 2) _targetPerPeriod = 3;
                          }),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ModeButton(
                          label: 'Weekdays',
                          selected:
                              _scheduleType == HabitScheduleType.specificDays,
                          onTap: () => setState(
                            () =>
                                _scheduleType = HabitScheduleType.specificDays,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_scheduleType ==
                      HabitScheduleType.specificDays) ...<Widget>[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: List<Widget>.generate(7, (idx) {
                        final weekday = idx + 1;
                        final selected = _selectedWeekdays.contains(weekday);
                        return FilterChip(
                          label: Text(HabitDates.shortWeekdays[idx]),
                          selected: selected,
                          onSelected: (value) {
                            setState(() {
                              if (value) {
                                _selectedWeekdays.add(weekday);
                              } else if (_selectedWeekdays.length > 1) {
                                _selectedWeekdays.remove(weekday);
                              }
                            });
                          },
                        );
                      }),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _StepperField(
                          label: targetLabel,
                          value: _targetPerPeriod,
                          min: 1,
                          max: _scheduleType == HabitScheduleType.weekly
                              ? 7
                              : 10,
                          onChanged: (v) =>
                              setState(() => _targetPerPeriod = v),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StepperField(
                          label: 'Freeze days / mo',
                          value: _freezeAllowance,
                          min: 0,
                          max: 10,
                          accent: HabitPalette.cyan,
                          onChanged: (v) =>
                              setState(() => _freezeAllowance = v),
                        ),
                      ),
                    ],
                  ),
                  if (isEdit) ...<Widget>[
                    const SizedBox(height: 14),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Archive habit',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      subtitle: Text(
                        'Moves habit out of active check-ins while preserving history',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      value: _isArchived,
                      activeTrackColor: HabitPalette.heatmapLevel2,
                      onChanged: (v) => setState(() => _isArchived = v),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      if (isEdit && widget.onDelete != null)
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            widget.onDelete!();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: HabitPalette.crimson,
                          ),
                          icon: const Icon(Icons.delete_outline, size: 17),
                          label: const Text('Delete'),
                        ),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _submit,
                        child: Text(isEdit ? 'Save Changes' : 'Create Habit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? HabitPalette.heatmapLevel1
              : HabitPalette.background,
          borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
          border: Border.all(
            color: selected ? HabitPalette.emerald : HabitPalette.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: HabitMetricsText.label(
            color: selected ? HabitPalette.emerald : HabitPalette.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.accent = HabitPalette.emerald,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final Color accent;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: HabitMetricsText.caption(),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: HabitPalette.background,
            borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
            border: Border.all(color: HabitPalette.border, width: 1),
          ),
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: value > min ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove_rounded, size: 16),
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: HabitMetricsText.value(color: accent),
                ),
              ),
              IconButton(
                onPressed: value < max ? () => onChanged(value + 1) : null,
                icon: const Icon(Icons.add_rounded, size: 16),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
