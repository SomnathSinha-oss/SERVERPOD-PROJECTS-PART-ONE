// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../models/split_types.dart';
import '../theme/split_theme.dart';
import 'member_avatar.dart';

/// Center Pane (Expense Feed & Receipt Logger) for the currently selected group.
class ExpenseFeedPane extends StatefulWidget {
  const ExpenseFeedPane({
    super.key,
    required this.group,
    required this.members,
    required this.feedEntries,
    required this.activeMemberId,
    required this.selectedPreviewExpenseId,
    required this.onAddMember,
    required this.onAddExpense,
    required this.onSettleUp,
    required this.onEditExpense,
    required this.onPreviewReceipt,
    this.onExportCsv,
    this.onRemoveMember,
    this.onOpenGroupsDrawer,
    this.onOpenInspectorDrawer,
  });

  final ExpenseGroup group;
  final List<GroupMember> members;
  final List<FeedEntry> feedEntries;
  final UuidValue? activeMemberId;
  final UuidValue? selectedPreviewExpenseId;
  final VoidCallback onAddMember;
  final VoidCallback onAddExpense;
  final VoidCallback onSettleUp;
  final ValueChanged<Expense> onEditExpense;
  final ValueChanged<ExpenseFeedEntry> onPreviewReceipt;
  final VoidCallback? onExportCsv;
  final ValueChanged<GroupMember>? onRemoveMember;
  final VoidCallback? onOpenGroupsDrawer;
  final VoidCallback? onOpenInspectorDrawer;

  @override
  State<ExpenseFeedPane> createState() => _ExpenseFeedPaneState();
}

class _ExpenseFeedPaneState extends State<ExpenseFeedPane> {
  final _feedSearchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter =
      'all'; // 'all', 'receipts', 'settlements', or category key

  @override
  void dispose() {
    _feedSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final membersById = <UuidValue, GroupMember>{
      for (final m in widget.members)
        if (m.id != null) m.id!: m,
    };
    final q = _searchQuery.trim().toLowerCase();

    final filtered = widget.feedEntries.where((entry) {
      return switch (entry) {
        SettlementFeedEntry(settlement: final s) =>
          (_selectedFilter == 'all' || _selectedFilter == 'settlements') &&
              (q.isEmpty ||
                  (s.note ?? '').toLowerCase().contains(q) ||
                  (membersById[s.fromMemberId]?.displayName ?? '')
                      .toLowerCase()
                      .contains(q) ||
                  (membersById[s.toMemberId]?.displayName ?? '')
                      .toLowerCase()
                      .contains(q)),
        ExpenseFeedEntry(expense: final e) => (() {
          final matchesFilter = switch (_selectedFilter) {
            'all' => true,
            'settlements' => false,
            'receipts' =>
              (e.receiptImageBase64?.isNotEmpty == true) ||
                  (e.receiptNote?.isNotEmpty == true),
            final cat => e.category.toLowerCase() == cat,
          };
          if (!matchesFilter) return false;
          if (q.isEmpty) return true;
          return e.title.toLowerCase().contains(q) ||
              e.category.toLowerCase().contains(q) ||
              (e.receiptNote ?? '').toLowerCase().contains(q) ||
              (membersById[e.paidByMemberId]?.displayName ?? '')
                  .toLowerCase()
                  .contains(q);
        })(),
      };
    }).toList();

    return Container(
      color: SplitColors.obsidian,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Group Header
          Container(
            padding: const EdgeInsets.fromLTRB(
              SplitSpacing.lg,
              SplitSpacing.md,
              SplitSpacing.lg,
              SplitSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: SplitColors.surface,
              border: Border(
                bottom: BorderSide(color: SplitColors.border, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (widget.onOpenGroupsDrawer != null) ...[
                      IconButton(
                        tooltip: 'Groups',
                        onPressed: widget.onOpenGroupsDrawer,
                        icon: const Icon(Icons.menu_rounded),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: SplitColors.emeraldSoft,
                        borderRadius: SplitRadii.inputRadius,
                        border: Border.all(color: SplitColors.emeraldBorder),
                      ),
                      child: Icon(
                        groupIconFor(widget.group.iconName),
                        size: 20,
                        color: SplitColors.emerald,
                      ),
                    ),
                    const SizedBox(width: SplitSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  widget.group.name,
                                  style: theme.textTheme.headlineSmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: SplitSpacing.xs),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: SplitDecorations.statusPill(
                                  background: SplitColors.surfaceElevated,
                                  borderColor: SplitColors.borderStrong,
                                ),
                                child: Text(
                                  widget.group.currencyCode,
                                  style: SplitTypography.mono(
                                    fontSize: 10.5,
                                    color: SplitColors.textSecondary,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${widget.feedEntries.length} activity entries · ${widget.members.length} members',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: SplitSpacing.xs),
                    if (widget.onExportCsv != null) ...[
                      IconButton(
                        tooltip: 'Export CSV Summary',
                        onPressed: widget.onExportCsv,
                        icon: const Icon(
                          Icons.download_rounded,
                          size: 19,
                        ),
                        color: SplitColors.textSecondary,
                      ),
                      const SizedBox(width: 2),
                    ],
                    OutlinedButton.icon(
                      onPressed: widget.onSettleUp,
                      icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                      label: const Text('Settle Up'),
                    ),
                    const SizedBox(width: SplitSpacing.xs),
                    ElevatedButton.icon(
                      onPressed: widget.onAddExpense,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Expense'),
                    ),
                    if (widget.onOpenInspectorDrawer != null) ...[
                      const SizedBox(width: SplitSpacing.xs),
                      IconButton(
                        tooltip: 'Simplified Debts & Graph',
                        onPressed: widget.onOpenInspectorDrawer,
                        icon: const Icon(
                          Icons.hub_outlined,
                          color: SplitColors.emerald,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: SplitSpacing.sm),

                // Member chips row
                Wrap(
                  spacing: SplitSpacing.xs,
                  runSpacing: SplitSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final member in widget.members)
                      Container(
                        padding: EdgeInsets.fromLTRB(
                          4,
                          3,
                          widget.onRemoveMember != null &&
                                  member.id != widget.activeMemberId
                              ? 4
                              : 10,
                          3,
                        ),
                        decoration: SplitDecorations.statusPill(
                          background: SplitColors.surfaceRecessed,
                          borderColor: SplitColors.border,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MemberAvatar(
                              name: member.displayName,
                              colorHex: member.avatarColorHex,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              member.displayName,
                              style: const TextStyle(
                                fontSize: 12,
                                color: SplitColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (widget.onRemoveMember != null &&
                                member.id != widget.activeMemberId) ...[
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: () => widget.onRemoveMember!(member),
                                borderRadius: SplitRadii.pillRadius,
                                child: const Padding(
                                  padding: EdgeInsets.all(2),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 13,
                                    color: SplitColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ActionChip(
                      avatar: const Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 14,
                        color: SplitColors.emerald,
                      ),
                      label: const Text(
                        'Add Member',
                        style: TextStyle(
                          fontSize: 12,
                          color: SplitColors.emerald,
                        ),
                      ),
                      backgroundColor: SplitColors.emeraldSoft,
                      side: const BorderSide(color: SplitColors.emeraldBorder),
                      onPressed: widget.onAddMember,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Instant search + filter chip bar
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SplitSpacing.lg,
              vertical: SplitSpacing.xs + 2,
            ),
            decoration: const BoxDecoration(
              color: SplitColors.surfaceRecessed,
              border: Border(
                bottom: BorderSide(color: SplitColors.border, width: 1),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 240,
                  child: TextField(
                    controller: _feedSearchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: const TextStyle(fontSize: 12.5),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Search feed or receipt notes…',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 16,
                        color: SplitColors.textMuted,
                      ),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded, size: 14),
                              onPressed: () {
                                _feedSearchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: SplitSpacing.sm),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterChip('all', 'All'),
                        const SizedBox(width: 6),
                        _filterChip(
                          'receipts',
                          'With Receipts',
                          icon: Icons.receipt_long_rounded,
                        ),
                        const SizedBox(width: 6),
                        _filterChip(
                          'settlements',
                          'Settlements',
                          icon: Icons.swap_horiz_rounded,
                        ),
                        for (final cat in kExpenseCategories.take(6)) ...[
                          const SizedBox(width: 6),
                          _filterChip(cat.key, cat.label, icon: cat.icon),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Feed body
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: SplitColors.textMuted,
                        ),
                        const SizedBox(height: SplitSpacing.sm),
                        Text(
                          widget.feedEntries.isEmpty
                              ? 'No expenses yet in ${widget.group.name}'
                              : 'No entries match your active filters.',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: SplitSpacing.xs),
                        Text(
                          widget.feedEntries.isEmpty
                              ? 'Press Ctrl+E or click below to log your first bill.'
                              : 'Try clearing the search query or selecting All.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: SplitSpacing.md),
                        if (widget.feedEntries.isEmpty)
                          ElevatedButton.icon(
                            onPressed: widget.onAddExpense,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add First Expense'),
                          )
                        else
                          OutlinedButton.icon(
                            onPressed: () {
                              _feedSearchCtrl.clear();
                              setState(() {
                                _searchQuery = '';
                                _selectedFilter = 'all';
                              });
                            },
                            icon: const Icon(
                              Icons.filter_alt_off_rounded,
                              size: 16,
                            ),
                            label: const Text('Clear Filters'),
                          ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(SplitSpacing.lg),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: SplitSpacing.xs + 2),
                    itemBuilder: (context, index) {
                      final entry = filtered[index];
                      return switch (entry) {
                        ExpenseFeedEntry() => _ExpenseFeedCard(
                          entry: entry,
                          membersById: membersById,
                          activeMemberId: widget.activeMemberId,
                          currencyCode: widget.group.currencyCode,
                          isPreviewSelected:
                              entry.expense.id != null &&
                              entry.expense.id ==
                                  widget.selectedPreviewExpenseId,
                          onTap: () => widget.onPreviewReceipt(entry),
                          onEdit: () => widget.onEditExpense(entry.expense),
                        ),
                        SettlementFeedEntry() => _SettlementFeedCard(
                          settlement: entry.settlement,
                          membersById: membersById,
                          currencyCode: widget.group.currencyCode,
                        ),
                      };
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String key, String label, {IconData? icon}) {
    final selected = _selectedFilter == key;
    return ChoiceChip(
      avatar: icon == null
          ? null
          : Icon(
              icon,
              size: 13,
              color: selected ? SplitColors.emerald : SplitColors.textMuted,
            ),
      label: Text(
        label,
        style: const TextStyle(fontSize: 11.5),
      ),
      selected: selected,
      onSelected: (_) => setState(() => _selectedFilter = key),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ExpenseFeedCard extends StatelessWidget {
  const _ExpenseFeedCard({
    required this.entry,
    required this.membersById,
    required this.activeMemberId,
    required this.currencyCode,
    required this.isPreviewSelected,
    required this.onTap,
    required this.onEdit,
  });

  final ExpenseFeedEntry entry;
  final Map<UuidValue, GroupMember> membersById;
  final UuidValue? activeMemberId;
  final String currencyCode;
  final bool isPreviewSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final expense = entry.expense;
    final category = categoryInfoFor(expense.category);
    final payer = membersById[expense.paidByMemberId];
    final hasReceipt =
        (expense.receiptImageBase64?.isNotEmpty == true) ||
        (expense.receiptNote?.isNotEmpty == true);
    final splitMode = SplitMode.fromStorage(expense.splitType);

    // Active user's net impact on this specific expense.
    var userDelta = 0;
    if (activeMemberId != null) {
      if (expense.paidByMemberId == activeMemberId) {
        userDelta += expense.amountCents;
      }
      for (final split in entry.splits) {
        if (split.memberId == activeMemberId) {
          userDelta -= split.owedCents;
        }
      }
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: SplitRadii.cardRadius,
        child: Container(
          padding: const EdgeInsets.all(SplitSpacing.md),
          decoration: SplitDecorations.card(
            color: isPreviewSelected
                ? SplitColors.surfaceElevated
                : SplitColors.surface,
            borderColor: isPreviewSelected
                ? SplitColors.emeraldBorder
                : SplitColors.border,
          ),
          child: Row(
            children: [
              // Category badge
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: category.accent.withValues(alpha: 0.14),
                  borderRadius: SplitRadii.inputRadius,
                  border: Border.all(
                    color: category.accent.withValues(alpha: 0.4),
                  ),
                ),
                child: Icon(category.icon, size: 20, color: category.accent),
              ),
              const SizedBox(width: SplitSpacing.sm + 2),

              // Main info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            expense.title,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: SplitColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasReceipt) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message:
                                expense.receiptImageBase64?.isNotEmpty == true
                                ? 'Receipt photo & notes attached'
                                : 'Receipt notes attached',
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: SplitDecorations.statusPill(
                                background: SplitColors.amberSoft,
                                borderColor: SplitColors.amberBorder,
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.receipt_long_rounded,
                                    size: 11,
                                    color: SplitColors.amber,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    'Receipt',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: SplitColors.amber,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: SplitSpacing.xs,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${payer?.displayName ?? 'Unknown'} paid ${formatCurrencyCents(expense.amountCents, currencyCode: currencyCode)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: SplitColors.textSecondary,
                          ),
                        ),
                        const Text(
                          '•',
                          style: TextStyle(color: SplitColors.textMuted),
                        ),
                        Text(
                          formatShortDate(expense.incurredAt),
                          style: const TextStyle(
                            fontSize: 12,
                            color: SplitColors.textMuted,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: SplitDecorations.statusPill(
                            background: SplitColors.surfaceRecessed,
                            borderColor: SplitColors.border,
                          ),
                          child: Text(
                            '${splitMode.label} · ${entry.splits.length}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: SplitColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: SplitSpacing.sm),

              // Right delta column
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    userDelta > 0
                        ? 'you lent'
                        : userDelta < 0
                        ? 'you owe'
                        : 'no stake',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: SplitColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    userDelta == 0
                        ? formatCurrencyCents(0, currencyCode: currencyCode)
                        : formatCurrencyCents(
                            userDelta,
                            currencyCode: currencyCode,
                            showSign: true,
                          ),
                    style: SplitTypography.rowAmount(
                      color: SplitColors.balanceColor(userDelta),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: SplitSpacing.xs),
              IconButton(
                tooltip: 'Edit expense',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 17),
                color: SplitColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettlementFeedCard extends StatelessWidget {
  const _SettlementFeedCard({
    required this.settlement,
    required this.membersById,
    required this.currencyCode,
  });

  final Settlement settlement;
  final Map<UuidValue, GroupMember> membersById;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final fromName =
        membersById[settlement.fromMemberId]?.displayName ?? 'Member';
    final toName = membersById[settlement.toMemberId]?.displayName ?? 'Member';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SplitSpacing.md,
        vertical: SplitSpacing.sm + 2,
      ),
      decoration: SplitDecorations.card(
        color: SplitColors.emeraldSoft,
        borderColor: SplitColors.emeraldBorder,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Color(0x2E00FF66),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 18,
              color: SplitColors.emerald,
            ),
          ),
          const SizedBox(width: SplitSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: SplitColors.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text: fromName,
                        style: const TextStyle(
                          color: SplitColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ' paid '),
                      TextSpan(
                        text: toName,
                        style: const TextStyle(
                          color: SplitColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  [
                    'Settlement',
                    formatShortDate(settlement.settledAt),
                    if (settlement.note?.isNotEmpty == true) settlement.note!,
                  ].join(' · '),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: SplitColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatCurrencyCents(
              settlement.amountCents,
              currencyCode: currencyCode,
            ),
            style: SplitTypography.rowAmount(color: SplitColors.emerald),
          ),
        ],
      ),
    );
  }
}
