import 'dart:convert';
import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../models/split_types.dart';
import '../theme/split_theme.dart';
import 'member_avatar.dart';

/// Quick preview drawer for inspecting an expense's offline receipt image,
/// itemized notes, and member split breakdown.
class ReceiptPreviewDrawer extends StatelessWidget {
  const ReceiptPreviewDrawer({
    super.key,
    required this.expense,
    required this.splits,
    required this.membersById,
    required this.currencyCode,
    required this.onClose,
    required this.onEdit,
  });

  final Expense expense;
  final List<ExpenseSplit> splits;
  final Map<UuidValue, GroupMember> membersById;
  final String currencyCode;
  final VoidCallback onClose;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = categoryInfoFor(expense.category);
    final payer = membersById[expense.paidByMemberId];
    final imageBase64 = expense.receiptImageBase64;
    final receiptBytes = _decodeBase64(imageBase64);

    return Container(
      width: 360,
      decoration: const BoxDecoration(
        color: SplitColors.surface,
        border: Border(
          left: BorderSide(color: SplitColors.border, width: 1),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SplitSpacing.md,
              vertical: SplitSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: SplitColors.surfaceRecessed,
              border: Border(
                bottom: BorderSide(color: SplitColors.border, width: 1),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  size: 18,
                  color: SplitColors.amber,
                ),
                const SizedBox(width: SplitSpacing.xs),
                Expanded(
                  child: Text(
                    'Receipt & Breakdown',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit expense',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  color: SplitColors.textSecondary,
                ),
                IconButton(
                  tooltip: 'Close preview',
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: SplitColors.textSecondary,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(SplitSpacing.md),
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(SplitSpacing.md),
                  decoration: SplitDecorations.card(
                    color: SplitColors.surfaceRecessed,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: category.accent.withValues(alpha: 0.14),
                              borderRadius: SplitRadii.inputRadius,
                              border: Border.all(
                                color: category.accent.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Icon(
                              category.icon,
                              size: 18,
                              color: category.accent,
                            ),
                          ),
                          const SizedBox(width: SplitSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  expense.title,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  '${category.label} · ${formatShortDate(expense.incurredAt)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SplitSpacing.md),
                      Text(
                        formatCurrencyCents(
                          expense.amountCents,
                          currencyCode: currencyCode,
                        ),
                        style: SplitTypography.heroAmount(
                          color: SplitColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: SplitSpacing.xs),
                      Row(
                        children: [
                          MemberAvatar(
                            name: payer?.displayName ?? 'Member',
                            colorHex: payer?.avatarColorHex,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Paid by ${payer?.displayName ?? 'Unknown'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: SplitColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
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
                              SplitMode.fromStorage(expense.splitType).label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: SplitColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: SplitSpacing.md),

                // Receipt Image
                Text('ATTACHED RECEIPT', style: theme.textTheme.labelSmall),
                const SizedBox(height: SplitSpacing.xs),
                if (receiptBytes != null)
                  ClipRRect(
                    borderRadius: SplitRadii.cardRadius,
                    child: Container(
                      decoration: SplitDecorations.card(
                        color: SplitColors.obsidian,
                      ),
                      child: Image.memory(
                        receiptBytes,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Padding(
                          padding: EdgeInsets.all(SplitSpacing.lg),
                          child: Center(
                            child: Text('Could not decode receipt image.'),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(SplitSpacing.md),
                    decoration: SplitDecorations.card(
                      color: SplitColors.surfaceRecessed,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.image_not_supported_outlined,
                          size: 18,
                          color: SplitColors.textMuted,
                        ),
                        const SizedBox(width: SplitSpacing.xs),
                        Expanded(
                          child: Text(
                            'No photo attached offline.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        TextButton(
                          onPressed: onEdit,
                          child: const Text('Attach'),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: SplitSpacing.md),

                // Receipt Notes
                Text(
                  'ITEMIZED NOTES (OFFLINE)',
                  style: theme.textTheme.labelSmall,
                ),
                const SizedBox(height: SplitSpacing.xs),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(SplitSpacing.sm),
                  decoration: SplitDecorations.card(
                    color: SplitColors.surfaceRecessed,
                  ),
                  child: SelectableText(
                    expense.receiptNote?.trim().isNotEmpty == true
                        ? expense.receiptNote!
                        : 'No itemized receipt notes recorded.',
                    style: SplitTypography.mono(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                      color: expense.receiptNote?.trim().isNotEmpty == true
                          ? SplitColors.textPrimary
                          : SplitColors.textMuted,
                      letterSpacing: 0,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: SplitSpacing.md),

                // Split breakdown
                Text('SPLIT BREAKDOWN', style: theme.textTheme.labelSmall),
                const SizedBox(height: SplitSpacing.xs),
                Container(
                  decoration: SplitDecorations.card(
                    color: SplitColors.surfaceRecessed,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < splits.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _SplitRowTile(
                          member: membersById[splits[i].memberId],
                          split: splits[i],
                          currencyCode: currencyCode,
                          isPayer: splits[i].memberId == expense.paidByMemberId,
                        ),
                      ],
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

  Uint8List? _decodeBase64(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final clean = raw.contains(',') ? raw.split(',').last : raw;
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }
}

class _SplitRowTile extends StatelessWidget {
  const _SplitRowTile({
    required this.member,
    required this.split,
    required this.currencyCode,
    required this.isPayer,
  });

  final GroupMember? member;
  final ExpenseSplit split;
  final String currencyCode;
  final bool isPayer;

  @override
  Widget build(BuildContext context) {
    final shareLabel = split.shareValue != null
        ? ' (${split.shareValue!.toStringAsFixed(split.shareValue! % 1 == 0 ? 0 : 1)}%)'
        : '';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SplitSpacing.sm,
        vertical: SplitSpacing.xs + 2,
      ),
      child: Row(
        children: [
          MemberAvatar(
            name: member?.displayName ?? '?',
            colorHex: member?.avatarColorHex,
            size: 26,
          ),
          const SizedBox(width: SplitSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${member?.displayName ?? 'Unknown'}$shareLabel',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: SplitColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isPayer)
                  Text(
                    'Paid bill',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: SplitColors.emerald,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            formatCurrencyCents(split.owedCents, currencyCode: currencyCode),
            style: SplitTypography.rowAmount(
              color: isPayer ? SplitColors.emerald : SplitColors.crimson,
            ),
          ),
        ],
      ),
    );
  }
}
