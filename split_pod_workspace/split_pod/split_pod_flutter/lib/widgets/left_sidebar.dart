// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../controllers/split_pod_controller.dart';
import '../models/split_types.dart';
import '../theme/split_theme.dart';
import 'sync_status_pill.dart';

/// Left Sidebar (Groups & Sync Explorer) for SplitPod's 3-pane workspace.
class LeftSidebar extends StatelessWidget {
  const LeftSidebar({
    super.key,
    required this.controller,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onCreateGroup,
    required this.onOpenQuickSearch,
    required this.onGroupSelected,
    this.onDeleteGroup,
    this.onSignOut,
  });

  final SplitPodController controller;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onCreateGroup;
  final VoidCallback onOpenQuickSearch;
  final ValueChanged<ExpenseGroup> onGroupSelected;
  final ValueChanged<ExpenseGroup>? onDeleteGroup;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overall = controller.overallBalanceSummary;
    final query = searchQuery.trim().toLowerCase();

    final filteredGroups = controller.groups.where((group) {
      if (query.isEmpty) return true;
      if (group.name.toLowerCase().contains(query)) return true;
      final groupId = group.id;
      if (groupId == null) return false;
      return controller
          .expensesForGroup(groupId)
          .any(
            (e) =>
                e.title.toLowerCase().contains(query) ||
                e.category.toLowerCase().contains(query),
          );
    }).toList();

    return Container(
      color: SplitColors.surfaceRecessed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand + Sync Status Pill
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SplitSpacing.md,
              SplitSpacing.md,
              SplitSpacing.md,
              SplitSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: SplitColors.emeraldSoft,
                    borderRadius: SplitRadii.inputRadius,
                    border: Border.all(color: SplitColors.emeraldBorder),
                  ),
                  child: const Icon(
                    Icons.call_split_rounded,
                    size: 18,
                    color: SplitColors.emerald,
                  ),
                ),
                const SizedBox(width: SplitSpacing.xs),
                Expanded(
                  child: Text(
                    'SplitPod',
                    style: theme.textTheme.titleLarge?.copyWith(
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                SyncStatusPill(
                  state: controller.syncState,
                  pendingOpsCount: controller.pendingOpsCount,
                  onTap: controller.triggerSync,
                ),
              ],
            ),
          ),

          // Overall Net Balance Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SplitSpacing.md),
            child: Container(
              padding: const EdgeInsets.all(SplitSpacing.sm + 2),
              decoration: SplitDecorations.card(color: SplitColors.obsidian),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'NET POSITION',
                          style: theme.textTheme.labelSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: SplitSpacing.xs),
                      Flexible(
                        child: Text(
                          formatCurrencyCents(
                            overall.netCents,
                            showSign: true,
                          ),
                          style: SplitTypography.badgeAmount(
                            color: SplitColors.balanceColor(overall.netCents),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SplitSpacing.xs + 2),
                  Row(
                    children: [
                      Expanded(
                        child: _BalanceColumn(
                          label: 'You are owed',
                          cents: overall.totalOwedToYouCents,
                          color: SplitColors.emerald,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 32,
                        color: SplitColors.border,
                      ),
                      const SizedBox(width: SplitSpacing.sm),
                      Expanded(
                        child: _BalanceColumn(
                          label: 'You owe',
                          cents: overall.totalYouOweCents,
                          color: SplitColors.crimson,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: SplitSpacing.sm),

          // + New Group button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SplitSpacing.md),
            child: OutlinedButton.icon(
              onPressed: onCreateGroup,
              icon: const Icon(
                Icons.add_rounded,
                size: 17,
                color: SplitColors.emerald,
              ),
              label: const Text('New Group'),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                backgroundColor: SplitColors.surface,
                side: const BorderSide(color: SplitColors.borderStrong),
              ),
            ),
          ),

          const SizedBox(height: SplitSpacing.sm),

          // Search bar (with Ctrl+K hint)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SplitSpacing.md),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Filter groups or expenses…',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 16,
                  color: SplitColors.textMuted,
                ),
                suffixIcon: InkWell(
                  onTap: onOpenQuickSearch,
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: SplitDecorations.card(
                      color: SplitColors.surfaceElevated,
                      radius: 4,
                    ),
                    child: Text(
                      '⌘K',
                      style: SplitTypography.mono(
                        fontSize: 10,
                        color: SplitColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: SplitSpacing.md),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SplitSpacing.md),
            child: Row(
              children: [
                Text(
                  'EXPENSE GROUPS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 0.9,
                  ),
                ),
                const Spacer(),
                Text(
                  '${filteredGroups.length}',
                  style: SplitTypography.badgeAmount(
                    color: SplitColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SplitSpacing.xs),

          // Group list
          Expanded(
            child: filteredGroups.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(SplitSpacing.lg),
                      child: Text(
                        query.isEmpty
                            ? 'No groups yet. Create one to start splitting.'
                            : 'No groups match "$searchQuery".',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SplitSpacing.sm,
                      vertical: SplitSpacing.xxs,
                    ),
                    itemCount: filteredGroups.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final group = filteredGroups[index];
                      final groupId = group.id;
                      final selected =
                          groupId != null &&
                          groupId == controller.selectedGroupId;
                      final memberCount = groupId == null
                          ? 0
                          : controller.membersForGroup(groupId).length;
                      final net = groupId == null
                          ? 0
                          : controller
                                .balanceSummaryForGroup(groupId)
                                .activeMemberNetCents;

                      return _GroupListTile(
                        group: group,
                        selected: selected,
                        memberCount: memberCount,
                        netCents: net,
                        onTap: () => onGroupSelected(group),
                        onDelete: onDeleteGroup == null
                            ? null
                            : () => onDeleteGroup!(group),
                      );
                    },
                  ),
          ),

          // Keyboard shortcut legend + sign-out footer
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SplitSpacing.sm,
              vertical: SplitSpacing.xs + 2,
            ),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: SplitColors.border, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: SplitSpacing.xs,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _shortcutBadge('Ctrl+E', 'Add'),
                      _shortcutBadge('Ctrl+K', 'Find'),
                    ],
                  ),
                ),
                if (onSignOut != null)
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: onSignOut,
                    icon: const Icon(Icons.logout_rounded, size: 16),
                    color: SplitColors.textMuted,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shortcutBadge(String keys, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: SplitDecorations.card(
            color: SplitColors.surface,
            radius: 4,
          ),
          child: Text(
            keys,
            style: SplitTypography.mono(
              fontSize: 9.5,
              color: SplitColors.textSecondary,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: SplitColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _BalanceColumn extends StatelessWidget {
  const _BalanceColumn({
    required this.label,
    required this.cents,
    required this.color,
  });

  final String label;
  final int cents;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: SplitColors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          formatCurrencyCents(cents),
          style: SplitTypography.rowAmount(color: color),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _GroupListTile extends StatelessWidget {
  const _GroupListTile({
    required this.group,
    required this.selected,
    required this.memberCount,
    required this.netCents,
    required this.onTap,
    this.onDelete,
  });

  final ExpenseGroup group;
  final bool selected;
  final int memberCount;
  final int netCents;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final balanceColor = SplitColors.balanceColor(netCents);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: SplitRadii.inputRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SplitSpacing.sm,
            vertical: SplitSpacing.xs + 3,
          ),
          decoration: BoxDecoration(
            color: selected ? SplitColors.surfaceElevated : Colors.transparent,
            borderRadius: SplitRadii.inputRadius,
            border: Border.all(
              color: selected ? SplitColors.borderStrong : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: selected
                      ? SplitColors.emeraldSoft
                      : SplitColors.surface,
                  borderRadius: SplitRadii.inputRadius,
                  border: Border.all(
                    color: selected
                        ? SplitColors.emeraldBorder
                        : SplitColors.border,
                  ),
                ),
                child: Icon(
                  groupIconFor(group.iconName),
                  size: 17,
                  color: selected
                      ? SplitColors.emerald
                      : SplitColors.textSecondary,
                ),
              ),
              const SizedBox(width: SplitSpacing.xs + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: SplitColors.textPrimary,
                      ),
                    ),
                    Text(
                      '$memberCount member${memberCount == 1 ? '' : 's'} · ${group.currencyCode}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: SplitColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SplitSpacing.xs),
              Text(
                netCents == 0
                    ? 'Settled'
                    : formatCurrencyCents(
                        netCents,
                        currencyCode: group.currencyCode,
                        showSign: true,
                      ),
                style: SplitTypography.badgeAmount(
                  color: netCents == 0 ? SplitColors.textMuted : balanceColor,
                ),
              ),
              if (selected && onDelete != null) ...[
                const SizedBox(width: 2),
                IconButton(
                  tooltip: 'Delete group',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 15),
                  color: SplitColors.textMuted,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 24,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
