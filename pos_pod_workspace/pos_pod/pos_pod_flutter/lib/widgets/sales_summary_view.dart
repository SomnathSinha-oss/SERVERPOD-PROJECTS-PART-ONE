// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pos_pod_client/pos_pod_client.dart';

import '../controllers/pos_controller.dart';
import '../theme/pos_theme.dart';
import 'pos_badges.dart';

/// Display mode for [SalesSummaryView] so sidebar tabs can focus either section.
enum SalesSummaryMode {
  dailySummary,
  invoices,
  combined,
}

/// Sales History Ledger & Daily Summary Analytics view.
class SalesSummaryView extends StatefulWidget {
  const SalesSummaryView({
    super.key,
    required this.controller,
    required this.onDownloadPdf,
    this.mode = SalesSummaryMode.combined,
  });

  final PosController controller;
  final Future<void> Function(SaleInvoice invoice) onDownloadPdf;
  final SalesSummaryMode mode;

  @override
  State<SalesSummaryView> createState() => _SalesSummaryViewState();
}

class _SalesSummaryViewState extends State<SalesSummaryView> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _paymentFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<SaleInvoice> _filterInvoices(List<SaleInvoice> source) {
    final q = _searchQuery.trim().toLowerCase();
    return source.where((inv) {
      if (_paymentFilter != 'all' &&
          inv.paymentMethod.toLowerCase() != _paymentFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return inv.invoiceNumber.toLowerCase().contains(q) ||
          (inv.customerName?.toLowerCase().contains(q) ?? false) ||
          (inv.customerPhone?.toLowerCase().contains(q) ?? false) ||
          inv.dateKey.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final summary = widget.controller.dailySummary;
        final invoices = _filterInvoices(widget.controller.invoices);
        final showSummary = widget.mode != SalesSummaryMode.invoices;
        final showInvoices = widget.mode != SalesSummaryMode.dailySummary;

        return Container(
          color: PosColors.bgObsidian,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(PosSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showSummary) ...[
                  _SectionHeader(
                    title: 'Daily Summary',
                    subtitle: 'Performance snapshot for ${summary.dateKey}',
                    icon: Icons.insights_outlined,
                    accent: PosColors.emerald,
                  ),
                  const SizedBox(height: PosSpacing.md),
                  _KpiGrid(summary: summary),
                  const SizedBox(height: PosSpacing.md),
                  _PaymentSplitCard(summary: summary),
                  const SizedBox(height: PosSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 900;
                      final chart = _SevenDayRevenueChart(
                        points: summary.lastSevenDays,
                      );
                      final topSkus = _TopSellingSkusCard(
                        items: summary.topSellingSkus,
                      );
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: chart),
                            const SizedBox(width: PosSpacing.md),
                            Expanded(flex: 2, child: topSkus),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          chart,
                          const SizedBox(height: PosSpacing.md),
                          topSkus,
                        ],
                      );
                    },
                  ),
                ],
                if (showSummary && showInvoices)
                  const SizedBox(height: PosSpacing.xxl),
                if (showInvoices) ...[
                  _SectionHeader(
                    title: 'Sales & Invoices Ledger',
                    subtitle:
                        '${invoices.length} invoice${invoices.length == 1 ? '' : 's'} recorded locally',
                    icon: Icons.receipt_long_outlined,
                    accent: PosColors.cyan,
                  ),
                  const SizedBox(height: PosSpacing.md),
                  _InvoiceToolbar(
                    searchController: _searchCtrl,
                    paymentFilter: _paymentFilter,
                    onSearchChanged: (v) => setState(() => _searchQuery = v),
                    onPaymentFilterChanged: (v) =>
                        setState(() => _paymentFilter = v),
                  ),
                  const SizedBox(height: PosSpacing.md),
                  _InvoiceLedgerTable(
                    invoices: invoices,
                    onDownloadPdf: widget.onDownloadPdf,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: PosDecorations.statusPill(accent),
          child: Icon(icon, size: 17, color: accent),
        ),
        const SizedBox(width: PosSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: PosColors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.summary});

  final DailySummarySnapshot summary;

  @override
  Widget build(BuildContext context) {
    final profitAccent = summary.netProfit >= 0
        ? PosColors.emerald
        : PosColors.crimson;
    final marginPct = summary.grossRevenue > 0
        ? (summary.netProfit / summary.grossRevenue) * 100.0
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 980
            ? 4
            : (constraints.maxWidth >= 560 ? 2 : 1);
        final spacing = PosSpacing.md;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: itemWidth,
              child: KpiCard(
                label: "Today's Gross Revenue",
                value: PosFormatters.inr(
                  summary.grossRevenue,
                  showDecimals: true,
                ),
                icon: Icons.currency_rupee,
                accent: PosColors.emerald,
                subtitle: 'Total invoiced sales including tax',
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: KpiCard(
                label: 'Net Profit',
                value: PosFormatters.inr(
                  summary.netProfit,
                  showDecimals: true,
                ),
                icon: Icons.trending_up,
                accent: profitAccent,
                subtitle:
                    '${PosFormatters.percent(marginPct)} margin (revenue − cost)',
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: KpiCard(
                label: 'Bills Count',
                value: '${summary.billsCount}',
                icon: Icons.receipt_outlined,
                accent: PosColors.cyan,
                subtitle: 'Completed invoices today',
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: KpiCard(
                label: 'Avg Basket Value',
                value: PosFormatters.inr(
                  summary.averageBasketValue,
                  showDecimals: true,
                ),
                icon: Icons.shopping_bag_outlined,
                accent: PosColors.amber,
                subtitle: 'Average revenue per bill',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PaymentSplitCard extends StatelessWidget {
  const _PaymentSplitCard({required this.summary});

  final DailySummarySnapshot summary;

  @override
  Widget build(BuildContext context) {
    final cashShare = summary.shareFor(PosPaymentMethods.cash);
    final upiShare = summary.shareFor(PosPaymentMethods.upi);
    final cardShare = summary.shareFor(PosPaymentMethods.card);
    final hasData = summary.paymentTotal > 0;

    return Container(
      padding: const EdgeInsets.all(PosSpacing.lg),
      decoration: PosDecorations.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'PAYMENT METHOD SPLIT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: PosColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                PosFormatters.inr(summary.paymentTotal, showDecimals: true),
                style: PosTypography.mono(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: PosColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: PosSpacing.md),
          ClipRRect(
            borderRadius: PosRadii.borderSm,
            child: SizedBox(
              height: 10,
              child: hasData
                  ? Row(
                      children: [
                        if (cashShare > 0)
                          Expanded(
                            flex: (cashShare * 1000).round().clamp(1, 1000),
                            child: Container(color: PosColors.emerald),
                          ),
                        if (upiShare > 0)
                          Expanded(
                            flex: (upiShare * 1000).round().clamp(1, 1000),
                            child: Container(color: PosColors.cyan),
                          ),
                        if (cardShare > 0)
                          Expanded(
                            flex: (cardShare * 1000).round().clamp(1, 1000),
                            child: Container(color: PosColors.amber),
                          ),
                      ],
                    )
                  : Container(color: PosColors.surfaceElevated),
            ),
          ),
          const SizedBox(height: PosSpacing.md),
          Wrap(
            spacing: PosSpacing.xl,
            runSpacing: PosSpacing.sm,
            children: [
              _PaymentLegendItem(
                label: 'Cash',
                amount: summary.cashTotal,
                share: cashShare,
                color: PosColors.emerald,
              ),
              _PaymentLegendItem(
                label: 'UPI',
                amount: summary.upiTotal,
                share: upiShare,
                color: PosColors.cyan,
              ),
              _PaymentLegendItem(
                label: 'Card',
                amount: summary.cardTotal,
                share: cardShare,
                color: PosColors.amber,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentLegendItem extends StatelessWidget {
  const _PaymentLegendItem({
    required this.label,
    required this.amount,
    required this.share,
    required this.color,
  });

  final String label;
  final double amount;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: PosColors.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          PosFormatters.inr(amount, showDecimals: true),
          style: PosTypography.mono(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: PosColors.textPrimary,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '(${PosFormatters.percent(share * 100, decimals: 0)})',
          style: PosTypography.mono(
            fontSize: 11,
            color: PosColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _SevenDayRevenueChart extends StatelessWidget {
  const _SevenDayRevenueChart({required this.points});

  final List<DayRevenuePoint> points;

  @override
  Widget build(BuildContext context) {
    final maxRevenue = points.fold<double>(
      0,
      (max, p) => p.revenue > max ? p.revenue : max,
    );
    final effectiveMax = maxRevenue <= 0 ? 1.0 : maxRevenue;

    return Container(
      padding: const EdgeInsets.all(PosSpacing.lg),
      decoration: PosDecorations.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                '7-DAY REVENUE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: PosColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                'Peak: ${PosFormatters.inr(maxRevenue)}',
                style: PosTypography.mono(
                  fontSize: 11,
                  color: PosColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: PosSpacing.xl),
          SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: points.asMap().entries.map((entry) {
                final isToday = entry.key == points.length - 1;
                final pt = entry.value;
                final ratio = (pt.revenue / effectiveMax).clamp(0.0, 1.0);
                final barColor = isToday
                    ? PosColors.emerald
                    : PosColors.cyan.withValues(alpha: 0.65);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Tooltip(
                      message:
                          '${pt.dateKey}\n${PosFormatters.inr(pt.revenue, showDecimals: true)} • ${pt.billsCount} bill${pt.billsCount == 1 ? '' : 's'}',
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            pt.revenue > 0
                                ? PosFormatters.inr(pt.revenue)
                                : '—',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PosTypography.mono(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isToday
                                  ? PosColors.emerald
                                  : PosColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: pt.revenue > 0
                                    ? ratio.clamp(0.05, 1.0)
                                    : 0.03,
                                widthFactor: 0.72,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: pt.revenue > 0
                                        ? barColor
                                        : PosColors.surfaceElevated,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(PosRadii.xs),
                                    ),
                                    border: isToday && pt.revenue > 0
                                        ? Border.all(
                                            color: PosColors.emerald,
                                            width: 1,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            pt.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isToday
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isToday
                                  ? PosColors.emerald
                                  : PosColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopSellingSkusCard extends StatelessWidget {
  const _TopSellingSkusCard({required this.items});

  final List<TopSellingSku> items;

  @override
  Widget build(BuildContext context) {
    final maxRevenue = items.fold<double>(
      0,
      (max, item) => item.revenue > max ? item.revenue : max,
    );
    final effectiveMax = maxRevenue <= 0 ? 1.0 : maxRevenue;

    return Container(
      padding: const EdgeInsets.all(PosSpacing.lg),
      decoration: PosDecorations.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'TOP SELLING SKUS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: PosColors.textSecondary,
            ),
          ),
          const SizedBox(height: PosSpacing.md),
          if (items.isEmpty)
            const SizedBox(
              height: 220,
              child: Center(
                child: Text(
                  'Complete a sale to see top movers.',
                  style: TextStyle(fontSize: 12, color: PosColors.textMuted),
                ),
              ),
            )
          else
            ...items.asMap().entries.map((entry) {
              final rank = entry.key + 1;
              final item = entry.value;
              final pct = (item.revenue / effectiveMax).clamp(0.05, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: PosSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 22,
                          child: Text(
                            '#$rank',
                            style: PosTypography.mono(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: rank == 1
                                  ? PosColors.emerald
                                  : PosColors.textMuted,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item.productName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: PosColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${item.unitsSold}u',
                          style: PosTypography.mono(
                            fontSize: 11,
                            color: PosColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          PosFormatters.inr(item.revenue),
                          style: PosTypography.mono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: PosColors.emerald,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: SizedBox(
                        height: 4,
                        child: Stack(
                          children: [
                            Container(color: PosColors.surfaceElevated),
                            FractionallySizedBox(
                              widthFactor: pct,
                              child: Container(
                                color: rank == 1
                                    ? PosColors.emerald
                                    : PosColors.cyan.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _InvoiceToolbar extends StatelessWidget {
  const _InvoiceToolbar({
    required this.searchController,
    required this.paymentFilter,
    required this.onSearchChanged,
    required this.onPaymentFilterChanged,
  });

  final TextEditingController searchController;
  final String paymentFilter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onPaymentFilterChanged;

  @override
  Widget build(BuildContext context) {
    final filters = <String>['all', ...PosPaymentMethods.values];
    return Container(
      padding: const EdgeInsets.all(PosSpacing.md),
      decoration: PosDecorations.panel(),
      child: Wrap(
        spacing: PosSpacing.md,
        runSpacing: PosSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 280,
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search invoice #, customer, phone...',
                prefixIcon: const Icon(Icons.search, size: 16),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 15),
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                      ),
              ),
            ),
          ),
          ...filters.map((f) {
            final selected = paymentFilter == f;
            final label = f == 'all' ? 'All' : PosPaymentMethods.label(f);
            final accent = f == 'all'
                ? PosColors.cyan
                : PosColors.paymentMethod(f);
            return FilterChip(
              label: Text(label),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => onPaymentFilterChanged(f),
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? accent : PosColors.textSecondary,
              ),
              side: BorderSide(
                color: selected ? accent : PosColors.border,
                width: 1,
              ),
              backgroundColor: PosColors.surfaceElevated,
              selectedColor: accent.withValues(alpha: 0.14),
            );
          }),
        ],
      ),
    );
  }
}

class _InvoiceLedgerTable extends StatelessWidget {
  const _InvoiceLedgerTable({
    required this.invoices,
    required this.onDownloadPdf,
  });

  final List<SaleInvoice> invoices;
  final Future<void> Function(SaleInvoice invoice) onDownloadPdf;

  @override
  Widget build(BuildContext context) {
    if (invoices.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(PosSpacing.xxxl),
        decoration: PosDecorations.panel(),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 40,
                color: PosColors.textMuted,
              ),
              SizedBox(height: PosSpacing.md),
              Text(
                'No matching invoices yet.',
                style: TextStyle(fontSize: 14, color: PosColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: PosDecorations.panel(),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 920),
          child: DataTable(
            columns: const [
              DataColumn(label: Text('INVOICE #')),
              DataColumn(label: Text('TIMESTAMP')),
              DataColumn(label: Text('CUSTOMER')),
              DataColumn(label: Text('PAYMENT')),
              DataColumn(label: Text('GRAND TOTAL'), numeric: true),
              DataColumn(label: Text('PDF')),
            ],
            rows: invoices.map((inv) {
              final hasCustomer =
                  (inv.customerName?.trim().isNotEmpty ?? false) ||
                  (inv.customerPhone?.trim().isNotEmpty ?? false);
              final customerLabel = hasCustomer
                  ? [
                      if (inv.customerName?.trim().isNotEmpty ?? false)
                        inv.customerName!.trim(),
                      if (inv.customerPhone?.trim().isNotEmpty ?? false)
                        inv.customerPhone!.trim(),
                    ].join(' • ')
                  : 'Walk-in Customer';

              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      inv.invoiceNumber,
                      style: PosTypography.code.copyWith(
                        color: PosColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      PosFormatters.shortTimestamp(inv.createdAt),
                      style: PosTypography.code,
                    ),
                  ),
                  DataCell(
                    Text(
                      customerLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: hasCustomer
                            ? PosColors.textPrimary
                            : PosColors.textMuted,
                      ),
                    ),
                  ),
                  DataCell(PaymentMethodBadge(method: inv.paymentMethod)),
                  DataCell(
                    Text(
                      PosFormatters.inr(inv.grandTotal, showDecimals: true),
                      style: PosTypography.mono(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: PosColors.emerald,
                      ),
                    ),
                  ),
                  DataCell(
                    OutlinedButton.icon(
                      onPressed: () => onDownloadPdf(inv),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: PosColors.cyan,
                        side: BorderSide(color: PosColors.cyanBorder),
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                      ),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 14),
                      label: const Text(
                        'Download PDF',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
