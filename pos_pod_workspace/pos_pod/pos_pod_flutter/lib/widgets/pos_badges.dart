// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/pos_controller.dart';
import '../theme/pos_theme.dart';

/// Live CRDT synchronization status badge (`Offline`, `Syncing`, `Synced`).
class SyncStatusPill extends StatelessWidget {
  const SyncStatusPill({
    super.key,
    required this.status,
    this.detail,
    this.onTap,
  });

  final SyncStatus status;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      SyncStatus.offline => ('Offline', PosColors.amber, Icons.cloud_off),
      SyncStatus.syncing => ('Syncing', PosColors.cyan, Icons.sync),
      SyncStatus.synced => ('Synced', PosColors.emerald, Icons.cloud_done),
    };

    final pill = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PosSpacing.md,
        vertical: PosSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: PosRadii.borderSm,
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        children: [
          _StatusDot(color: color, pulsing: status == SyncStatus.syncing),
          const SizedBox(width: PosSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label.toUpperCase(),
                  style: PosTypography.badgeMono.copyWith(
                    color: color,
                    letterSpacing: 0.8,
                  ),
                ),
                if (detail != null && detail!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: PosColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(icon, size: 15, color: color),
        ],
      ),
    );

    if (onTap == null) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: PosRadii.borderSm,
      child: pill,
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color, required this.pulsing});

  final Color color;
  final bool pulsing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: pulsing ? 0.75 : 0.45),
            blurRadius: pulsing ? 8 : 5,
            spreadRadius: pulsing ? 1 : 0,
          ),
        ],
      ),
    );
  }
}

/// Stock health pill (`In Stock`, `Low Stock`, `Critical`, `Out of Stock`).
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({
    super.key,
    required this.quantity,
    required this.lowStockThreshold,
    this.showQuantity = false,
    this.compact = false,
  });

  final int quantity;
  final int lowStockThreshold;
  final bool showQuantity;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = PosColors.stockStatus(quantity, lowStockThreshold);
    final label = _resolveLabel();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: PosDecorations.statusPill(color),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PosTypography.badgeMono.copyWith(
                color: color,
                fontSize: compact ? 10 : 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolveLabel() {
    if (quantity <= 0) return 'OUT OF STOCK';
    if (showQuantity) {
      if (quantity <= lowStockThreshold) return '$quantity LEFT';
      return '$quantity IN STOCK';
    }
    final criticalCutoff = lowStockThreshold <= 2
        ? 1
        : (lowStockThreshold ~/ 2);
    if (quantity <= criticalCutoff) return 'CRITICAL';
    if (quantity <= lowStockThreshold) return 'LOW STOCK';
    return 'IN STOCK';
  }
}

/// Payment method badge (`CASH` emerald, `UPI` / `CARD` cyan).
class PaymentMethodBadge extends StatelessWidget {
  const PaymentMethodBadge({super.key, required this.method});

  final String method;

  @override
  Widget build(BuildContext context) {
    final color = PosColors.paymentMethod(method);
    final icon = switch (method.toLowerCase()) {
      PosPaymentMethods.upi => Icons.qr_code_2,
      PosPaymentMethods.card => Icons.credit_card,
      _ => Icons.payments_outlined,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: PosDecorations.statusPill(color),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            PosPaymentMethods.label(method).toUpperCase(),
            style: PosTypography.badgeMono.copyWith(color: color, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

/// Top-bar live daily revenue pill (`Today: ₹X,XXX • Y bills`).
class RevenuePill extends StatelessWidget {
  const RevenuePill({
    super.key,
    required this.revenue,
    required this.billsCount,
  });

  final double revenue;
  final int billsCount;

  @override
  Widget build(BuildContext context) {
    final billWord = billsCount == 1 ? 'bill' : 'bills';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PosSpacing.md,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: PosColors.emeraldTint,
        borderRadius: PosRadii.borderSm,
        border: Border.all(color: PosColors.emeraldBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.trending_up,
            size: 15,
            color: PosColors.emerald,
          ),
          const SizedBox(width: 6),
          Text(
            'Today: ${PosFormatters.inr(revenue)}',
            style: PosTypography.mono(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: PosColors.emerald,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 3,
            height: 3,
            decoration: const BoxDecoration(
              color: PosColors.emerald,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$billsCount $billWord',
            style: PosTypography.mono(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: PosColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dark-mode KPI metric tile used across the Daily Summary dashboard.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.accent = PosColors.emerald,
    this.subtitle,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PosSpacing.lg),
      decoration: PosDecorations.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: PosColors.textSecondary,
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: PosRadii.borderSm,
                  border: Border.all(
                    color: accent.withValues(alpha: 0.30),
                    width: 1,
                  ),
                ),
                child: Icon(icon, size: 15, color: accent),
              ),
            ],
          ),
          const SizedBox(height: PosSpacing.md),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PosTypography.metricValue.copyWith(
              color: accent == PosColors.emerald
                  ? PosColors.emerald
                  : PosColors.textPrimary,
              fontSize: 24,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: PosColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small keyboard shortcut hint badge (`F2`, `Ctrl+B`, `Ctrl+Enter`, `Esc`).
class KeyHintChip extends StatelessWidget {
  const KeyHintChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: PosColors.bgObsidian,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: PosColors.borderStrong, width: 1),
      ),
      child: Text(
        label,
        style: PosTypography.mono(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: PosColors.textSecondary,
        ),
      ),
    );
  }
}
