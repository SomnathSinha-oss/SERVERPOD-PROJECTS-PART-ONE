import 'dart:convert';
import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../controllers/split_pod_controller.dart';
import '../models/split_types.dart';
import '../services/debt_simplifier.dart';
import '../services/receipt_picker.dart';
import '../theme/split_theme.dart';
import 'member_avatar.dart';

/// Opens the Add / Edit Expense modal for [group].
Future<Expense?> showExpenseModal(
  BuildContext context, {
  required SplitPodController controller,
  required ExpenseGroup group,
  Expense? existingExpense,
}) {
  return showDialog<Expense>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ExpenseModalDialog(
      controller: controller,
      group: group,
      existingExpense: existingExpense,
    ),
  );
}

class _ExpenseModalDialog extends StatefulWidget {
  const _ExpenseModalDialog({
    required this.controller,
    required this.group,
    this.existingExpense,
  });

  final SplitPodController controller;
  final ExpenseGroup group;
  final Expense? existingExpense;

  @override
  State<_ExpenseModalDialog> createState() => _ExpenseModalDialogState();
}

class _ExpenseModalDialogState extends State<_ExpenseModalDialog> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _itemNameCtrl = TextEditingController();
  final _itemPriceCtrl = TextEditingController();

  late final List<GroupMember> _members;
  late String _category;
  late SplitMode _splitMode;
  late DateTime _incurredAt;
  UuidValue? _paidById;
  String? _receiptImageBase64;
  String? _errorBanner;
  bool _saving = false;
  bool _pickingImage = false;

  // Per-member split state
  final Set<UuidValue> _includedEqual = {};
  final Map<UuidValue, TextEditingController> _exactCtrls = {};
  final Map<UuidValue, TextEditingController> _percentCtrls = {};

  bool get _isEditing => widget.existingExpense != null;

  @override
  void initState() {
    super.initState();
    final groupId = widget.group.id;
    _members = groupId == null
        ? []
        : widget.controller.membersForGroup(groupId);

    for (final m in _members) {
      final id = m.id;
      if (id == null) continue;
      _exactCtrls[id] = TextEditingController();
      _percentCtrls[id] = TextEditingController();
    }

    final existing = widget.existingExpense;
    if (existing != null) {
      _titleCtrl.text = existing.title;
      _amountCtrl.text = (existing.amountCents / 100.0).toStringAsFixed(2);
      _category = existing.category;
      _splitMode = SplitMode.fromStorage(existing.splitType);
      _incurredAt = existing.incurredAt;
      _paidById = existing.paidByMemberId;
      _noteCtrl.text = existing.receiptNote ?? '';
      _receiptImageBase64 = existing.receiptImageBase64;

      final existingSplits = existing.id == null
          ? const <ExpenseSplit>[]
          : widget.controller.splitsForExpense(existing.id!);
      for (final split in existingSplits) {
        _includedEqual.add(split.memberId);
        _exactCtrls[split.memberId]?.text = (split.owedCents / 100.0)
            .toStringAsFixed(2);
        if (split.shareValue != null) {
          _percentCtrls[split.memberId]?.text = split.shareValue!
              .toStringAsFixed(split.shareValue! % 1 == 0 ? 0 : 2);
        }
      }
      if (_includedEqual.isEmpty) {
        for (final m in _members) {
          if (m.id != null) _includedEqual.add(m.id!);
        }
      }
    } else {
      _category = 'food';
      _splitMode = SplitMode.equal;
      _incurredAt = DateTime.now();
      final active = groupId == null
          ? null
          : widget.controller.activeMemberForGroup(groupId);
      _paidById =
          active?.id ?? (_members.isNotEmpty ? _members.first.id : null);

      final count = _members.length;
      final defaultPct = count > 0 ? 100.0 / count : 0.0;
      for (final m in _members) {
        final id = m.id;
        if (id == null) continue;
        _includedEqual.add(id);
        _percentCtrls[id]?.text = defaultPct.toStringAsFixed(
          defaultPct % 1 == 0 ? 0 : 2,
        );
      }
    }

    _amountCtrl.addListener(_onAmountOrSplitChanged);
    for (final ctrl in _exactCtrls.values) {
      ctrl.addListener(_onAmountOrSplitChanged);
    }
    for (final ctrl in _percentCtrls.values) {
      ctrl.addListener(_onAmountOrSplitChanged);
    }
  }

  void _onAmountOrSplitChanged() {
    if (mounted) setState(() => _errorBanner = null);
  }

  @override
  void dispose() {
    _amountCtrl.removeListener(_onAmountOrSplitChanged);
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _itemNameCtrl.dispose();
    _itemPriceCtrl.dispose();
    for (final ctrl in _exactCtrls.values) {
      ctrl.dispose();
    }
    for (final ctrl in _percentCtrls.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  int _parseCents(String raw) {
    final cleaned = raw.replaceAll(',', '').trim();
    final value = double.tryParse(cleaned);
    if (value == null || value.isNaN || value.isInfinite) return 0;
    return (value * 100).round();
  }

  double _parseDouble(String raw) {
    final cleaned = raw.replaceAll('%', '').replaceAll(',', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  int get _totalCents => _parseCents(_amountCtrl.text);

  void _seedExactEqually() {
    final total = _totalCents;
    final ids = _members.map((m) => m.id).whereType<UuidValue>().toList();
    final equalMap = DebtSimplifier.allocateEqual(total, ids);
    for (final entry in equalMap.entries) {
      _exactCtrls[entry.key]?.text = (entry.value / 100.0).toStringAsFixed(2);
    }
    setState(() {});
  }

  void _seedPercentEqually() {
    final count = _members.length;
    if (count == 0) return;
    final base = (10000 ~/ count) / 100.0;
    var remaining = 100.0;
    for (var i = 0; i < _members.length; i++) {
      final id = _members[i].id;
      if (id == null) continue;
      final pct = i == _members.length - 1 ? remaining : base;
      remaining -= base;
      _percentCtrls[id]?.text = pct.toStringAsFixed(pct % 1 == 0 ? 0 : 2);
    }
    setState(() {});
  }

  void _appendItemizedLine() {
    final item = _itemNameCtrl.text.trim();
    final price = _itemPriceCtrl.text.trim();
    if (item.isEmpty) return;
    final line = price.isEmpty ? '• $item' : '• $item: $price';
    final current = _noteCtrl.text.trim();
    _noteCtrl.text = current.isEmpty ? line : '$current\n$line';
    _itemNameCtrl.clear();
    _itemPriceCtrl.clear();
    setState(() {});
  }

  Future<void> _pickReceiptImage() async {
    setState(() => _pickingImage = true);
    try {
      final b64 = await pickReceiptImageBase64();
      if (b64 != null && mounted) {
        setState(() => _receiptImageBase64 = b64);
      }
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _incurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _incurredAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _incurredAt.hour,
          _incurredAt.minute,
        );
      });
    }
  }

  ({
    bool valid,
    String statusText,
    Color statusColor,
    List<SplitDraftInput> drafts,
  })
  _evaluateSplits() {
    final total = _totalCents;
    final currency = widget.group.currencyCode;

    if (total <= 0) {
      return (
        valid: false,
        statusText: 'Enter an expense amount above 0 to compute splits.',
        statusColor: SplitColors.textMuted,
        drafts: const [],
      );
    }

    switch (_splitMode) {
      case SplitMode.equal:
        final selectedIds = _members
            .map((m) => m.id)
            .whereType<UuidValue>()
            .where(_includedEqual.contains)
            .toList();
        if (selectedIds.isEmpty) {
          return (
            valid: false,
            statusText: 'Select at least 1 member to split with.',
            statusColor: SplitColors.crimson,
            drafts: const [],
          );
        }
        final allocation = DebtSimplifier.allocateEqual(total, selectedIds);
        final drafts = [
          for (final id in selectedIds)
            SplitDraftInput(memberId: id, owedCents: allocation[id] ?? 0),
        ];
        final perPerson = formatCurrencyCents(
          total ~/ selectedIds.length,
          currencyCode: currency,
        );
        return (
          valid: true,
          statusText:
              'Exact match · $perPerson/person across ${selectedIds.length} member(s)',
          statusColor: SplitColors.emerald,
          drafts: drafts,
        );

      case SplitMode.exact:
        var sum = 0;
        final drafts = <SplitDraftInput>[];
        for (final m in _members) {
          final id = m.id;
          if (id == null) continue;
          final cents = _parseCents(_exactCtrls[id]?.text ?? '');
          if (cents < 0) {
            return (
              valid: false,
              statusText: 'Member amounts cannot be negative.',
              statusColor: SplitColors.crimson,
              drafts: const [],
            );
          }
          sum += cents;
          if (cents > 0) {
            drafts.add(SplitDraftInput(memberId: id, owedCents: cents));
          }
        }
        final diff = total - sum;
        if (diff == 0) {
          return (
            valid: true,
            statusText:
                'Exact match · ${formatCurrencyCents(sum, currencyCode: currency)} allocated',
            statusColor: SplitColors.emerald,
            drafts: drafts,
          );
        }
        final label = diff > 0
            ? '${formatCurrencyCents(diff, currencyCode: currency)} remaining to allocate'
            : '${formatCurrencyCents(-diff, currencyCode: currency)} over total';
        return (
          valid: false,
          statusText: label,
          statusColor: SplitColors.crimson,
          drafts: drafts,
        );

      case SplitMode.percentage:
        final percentages = <UuidValue, double>{};
        var sumPct = 0.0;
        for (final m in _members) {
          final id = m.id;
          if (id == null) continue;
          final pct = _parseDouble(_percentCtrls[id]?.text ?? '');
          if (pct < 0) {
            return (
              valid: false,
              statusText: 'Percentages cannot be negative.',
              statusColor: SplitColors.crimson,
              drafts: const [],
            );
          }
          percentages[id] = pct;
          sumPct += pct;
        }
        final diff = 100.0 - sumPct;
        if (diff.abs() <= 0.01) {
          final allocation = DebtSimplifier.allocatePercentages(
            total,
            percentages,
          );
          final drafts = [
            for (final entry in allocation.entries)
              if (entry.value > 0 || (percentages[entry.key] ?? 0) > 0)
                SplitDraftInput(
                  memberId: entry.key,
                  owedCents: entry.value,
                  shareValue: percentages[entry.key],
                ),
          ];
          return (
            valid: true,
            statusText: 'Exact match · ${sumPct.toStringAsFixed(2)}% allocated',
            statusColor: SplitColors.emerald,
            drafts: drafts,
          );
        }
        final label = diff > 0
            ? '${diff.toStringAsFixed(2)}% remaining to reach 100%'
            : '${(-diff).toStringAsFixed(2)}% over 100%';
        return (
          valid: false,
          statusText: label,
          statusColor: SplitColors.crimson,
          drafts: const [],
        );
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _errorBanner = 'Please enter an expense title.');
      return;
    }
    if (_paidById == null) {
      setState(() => _errorBanner = 'Select who paid this expense.');
      return;
    }
    final evaluation = _evaluateSplits();
    if (!evaluation.valid) {
      setState(() => _errorBanner = evaluation.statusText);
      return;
    }
    final groupId = widget.group.id;
    if (groupId == null) return;

    setState(() => _saving = true);
    try {
      final saved = await widget.controller.saveExpense(
        expenseId: widget.existingExpense?.id,
        groupId: groupId,
        paidByMemberId: _paidById!,
        title: title,
        amountCents: _totalCents,
        category: _category,
        splitMode: _splitMode,
        splits: evaluation.drafts,
        incurredAt: _incurredAt,
        receiptNote: _noteCtrl.text.trim(),
        receiptImageBase64: _receiptImageBase64,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } catch (error) {
      if (mounted) {
        setState(
          () => _errorBanner =
              'Could not save expense locally. Your receipt & notes are still intact. ($error)',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final id = widget.existingExpense?.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense?'),
        content: Text(
          'This removes "${widget.existingExpense!.title}" and recalculates all group balances.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SplitColors.crimson,
              foregroundColor: SplitColors.textPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.controller.deleteExpense(id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  Uint8List? _decodeReceipt() {
    final raw = _receiptImageBase64;
    if (raw == null || raw.isEmpty) return null;
    try {
      final clean = raw.contains(',') ? raw.split(',').last : raw;
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final splitEval = _evaluateSplits();
    final currency = widget.group.currencyCode;
    final receiptBytes = _decodeReceipt();

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 780),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SplitSpacing.lg,
                vertical: SplitSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: SplitColors.surfaceRecessed,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(SplitRadii.md),
                ),
                border: Border(
                  bottom: BorderSide(color: SplitColors.border, width: 1),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.post_add_rounded,
                    color: SplitColors.emerald,
                    size: 20,
                  ),
                  const SizedBox(width: SplitSpacing.xs),
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Expense' : 'Add Expense',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: SplitDecorations.statusPill(
                      background: SplitColors.surfaceElevated,
                      borderColor: SplitColors.borderStrong,
                    ),
                    child: Text(
                      '${widget.group.name} · $currency',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: SplitColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: SplitSpacing.xs),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),

            // Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SplitSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorBanner != null) ...[
                      Container(
                        padding: const EdgeInsets.all(SplitSpacing.sm),
                        decoration: SplitDecorations.card(
                          color: SplitColors.crimsonSoft,
                          borderColor: SplitColors.crimsonBorder,
                          radius: SplitRadii.sm,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 16,
                              color: SplitColors.crimson,
                            ),
                            const SizedBox(width: SplitSpacing.xs),
                            Expanded(
                              child: Text(
                                _errorBanner!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: SplitColors.crimson,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: SplitSpacing.md),
                    ],

                    // Title + Amount
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _titleCtrl,
                            autofocus: true,
                            decoration: const InputDecoration(
                              labelText: 'Expense Title',
                              hintText: 'e.g. Dinner at Thalassa',
                            ),
                          ),
                        ),
                        const SizedBox(width: SplitSpacing.sm),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _amountCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: SplitTypography.cardAmount(),
                            decoration: InputDecoration(
                              labelText: 'Total ($currency)',
                              hintText: '0.00',
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: SplitSpacing.md),

                    // Payer + Date
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<UuidValue>(
                            initialValue: _paidById,
                            dropdownColor: SplitColors.surfaceElevated,
                            decoration: const InputDecoration(
                              labelText: 'Paid By',
                            ),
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
                            onChanged: (value) =>
                                setState(() => _paidById = value),
                          ),
                        ),
                        const SizedBox(width: SplitSpacing.sm),
                        Expanded(
                          flex: 2,
                          child: InkWell(
                            onTap: _pickDate,
                            borderRadius: SplitRadii.inputRadius,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Date',
                                suffixIcon: Icon(
                                  Icons.calendar_today_rounded,
                                  size: 16,
                                ),
                              ),
                              child: Text(
                                formatShortDate(_incurredAt),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: SplitColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: SplitSpacing.md),

                    // Category chips
                    Text('CATEGORY', style: theme.textTheme.labelSmall),
                    const SizedBox(height: SplitSpacing.xs),
                    Wrap(
                      spacing: SplitSpacing.xs,
                      runSpacing: SplitSpacing.xs,
                      children: [
                        for (final cat in kExpenseCategories)
                          ChoiceChip(
                            avatar: Icon(
                              cat.icon,
                              size: 15,
                              color: _category == cat.key
                                  ? cat.accent
                                  : SplitColors.textMuted,
                            ),
                            label: Text(cat.label),
                            selected: _category == cat.key,
                            onSelected: (_) =>
                                setState(() => _category = cat.key),
                          ),
                      ],
                    ),

                    const SizedBox(height: SplitSpacing.lg),

                    // Split mode tabs + live validation
                    Row(
                      children: [
                        Text(
                          'SPLIT STRATEGY',
                          style: theme.textTheme.labelSmall,
                        ),
                        const Spacer(),
                        if (_splitMode == SplitMode.exact)
                          TextButton.icon(
                            onPressed: _seedExactEqually,
                            icon: const Icon(Icons.balance_rounded, size: 14),
                            label: const Text('Auto-fill Equal'),
                          ),
                        if (_splitMode == SplitMode.percentage)
                          TextButton.icon(
                            onPressed: _seedPercentEqually,
                            icon: const Icon(Icons.percent_rounded, size: 14),
                            label: const Text('Split Evenly'),
                          ),
                      ],
                    ),
                    const SizedBox(height: SplitSpacing.xs),
                    SegmentedButton<SplitMode>(
                      segments: [
                        for (final mode in SplitMode.values)
                          ButtonSegment<SplitMode>(
                            value: mode,
                            label: Text(mode.label),
                          ),
                      ],
                      selected: {_splitMode},
                      onSelectionChanged: (selection) {
                        setState(() {
                          _splitMode = selection.first;
                          if (_splitMode == SplitMode.exact &&
                              _exactCtrls.values.every(
                                (c) => c.text.trim().isEmpty,
                              )) {
                            _seedExactEqually();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: SplitSpacing.sm),

                    // Member split table
                    Container(
                      decoration: SplitDecorations.card(
                        color: SplitColors.surfaceRecessed,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < _members.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            _buildSplitMemberRow(_members[i], splitEval.drafts),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: SplitSpacing.xs),

                    // Live validation strip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SplitSpacing.sm,
                        vertical: SplitSpacing.xs,
                      ),
                      decoration: SplitDecorations.card(
                        color: splitEval.statusColor.withValues(alpha: 0.1),
                        borderColor: splitEval.statusColor.withValues(
                          alpha: 0.4,
                        ),
                        radius: SplitRadii.sm,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            splitEval.valid
                                ? Icons.check_circle_rounded
                                : Icons.info_outline_rounded,
                            size: 16,
                            color: splitEval.statusColor,
                          ),
                          const SizedBox(width: SplitSpacing.xs),
                          Expanded(
                            child: Text(
                              splitEval.statusText,
                              style: SplitTypography.mono(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: splitEval.statusColor,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: SplitSpacing.lg),

                    // Offline Receipt Logger
                    Text(
                      'OFFLINE RECEIPT LOGGER',
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(height: SplitSpacing.xs),
                    Container(
                      padding: const EdgeInsets.all(SplitSpacing.md),
                      decoration: SplitDecorations.card(
                        color: SplitColors.surfaceRecessed,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: SplitSpacing.xs,
                            runSpacing: SplitSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _pickingImage
                                    ? null
                                    : _pickReceiptImage,
                                icon: _pickingImage
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1.8,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.add_a_photo_outlined,
                                        size: 16,
                                      ),
                                label: Text(
                                  receiptBytes == null
                                      ? 'Attach Receipt Photo'
                                      : 'Replace Photo',
                                ),
                              ),
                              if (receiptBytes != null)
                                TextButton.icon(
                                  onPressed: () => setState(
                                    () => _receiptImageBase64 = null,
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16,
                                    color: SplitColors.crimson,
                                  ),
                                  label: const Text(
                                    'Remove',
                                    style: TextStyle(
                                      color: SplitColors.crimson,
                                    ),
                                  ),
                                ),
                              Text(
                                'Stored offline as compressed base64',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          if (receiptBytes != null) ...[
                            const SizedBox(height: SplitSpacing.sm),
                            ClipRRect(
                              borderRadius: SplitRadii.inputRadius,
                              child: Container(
                                height: 150,
                                color: SplitColors.obsidian,
                                child: Image.memory(
                                  receiptBytes,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: SplitSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _itemNameCtrl,
                                  decoration: const InputDecoration(
                                    hintText: 'Quick add item (e.g. Cold Brew)',
                                    isDense: true,
                                  ),
                                  onSubmitted: (_) => _appendItemizedLine(),
                                ),
                              ),
                              const SizedBox(width: SplitSpacing.xs),
                              Expanded(
                                flex: 1,
                                child: TextField(
                                  controller: _itemPriceCtrl,
                                  decoration: const InputDecoration(
                                    hintText: 'Price',
                                    isDense: true,
                                  ),
                                  onSubmitted: (_) => _appendItemizedLine(),
                                ),
                              ),
                              const SizedBox(width: SplitSpacing.xs),
                              OutlinedButton(
                                onPressed: _appendItemizedLine,
                                child: const Text('+ Add'),
                              ),
                            ],
                          ),
                          const SizedBox(height: SplitSpacing.xs),
                          TextField(
                            controller: _noteCtrl,
                            maxLines: 3,
                            style: SplitTypography.mono(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0,
                              height: 1.4,
                            ),
                            decoration: const InputDecoration(
                              hintText:
                                  'Itemized receipt notes, bill ref, tax breakdown…',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SplitSpacing.lg,
                vertical: SplitSpacing.sm + 2,
              ),
              decoration: const BoxDecoration(
                color: SplitColors.surfaceRecessed,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(SplitRadii.md),
                ),
                border: Border(
                  top: BorderSide(color: SplitColors.border, width: 1),
                ),
              ),
              child: Row(
                children: [
                  if (_isEditing)
                    TextButton.icon(
                      onPressed: _saving ? null : _confirmDelete,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: SplitColors.crimson,
                        size: 18,
                      ),
                      label: const Text(
                        'Delete',
                        style: TextStyle(color: SplitColors.crimson),
                      ),
                    ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: SplitSpacing.xs),
                  ElevatedButton.icon(
                    onPressed: _saving || !splitEval.valid ? null : _save,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(_isEditing ? 'Save Changes' : 'Save Expense'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSplitMemberRow(
    GroupMember member,
    List<SplitDraftInput> drafts,
  ) {
    final id = member.id;
    if (id == null) return const SizedBox.shrink();

    SplitDraftInput? draft;
    for (final d in drafts) {
      if (d.memberId == id) {
        draft = d;
        break;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SplitSpacing.sm,
        vertical: SplitSpacing.xs,
      ),
      child: Row(
        children: [
          if (_splitMode == SplitMode.equal)
            Checkbox(
              value: _includedEqual.contains(id),
              activeColor: SplitColors.emerald,
              checkColor: SplitColors.obsidian,
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    _includedEqual.add(id);
                  } else {
                    _includedEqual.remove(id);
                  }
                });
              },
            ),
          MemberAvatar(
            name: member.displayName,
            colorHex: member.avatarColorHex,
            size: 26,
          ),
          const SizedBox(width: SplitSpacing.xs),
          Expanded(
            child: Text(
              member.displayName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: SplitColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (_splitMode == SplitMode.equal)
            Text(
              draft == null
                  ? '—'
                  : formatCurrencyCents(
                      draft.owedCents,
                      currencyCode: widget.group.currencyCode,
                    ),
              style: SplitTypography.rowAmount(
                color: draft == null
                    ? SplitColors.textMuted
                    : SplitColors.textPrimary,
              ),
            )
          else if (_splitMode == SplitMode.exact)
            SizedBox(
              width: 130,
              child: TextField(
                controller: _exactCtrls[id],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.right,
                style: SplitTypography.rowAmount(),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: '0.00',
                  prefixText: '${widget.group.currencyCode} ',
                  prefixStyle: SplitTypography.badgeAmount(
                    color: SplitColors.textMuted,
                  ),
                ),
              ),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: _percentCtrls[id],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.right,
                    style: SplitTypography.rowAmount(),
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: '0',
                      suffixText: '%',
                    ),
                  ),
                ),
                const SizedBox(width: SplitSpacing.sm),
                SizedBox(
                  width: 86,
                  child: Text(
                    draft == null
                        ? '—'
                        : formatCurrencyCents(
                            draft.owedCents,
                            currencyCode: widget.group.currencyCode,
                          ),
                    textAlign: TextAlign.right,
                    style: SplitTypography.badgeAmount(
                      color: SplitColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
