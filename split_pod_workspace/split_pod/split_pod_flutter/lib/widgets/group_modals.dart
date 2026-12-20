// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../controllers/split_pod_controller.dart';
import '../models/split_types.dart';
import '../theme/split_theme.dart';
import 'member_avatar.dart';

/// Opens the modal to create a new expense group.
Future<ExpenseGroup?> showCreateGroupModal(
  BuildContext context,
  SplitPodController controller,
) {
  return showDialog<ExpenseGroup>(
    context: context,
    builder: (_) => _CreateGroupDialog(controller: controller),
  );
}

class _CreateGroupDialog extends StatefulWidget {
  const _CreateGroupDialog({required this.controller});

  final SplitPodController controller;

  @override
  State<_CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<_CreateGroupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _membersCtrl = TextEditingController();
  String _currency = 'INR';
  String _iconKey = 'beach';
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _membersCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    try {
      final initialMembers = _membersCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final group = await widget.controller.createGroup(
        name: _nameCtrl.text.trim(),
        currencyCode: _currency,
        iconName: _iconKey,
        initialMemberNames: initialMembers,
      );
      if (mounted) Navigator.of(context).pop(group);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(SplitSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.group_add_rounded,
                      color: SplitColors.emerald,
                      size: 20,
                    ),
                    const SizedBox(width: SplitSpacing.xs),
                    Expanded(
                      child: Text(
                        'Create Expense Group',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: SplitSpacing.md),
                TextFormField(
                  controller: _nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Group Name',
                    hintText: 'e.g. Manali Road Trip, HSR Apartment',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a group name'
                      : null,
                ),
                const SizedBox(height: SplitSpacing.md),
                Text('CURRENCY', style: theme.textTheme.labelSmall),
                const SizedBox(height: SplitSpacing.xs),
                Wrap(
                  spacing: SplitSpacing.xs,
                  children: [
                    for (final code in kSupportedCurrencies)
                      ChoiceChip(
                        label: Text(code),
                        selected: _currency == code,
                        onSelected: (_) => setState(() => _currency = code),
                      ),
                  ],
                ),
                const SizedBox(height: SplitSpacing.md),
                Text('GROUP ICON', style: theme.textTheme.labelSmall),
                const SizedBox(height: SplitSpacing.xs),
                Wrap(
                  spacing: SplitSpacing.xs,
                  runSpacing: SplitSpacing.xs,
                  children: [
                    for (final option in kGroupIconOptions)
                      ChoiceChip(
                        avatar: Icon(
                          option.icon,
                          size: 16,
                          color: _iconKey == option.key
                              ? SplitColors.emerald
                              : SplitColors.textSecondary,
                        ),
                        label: Text(option.label),
                        selected: _iconKey == option.key,
                        onSelected: (_) =>
                            setState(() => _iconKey = option.key),
                      ),
                  ],
                ),
                const SizedBox(height: SplitSpacing.md),
                TextFormField(
                  controller: _membersCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Initial Members (comma-separated, optional)',
                    hintText: 'Aarav, Meera, Rohan',
                    helperText: 'You are automatically included.',
                  ),
                ),
                const SizedBox(height: SplitSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: SplitSpacing.xs),
                    ElevatedButton.icon(
                      onPressed: _submitting ? null : _submit,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Create Group'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the modal to add a member to [group].
Future<GroupMember?> showAddMemberModal(
  BuildContext context,
  SplitPodController controller,
  ExpenseGroup group,
) {
  return showDialog<GroupMember>(
    context: context,
    builder: (_) => _AddMemberDialog(controller: controller, group: group),
  );
}

class _AddMemberDialog extends StatefulWidget {
  const _AddMemberDialog({
    required this.controller,
    required this.group,
  });

  final SplitPodController controller;
  final ExpenseGroup group;

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  Color _selectedColor = SplitColors.avatarPalette[1];
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    final groupId = widget.group.id;
    if (groupId == null) return;
    setState(() => _submitting = true);
    try {
      final member = await widget.controller.addMember(
        groupId: groupId,
        displayName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        avatarColorHex: colorToHex(_selectedColor),
      );
      if (mounted) Navigator.of(context).pop(member);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final existingNames = widget.group.id == null
        ? const <String>{}
        : widget.controller
              .membersForGroup(widget.group.id!)
              .map((m) => m.displayName.toLowerCase())
              .toSet();

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(SplitSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.person_add_alt_1_rounded,
                      color: SplitColors.emerald,
                      size: 20,
                    ),
                    const SizedBox(width: SplitSpacing.xs),
                    Expanded(
                      child: Text(
                        'Add Member',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: SplitSpacing.xs),
                Text(
                  'Adding to ${widget.group.name}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: SplitSpacing.md),
                TextFormField(
                  controller: _nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Display Name',
                    hintText: 'e.g. Ananya',
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Enter a display name';
                    if (existingNames.contains(trimmed.toLowerCase())) {
                      return 'Member name already exists in this group';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: SplitSpacing.sm),
                TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Email (optional)',
                    hintText: 'ananya@example.com',
                  ),
                ),
                const SizedBox(height: SplitSpacing.md),
                Text('AVATAR ACCENT', style: theme.textTheme.labelSmall),
                const SizedBox(height: SplitSpacing.xs),
                Wrap(
                  spacing: SplitSpacing.xs,
                  children: [
                    for (final color in SplitColors.avatarPalette)
                      InkWell(
                        onTap: () => setState(() => _selectedColor = color),
                        borderRadius: SplitRadii.pillRadius,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColor == color
                                  ? color
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: SplitSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: SplitSpacing.xs),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: const Text('Add Member'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the Settle Up modal, optionally pre-filled from a [SimplifiedDebt].
Future<Settlement?> showSettleUpModal(
  BuildContext context, {
  required SplitPodController controller,
  required ExpenseGroup group,
  SimplifiedDebt? presetDebt,
}) {
  return showDialog<Settlement>(
    context: context,
    builder: (_) => _SettleUpDialog(
      controller: controller,
      group: group,
      presetDebt: presetDebt,
    ),
  );
}

class _SettleUpDialog extends StatefulWidget {
  const _SettleUpDialog({
    required this.controller,
    required this.group,
    this.presetDebt,
  });

  final SplitPodController controller;
  final ExpenseGroup group;
  final SimplifiedDebt? presetDebt;

  @override
  State<_SettleUpDialog> createState() => _SettleUpDialogState();
}

class _SettleUpDialogState extends State<_SettleUpDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<GroupMember> _members;
  UuidValue? _fromId;
  UuidValue? _toId;
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _members = widget.group.id == null
        ? []
        : widget.controller.membersForGroup(widget.group.id!);

    if (widget.presetDebt != null) {
      _fromId = widget.presetDebt!.fromMemberId;
      _toId = widget.presetDebt!.toMemberId;
      _amountCtrl.text = (widget.presetDebt!.amountCents / 100.0)
          .toStringAsFixed(2);
    } else if (_members.length >= 2) {
      _fromId = _members[1].id;
      _toId = _members[0].id;
    } else if (_members.length == 1) {
      _fromId = _members.first.id;
      _toId = _members.first.id;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  int? _parseAmountCents(String raw) {
    final normalized = raw.replaceAll(',', '').trim();
    final value = double.tryParse(normalized);
    if (value == null || value <= 0) return null;
    return (value * 100).round();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    final groupId = widget.group.id;
    final amountCents = _parseAmountCents(_amountCtrl.text);
    if (groupId == null ||
        _fromId == null ||
        _toId == null ||
        amountCents == null) {
      return;
    }
    setState(() => _submitting = true);
    try {
      final settlement = await widget.controller.recordSettlement(
        groupId: groupId,
        fromMemberId: _fromId!,
        toMemberId: _toId!,
        amountCents: amountCents,
        note: _noteCtrl.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(settlement);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(SplitSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.swap_horiz_rounded,
                      color: SplitColors.emerald,
                      size: 22,
                    ),
                    const SizedBox(width: SplitSpacing.xs),
                    Expanded(
                      child: Text(
                        'Record Settlement',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: SplitSpacing.md),
                DropdownButtonFormField<UuidValue>(
                  initialValue: _fromId,
                  decoration: const InputDecoration(labelText: 'Payer (From)'),
                  dropdownColor: SplitColors.surfaceElevated,
                  items: [
                    for (final m in _members)
                      if (m.id != null)
                        DropdownMenuItem(
                          value: m.id!,
                          child: Row(
                            children: [
                              MemberAvatar(
                                name: m.displayName,
                                colorHex: m.avatarColorHex,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(m.displayName),
                            ],
                          ),
                        ),
                  ],
                  onChanged: (value) => setState(() => _fromId = value),
                ),
                const SizedBox(height: SplitSpacing.sm),
                DropdownButtonFormField<UuidValue>(
                  initialValue: _toId,
                  decoration: const InputDecoration(
                    labelText: 'Recipient (To)',
                  ),
                  dropdownColor: SplitColors.surfaceElevated,
                  items: [
                    for (final m in _members)
                      if (m.id != null)
                        DropdownMenuItem(
                          value: m.id!,
                          child: Row(
                            children: [
                              MemberAvatar(
                                name: m.displayName,
                                colorHex: m.avatarColorHex,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(m.displayName),
                            ],
                          ),
                        ),
                  ],
                  validator: (val) =>
                      val == _fromId ? 'Select a different recipient' : null,
                  onChanged: (value) => setState(() => _toId = value),
                ),
                const SizedBox(height: SplitSpacing.sm),
                TextFormField(
                  controller: _amountCtrl,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: SplitTypography.cardAmount(),
                  decoration: InputDecoration(
                    labelText: 'Amount (${widget.group.currencyCode})',
                    hintText: '0.00',
                  ),
                  validator: (val) => _parseAmountCents(val ?? '') == null
                      ? 'Enter an amount greater than 0'
                      : null,
                ),
                const SizedBox(height: SplitSpacing.sm),
                TextFormField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    hintText: 'e.g. UPI Ref, cash, bank transfer',
                  ),
                ),
                const SizedBox(height: SplitSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: SplitSpacing.xs),
                    ElevatedButton.icon(
                      onPressed: _submitting ? null : _submit,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Record Settlement'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick Group & Expense Search command palette (`Ctrl+K` / `Cmd+K`).
Future<({ExpenseGroup group, Expense? expense})?> showQuickSearchModal(
  BuildContext context,
  SplitPodController controller,
) {
  return showDialog<({ExpenseGroup group, Expense? expense})>(
    context: context,
    builder: (_) => _QuickSearchDialog(controller: controller),
  );
}

class _QuickSearchDialog extends StatefulWidget {
  const _QuickSearchDialog({required this.controller});

  final SplitPodController controller;

  @override
  State<_QuickSearchDialog> createState() => _QuickSearchDialogState();
}

class _QuickSearchDialogState extends State<_QuickSearchDialog> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _query.trim().toLowerCase();

    final matchingGroups = widget.controller.groups
        .where((g) => q.isEmpty || g.name.toLowerCase().contains(q))
        .toList();

    final matchingExpenses = <({ExpenseGroup group, Expense expense})>[];
    for (final group in widget.controller.groups) {
      final groupId = group.id;
      if (groupId == null) continue;
      for (final expense in widget.controller.expensesForGroup(groupId)) {
        final matchTitle = expense.title.toLowerCase().contains(q);
        final matchCategory = expense.category.toLowerCase().contains(q);
        final matchNote = (expense.receiptNote ?? '').toLowerCase().contains(q);
        if (q.isEmpty || matchTitle || matchCategory || matchNote) {
          matchingExpenses.add((group: group, expense: expense));
        }
      }
    }

    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.only(top: 72, left: 24, right: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(SplitSpacing.sm),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: SplitColors.emerald,
                  ),
                  hintText: 'Jump to group or search expenses, notes…',
                  suffixIcon: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: SplitDecorations.card(
                      color: SplitColors.surfaceElevated,
                      radius: 4,
                    ),
                    child: Text(
                      'ESC',
                      style: SplitTypography.mono(
                        fontSize: 10,
                        color: SplitColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: SplitSpacing.xs),
                children: [
                  if (matchingGroups.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SplitSpacing.md,
                        vertical: SplitSpacing.xxs,
                      ),
                      child: Text('GROUPS', style: theme.textTheme.labelSmall),
                    ),
                    for (final group in matchingGroups)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          groupIconFor(group.iconName),
                          color: SplitColors.info,
                          size: 18,
                        ),
                        title: Text(group.name),
                        trailing: Text(
                          group.currencyCode,
                          style: SplitTypography.badgeAmount(
                            color: SplitColors.textMuted,
                          ),
                        ),
                        onTap: () => Navigator.of(context).pop(
                          (group: group, expense: null),
                        ),
                      ),
                  ],
                  if (matchingExpenses.isNotEmpty) ...[
                    const SizedBox(height: SplitSpacing.xs),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SplitSpacing.md,
                        vertical: SplitSpacing.xxs,
                      ),
                      child: Text(
                        'EXPENSES',
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                    for (final item in matchingExpenses.take(12))
                      ListTile(
                        dense: true,
                        leading: Icon(
                          categoryInfoFor(item.expense.category).icon,
                          color: categoryInfoFor(item.expense.category).accent,
                          size: 18,
                        ),
                        title: Text(item.expense.title),
                        subtitle: Text(
                          '${item.group.name} · ${formatShortDate(item.expense.incurredAt)}',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: Text(
                          formatCurrencyCents(
                            item.expense.amountCents,
                            currencyCode: item.group.currencyCode,
                          ),
                          style: SplitTypography.rowAmount(),
                        ),
                        onTap: () => Navigator.of(context).pop(item),
                      ),
                  ],
                  if (matchingGroups.isEmpty && matchingExpenses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(SplitSpacing.xl),
                      child: Center(
                        child: Text(
                          'No matching groups or expenses for "$_query".',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
