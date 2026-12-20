import 'package:pos_pod_client/pos_pod_client.dart';

import '../controllers/pos_controller.dart';

/// Low-stock alert classification for a SKU.
enum StockAlertLevel {
  outOfStock,
  lowStock,
  healthy,
}

/// Immutable breakdown returned by [PosEngine.computeCartTotals].
@immutable
class CartTotals {
  const CartTotals({
    required this.lineSubtotals,
    required this.lineTaxes,
    required this.lineTotals,
    required this.subtotal,
    required this.taxTotal,
    required this.appliedDiscount,
    required this.grandTotal,
  });

  final List<double> lineSubtotals;
  final List<double> lineTaxes;
  final List<double> lineTotals;
  final double subtotal;
  final double taxTotal;
  final double appliedDiscount;
  final double grandTotal;
}

/// Payment-method breakdown for a given day or slice of invoices.
@immutable
class PaymentBreakdown {
  const PaymentBreakdown({
    required this.cash,
    required this.upi,
    required this.card,
  });

  final double cash;
  final double upi;
  final double card;

  double get total => PosEngine.roundMoney(cash + upi + card);
}

/// Pure-Dart billing, margin, invoice-numbering, and analytics engine for PosPod.
abstract final class PosEngine {
  /// Rounds a monetary value deterministically to 2 decimal places.
  static double roundMoney(double value) {
    if (value.isNaN || value.isInfinite) return 0.0;
    return (value * 100.0).round() / 100.0;
  }

  /// Computes per-line tax, subtotal, tax total, clamped discount (never
  /// exceeding `subtotal + taxTotal`), and grand total rounded to 2 decimals.
  static CartTotals computeCartTotals(
    List<CartItem> items, {
    double discountAmount = 0.0,
  }) {
    final lineSubtotals = <double>[];
    final lineTaxes = <double>[];
    final lineTotals = <double>[];

    var subtotal = 0.0;
    var taxTotal = 0.0;

    for (final item in items) {
      final lineSub = roundMoney(item.sku.unitPrice * item.quantity);
      final lineTax = roundMoney(lineSub * (item.sku.taxRatePercent / 100.0));
      final lineTotal = roundMoney(lineSub + lineTax);

      lineSubtotals.add(lineSub);
      lineTaxes.add(lineTax);
      lineTotals.add(lineTotal);

      subtotal += lineSub;
      taxTotal += lineTax;
    }

    subtotal = roundMoney(subtotal);
    taxTotal = roundMoney(taxTotal);

    final preDiscount = roundMoney(subtotal + taxTotal);
    final sanitizedDiscount = discountAmount.isNaN || discountAmount.isInfinite
        ? 0.0
        : discountAmount;
    final clampedDiscount = roundMoney(
      sanitizedDiscount.clamp(0.0, preDiscount),
    );
    final grandTotal = roundMoney(preDiscount - clampedDiscount);

    return CartTotals(
      lineSubtotals: lineSubtotals,
      lineTaxes: lineTaxes,
      lineTotals: lineTotals,
      subtotal: subtotal,
      taxTotal: taxTotal,
      appliedDiscount: clampedDiscount,
      grandTotal: grandTotal,
    );
  }

  /// Generates the next deterministic sequential invoice number for [dateKey]
  /// in the form `INV-YYYYMMDD-001`.
  ///
  /// Inspects all existing invoice numbers on that [dateKey] and increments
  /// past the highest numeric suffix found (minimum `001`).
  static String nextInvoiceNumber({
    required String dateKey,
    required Iterable<SaleInvoice> existingInvoices,
  }) {
    final compactDate = dateKey.replaceAll('-', '');
    final prefix = 'INV-$compactDate-';
    final pattern = RegExp('^${RegExp.escape(prefix)}(\\d+)\$');

    var maxSeq = 0;
    for (final inv in existingInvoices) {
      final match = pattern.firstMatch(inv.invoiceNumber.trim());
      if (match != null) {
        final seq = int.tryParse(match.group(1)!) ?? 0;
        if (seq > maxSeq) maxSeq = seq;
      } else if (inv.dateKey == dateKey) {
        // Fallback: if another format exists on the same date, advance count.
        final parts = inv.invoiceNumber.split('-');
        final tail = int.tryParse(parts.last);
        if (tail != null && tail > maxSeq) {
          maxSeq = tail;
        }
      }
    }

    final nextSeq = (maxSeq + 1).toString().padLeft(3, '0');
    return '$prefix$nextSeq';
  }

  /// Classifies a SKU's stock health into `out_of_stock`, `low_stock`, or `healthy`.
  static StockAlertLevel classifyStock(ProductSku sku) {
    if (sku.stockQuantity <= 0) return StockAlertLevel.outOfStock;
    if (sku.stockQuantity <= sku.lowStockThreshold) {
      return StockAlertLevel.lowStock;
    }
    return StockAlertLevel.healthy;
  }

  /// String label matching `'out_of_stock'`, `'low_stock'`, or `'healthy'`.
  static String classifyStockKey(ProductSku sku) =>
      switch (classifyStock(sku)) {
        StockAlertLevel.outOfStock => 'out_of_stock',
        StockAlertLevel.lowStock => 'low_stock',
        StockAlertLevel.healthy => 'healthy',
      };

  /// Returns the updated stock quantity after applying [delta], clamped to `>= 0`.
  ///
  /// Guarantees stock deductions never drive inventory negative even under
  /// concurrent CRDT merges or rapid repeated checkouts.
  static int applyStockDelta(int currentStock, int delta) {
    final next = currentStock + delta;
    if (next < 0) return 0;
    return next;
  }

  /// Returns `true` when [quantity] can be deducted from [currentStock].
  static bool canDeductStock(int currentStock, int quantity) =>
      quantity > 0 && currentStock >= quantity;

  /// Computes gross profit for a collection of line items given SKU cost lookup:
  /// `sum((unitPrice - costPrice) * quantity)`.
  static double computeGrossProfit({
    required Iterable<SaleLineItem> items,
    required Iterable<ProductSku> skus,
  }) {
    final costById = <String, double>{};
    final costByCode = <String, double>{};
    for (final sku in skus) {
      if (sku.id != null) costById[sku.id!.uuid] = sku.costPrice;
      costByCode[sku.skuCode.toLowerCase()] = sku.costPrice;
    }

    var profit = 0.0;
    for (final item in items) {
      final cost =
          costById[item.skuId.uuid] ??
          costByCode[item.skuCode.toLowerCase()] ??
          0.0;
      profit += (item.unitPrice - cost) * item.quantity;
    }
    return roundMoney(profit);
  }

  /// Computes payment method totals for the provided [invoices].
  static PaymentBreakdown computePaymentBreakdown(
    Iterable<SaleInvoice> invoices,
  ) {
    var cash = 0.0;
    var upi = 0.0;
    var card = 0.0;
    for (final inv in invoices) {
      switch (inv.paymentMethod.toLowerCase()) {
        case PosPaymentMethods.cash:
          cash += inv.grandTotal;
        case PosPaymentMethods.upi:
          upi += inv.grandTotal;
        case PosPaymentMethods.card:
          card += inv.grandTotal;
      }
    }
    return PaymentBreakdown(
      cash: roundMoney(cash),
      upi: roundMoney(upi),
      card: roundMoney(card),
    );
  }

  /// Aggregates full daily & 7-day sales analytics for the UI dashboard.
  static DailySummarySnapshot aggregateDailySummary({
    required List<SaleInvoice> invoices,
    required List<SaleLineItem> lineItems,
    required List<ProductSku> skus,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final todayKey = PosFormatters.dateKey(today);

    final todayInvoices = invoices.where((i) => i.dateKey == todayKey).toList();
    final todayInvoiceIds = todayInvoices
        .where((i) => i.id != null)
        .map((i) => i.id!.uuid)
        .toSet();

    final grossRevenue = roundMoney(
      todayInvoices.fold<double>(0.0, (sum, i) => sum + i.grandTotal),
    );
    final payments = computePaymentBreakdown(todayInvoices);
    final todayLineItems = lineItems.where(
      (item) => todayInvoiceIds.contains(item.invoiceId.uuid),
    );
    final grossProfit = computeGrossProfit(
      items: todayLineItems,
      skus: skus,
    );

    final revenueByDay = <String, double>{};
    final billsByDay = <String, int>{};
    for (final inv in invoices) {
      revenueByDay[inv.dateKey] =
          (revenueByDay[inv.dateKey] ?? 0.0) + inv.grandTotal;
      billsByDay[inv.dateKey] = (billsByDay[inv.dateKey] ?? 0) + 1;
    }

    final lastSevenDays = <DayRevenuePoint>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = DateTime(today.year, today.month, today.day - offset);
      final key = PosFormatters.dateKey(day);
      lastSevenDays.add(
        DayRevenuePoint(
          dateKey: key,
          label: offset == 0 ? 'Today' : PosFormatters.weekdayShort(day),
          revenue: roundMoney(revenueByDay[key] ?? 0.0),
          billsCount: billsByDay[key] ?? 0,
        ),
      );
    }

    final skuStats = <String, _SkuSalesAcc>{};
    for (final item in lineItems) {
      final acc = skuStats.putIfAbsent(
        item.skuCode,
        () => _SkuSalesAcc(
          skuCode: item.skuCode,
          productName: item.productName,
        ),
      );
      acc.unitsSold += item.quantity;
      acc.revenue += item.lineTotal;
    }

    final topSellingSkus =
        skuStats.values
            .map(
              (acc) => TopSellingSku(
                skuCode: acc.skuCode,
                productName: acc.productName,
                unitsSold: acc.unitsSold,
                revenue: roundMoney(acc.revenue),
              ),
            )
            .toList()
          ..sort((a, b) => b.revenue.compareTo(a.revenue));

    return DailySummarySnapshot(
      dateKey: todayKey,
      grossRevenue: grossRevenue,
      netProfit: grossProfit,
      billsCount: todayInvoices.length,
      cashTotal: payments.cash,
      upiTotal: payments.upi,
      cardTotal: payments.card,
      lastSevenDays: lastSevenDays,
      topSellingSkus: topSellingSkus.take(6).toList(),
    );
  }
}

class _SkuSalesAcc {
  _SkuSalesAcc({required this.skuCode, required this.productName});

  final String skuCode;
  final String productName;
  int unitsSold = 0;
  double revenue = 0.0;
}
