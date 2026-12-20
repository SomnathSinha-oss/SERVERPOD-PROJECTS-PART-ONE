import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../models/split_types.dart';
import '../theme/split_theme.dart';
import 'debt_graph_painter.dart';
import 'member_avatar.dart';

/// Right Inspector Panel showing Simplified Min-Cash-Flow Debts, a toggleable
/// CustomPainter Visual Debt Graph, and proportional Member Net Balances.
class RightInspectorPanel extends StatefulWidget {
  const RightInspectorPanel({
    super.key,
    required this.group,
    required this.members,
    required this.summary,
    required this.onSettleDebt,
  });

  final ExpenseGroup group;
  final List<GroupMember> members;
  final GroupBalanceSummary summary;
  final void Function(SimplifiedDebt debt) onSettleDebt;

  @override
  State<RightInspectorPanel> createState() => _RightInspectorPanelState();
}

class _RightInspectorPanelState extends State<RightInspectorPanel> {
  bool _showGraph = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final membersById = <UuidValue, GroupMember>{
      for (final m in widget.members)
        if (m.id != null) m.id!: m,
    };
    final currency = widget.group.currencyCode;
    final debts = widget.summary.simplifiedDebts;

    final maxAbsBalance = widget.summary.memberBalances.values.fold<int>(
      1,
      (prev, v) => math.max(prev, v.abs()),
    );

    final sortedMembers = [...widget.members]
      ..sort((a, b) {
        final ba = a.id == null
            ? 0
            : (widget.summary.memberBalances[a.id!] ?? 0);
        final bb = b.id == null
            ? 0
            : (widget.summary.memberBalances[b.id!] ?? 0);
        return bb.compareTo(ba);
      });

    return Container(
      color: SplitColors.surfaceRecessed,
      child: ListView(
        padding: const EdgeInsets.all(SplitSpacing.md),
        children: [
          // Header + View Toggle
          Row(
            children: [
              const Icon(
                Icons.hub_rounded,
                size: 16,
                color: SplitColors.emerald,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'SIMPLIFIED DEBTS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: SplitColors.textSecondary,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: SplitDecorations.card(
                  color: SplitColors.obsidian,
                  radius: SplitRadii.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ToggleIconChip(
                      icon: Icons.account_tree_outlined,
                      tooltip: 'Visual Debt Graph',
                      selected: _showGraph,
                      onTap: () => setState(() => _showGraph = true),
                    ),
                    _ToggleIconChip(
                      icon: Icons.view_agenda_outlined,
                      tooltip: 'Compact Transfers Only',
                      selected: !_showGraph,
                      onTap: () => setState(() => _showGraph = false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SplitSpacing.xs),
          Text(
            debts.isEmpty
                ? 'All Settled Up! Zero pending transfers.'
                : '${debts.length} minimal transfer${debts.length == 1 ? '' : 's'} settle the entire group.',
            style: theme.textTheme.bodySmall,
          ),

          const SizedBox(height: SplitSpacing.sm),

          // Toggleable Visual Debt Graph
          if (_showGraph) ...[
            DebtGraphView(
              members: widget.members,
              summary: widget.summary,
              currencyCode: currency,
              height: 256,
            ),
            const SizedBox(height: SplitSpacing.md),
          ],

          // Who Pays Whom Transfer Cards
          if (debts.isEmpty)
            Container(
              padding: const EdgeInsets.all(SplitSpacing.md),
              decoration: SplitDecorations.card(
                color: SplitColors.emeraldSoft,
                borderColor: SplitColors.emeraldBorder,
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.verified_rounded,
                    color: SplitColors.emerald,
                    size: 18,
                  ),
                  SizedBox(width: SplitSpacing.xs),
                  Expanded(
                    child: Text(
                      'All Settled Up! Every balance is at zero.',
                      style: TextStyle(
                        color: SplitColors.emerald,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            for (final debt in debts)
              Padding(
                padding: const EdgeInsets.only(bottom: SplitSpacing.xs),
                child: _SimplifiedDebtCard(
                  fromMember: membersById[debt.fromMemberId],
                  toMember: membersById[debt.toMemberId],
                  amountCents: debt.amountCents,
                  currencyCode: currency,
                  onSettle: () => widget.onSettleDebt(debt),
                ),
              ),

          const SizedBox(height: SplitSpacing.lg),
          const Divider(height: 1),
          const SizedBox(height: SplitSpacing.md),

          // Member Net Balances
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                size: 16,
                color: SplitColors.info,
              ),
              const SizedBox(width: 6),
              Text(
                'MEMBER NET BALANCES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: SplitColors.textSecondary,
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),
          const SizedBox(height: SplitSpacing.sm),

          Container(
            padding: const EdgeInsets.all(SplitSpacing.sm),
            decoration: SplitDecorations.card(color: SplitColors.surface),
            child: Column(
              children: [
                for (var i = 0; i < sortedMembers.length; i++) ...[
                  if (i > 0) const SizedBox(height: SplitSpacing.sm),
                  _MemberBalanceBar(
                    member: sortedMembers[i],
                    balanceCents: sortedMembers[i].id == null
                        ? 0
                        : (widget.summary.memberBalances[sortedMembers[i]
                                  .id!] ??
                              0),
                    maxAbsBalance: maxAbsBalance,
                    currencyCode: currency,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: SplitSpacing.md),

          // Group Spend Telemetry
          Container(
            padding: const EdgeInsets.all(SplitSpacing.sm + 2),
            decoration: SplitDecorations.card(color: SplitColors.obsidian),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL SPENT', style: theme.textTheme.labelSmall),
                      const SizedBox(height: 2),
                      Text(
                        formatCurrencyCents(
                          widget.summary.totalSpentCents,
                          currencyCode: currency,
                        ),
                        style: SplitTypography.rowAmount(
                          color: SplitColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 28, color: SplitColors.border),
                const SizedBox(width: SplitSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('YOUR NET', style: theme.textTheme.labelSmall),
                      const SizedBox(height: 2),
                      Text(
                        formatCurrencyCents(
                          widget.summary.activeMemberNetCents,
                          currencyCode: currency,
                          showSign: true,
                        ),
                        style: SplitTypography.rowAmount(
                          color: SplitColors.balanceColor(
                            widget.summary.activeMemberNetCents,
                          ),
                        ),
                      ),
                    ],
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

class _ToggleIconChip extends StatelessWidget {
  const _ToggleIconChip({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: selected ? SplitColors.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            size: 15,
            color: selected ? SplitColors.emerald : SplitColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _SimplifiedDebtCard extends StatelessWidget {
  const _SimplifiedDebtCard({
    required this.fromMember,
    required this.toMember,
    required this.amountCents,
    required this.currencyCode,
    required this.onSettle,
  });

  final GroupMember? fromMember;
  final GroupMember? toMember;
  final int amountCents;
  final String currencyCode;
  final VoidCallback onSettle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SplitSpacing.sm),
      decoration: SplitDecorations.card(color: SplitColors.surface),
      child: Row(
        children: [
          MemberAvatar(
            name: fromMember?.displayName ?? '?',
            colorHex: fromMember?.avatarColorHex,
            size: 26,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: SplitColors.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text: fromMember?.displayName ?? 'Unknown',
                        style: const TextStyle(
                          color: SplitColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: '  →  '),
                      TextSpan(
                        text: toMember?.displayName ?? 'Unknown',
                        style: const TextStyle(
                          color: SplitColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  formatCurrencyCents(amountCents, currencyCode: currencyCode),
                  style: SplitTypography.rowAmount(color: SplitColors.amber),
                ),
              ],
            ),
          ),
          const SizedBox(width: SplitSpacing.xs),
          OutlinedButton(
            onPressed: onSettle,
            style: OutlinedButton.styleFrom(
              foregroundColor: SplitColors.emerald,
              side: const BorderSide(color: SplitColors.emeraldBorder),
              backgroundColor: SplitColors.emeraldSoft,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Settle',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberBalanceBar extends StatelessWidget {
  const _MemberBalanceBar({
    required this.member,
    required this.balanceCents,
    required this.maxAbsBalance,
    required this.currencyCode,
  });

  final GroupMember member;
  final int balanceCents;
  final int maxAbsBalance;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final color = SplitColors.balanceColor(balanceCents);
    final fraction = (balanceCents.abs() / maxAbsBalance).clamp(0.0, 1.0);
    final standingLabel = balanceCents > 0
        ? 'owed'
        : balanceCents < 0
        ? 'owes'
        : 'settled';

    return Column(
      children: [
        Row(
          children: [
            MemberAvatar(
              name: member.displayName,
              colorHex: member.avatarColorHex,
              size: 24,
            ),
            const SizedBox(width: SplitSpacing.xs),
            Expanded(
              child: Text(
                member.displayName,
                style: const TextStyle(
                  fontSize: 13,
                  color: SplitColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              standingLabel,
              style: const TextStyle(
                fontSize: 10.5,
                color: SplitColors.textMuted,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              formatCurrencyCents(
                balanceCents,
                currencyCode: currencyCode,
                showSign: true,
              ),
              style: SplitTypography.badgeAmount(color: color),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: SplitRadii.pillRadius,
          child: Container(
            height: 5,
            color: SplitColors.obsidian,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: balanceCents == 0 ? 0.0 : math.max(0.04, fraction),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: SplitRadii.pillRadius,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
