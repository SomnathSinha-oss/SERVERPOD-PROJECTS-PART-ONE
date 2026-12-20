import 'package:flutter/foundation.dart';
import 'package:pos_pod_client/pos_pod_client.dart';

/// Canonical product categories matching the `ProductSku.category` domain spec.
abstract final class PosCategories {
  static const String all = 'All';
  static const List<String> values = <String>[
    'Electronics',
    'Groceries',
    'Stationery',
    'Beverages',
    'Accessories',
    'Other',
  ];
  static const List<String> withAll = <String>[all, ...values];
}

/// Supported payment methods matching `SaleInvoice.paymentMethod`.
abstract final class PosPaymentMethods {
  static const String cash = 'cash';
  static const String upi = 'upi';
  static const String card = 'card';
  static const List<String> values = <String>[cash, upi, card];

  static String label(String method) => switch (method.toLowerCase()) {
    cash => 'Cash',
    upi => 'UPI',
    card => 'Card',
    _ => method.toUpperCase(),
  };
}

/// Supported sidebar navigation tabs inside [PosShell].
enum PosNavTab {
  terminal,
  inventory,
  sales,
  dailySummary,
}

/// Live synchronization status shown in the sidebar pill.
enum SyncStatus {
  offline,
  syncing,
  synced,
}

/// One active line item inside the POS checkout cart.
@immutable
class CartItem {
  const CartItem({
    required this.sku,
    required this.quantity,
  });

  final ProductSku sku;
  final int quantity;

  double get unitPrice => sku.unitPrice;
  double get lineSubtotal => _roundMoney(sku.unitPrice * quantity);
  double get lineTax =>
      _roundMoney(sku.unitPrice * quantity * (sku.taxRatePercent / 100.0));
  double get lineTotal => _roundMoney(lineSubtotal + lineTax);
  double get lineCost => _roundMoney(sku.costPrice * quantity);

  CartItem copyWith({ProductSku? sku, int? quantity}) {
    return CartItem(
      sku: sku ?? this.sku,
      quantity: quantity ?? this.quantity,
    );
  }
}

/// Result of attempting to add a SKU via barcode/SKU quick-scan or tile tap.
@immutable
class ScanResult {
  const ScanResult({
    required this.success,
    required this.message,
    this.sku,
    this.cartQuantity,
  });

  final bool success;
  final String message;
  final ProductSku? sku;
  final int? cartQuantity;
}

/// Payload emitted when saving a new or edited SKU from the modal dialog.
@immutable
class SkuDraft {
  const SkuDraft({
    this.existingId,
    required this.skuCode,
    required this.barcode,
    required this.name,
    required this.category,
    required this.unitPrice,
    required this.costPrice,
    required this.taxRatePercent,
    required this.stockQuantity,
    required this.lowStockThreshold,
    required this.isActive,
  });

  final UuidValue? existingId;
  final String skuCode;
  final String barcode;
  final String name;
  final String category;
  final double unitPrice;
  final double costPrice;
  final double taxRatePercent;
  final int stockQuantity;
  final int lowStockThreshold;
  final bool isActive;

  bool get isEditing => existingId != null;
}

/// Payload emitted when logging a `StockAdjustment` from the Restock modal.
@immutable
class RestockRequest {
  const RestockRequest({
    required this.sku,
    required this.delta,
    required this.reason,
    this.note,
  });

  final ProductSku sku;

  /// Positive for restock/upward audit, negative for downward audit shrinkage.
  final int delta;

  /// Either `'restock'` or `'audit'`.
  final String reason;
  final String? note;
}

/// Payload emitted when completing a POS checkout.
@immutable
class CheckoutRequest {
  const CheckoutRequest({
    required this.items,
    required this.paymentMethod,
    required this.subtotal,
    required this.taxTotal,
    required this.discountAmount,
    required this.grandTotal,
    required this.generatePdf,
    this.customerName,
    this.customerPhone,
  });

  final List<CartItem> items;
  final String paymentMethod;
  final double subtotal;
  final double taxTotal;
  final double discountAmount;
  final double grandTotal;
  final bool generatePdf;
  final String? customerName;
  final String? customerPhone;
}

/// One bar in the 7-day revenue trend chart.
@immutable
class DayRevenuePoint {
  const DayRevenuePoint({
    required this.dateKey,
    required this.label,
    required this.revenue,
    required this.billsCount,
  });

  final String dateKey;
  final String label;
  final double revenue;
  final int billsCount;
}

/// One row in the top-selling SKUs breakdown.
@immutable
class TopSellingSku {
  const TopSellingSku({
    required this.skuCode,
    required this.productName,
    required this.unitsSold,
    required this.revenue,
  });

  final String skuCode;
  final String productName;
  final int unitsSold;
  final double revenue;
}

/// Aggregated KPI snapshot for the Daily Summary view and top bar revenue pill.
@immutable
class DailySummarySnapshot {
  const DailySummarySnapshot({
    required this.dateKey,
    required this.grossRevenue,
    required this.netProfit,
    required this.billsCount,
    required this.cashTotal,
    required this.upiTotal,
    required this.cardTotal,
    required this.lastSevenDays,
    required this.topSellingSkus,
  });

  final String dateKey;
  final double grossRevenue;
  final double netProfit;
  final int billsCount;
  final double cashTotal;
  final double upiTotal;
  final double cardTotal;
  final List<DayRevenuePoint> lastSevenDays;
  final List<TopSellingSku> topSellingSkus;

  double get averageBasketValue =>
      billsCount <= 0 ? 0.0 : _roundMoney(grossRevenue / billsCount);

  double get paymentTotal => cashTotal + upiTotal + cardTotal;

  double shareFor(String method) {
    final total = paymentTotal;
    if (total <= 0) return 0;
    return switch (method.toLowerCase()) {
      PosPaymentMethods.cash => cashTotal / total,
      PosPaymentMethods.upi => upiTotal / total,
      PosPaymentMethods.card => cardTotal / total,
      _ => 0,
    };
  }
}

/// Clean controller contract consumed by all PosPod UI screens & widgets.
///
/// Implementations may back this with Serverpod's `OfflineSyncDatabaseSession`
/// (local SQLite + CRDT sync) or an in-memory store for widget tests/previews.
abstract class PosController extends ChangeNotifier {
  /// Current CRDT sync state for the sidebar indicator.
  SyncStatus get syncStatus;

  /// Optional human-readable sync subtitle (e.g., last synced time).
  String? get syncStatusDetail => null;

  /// Full catalog of SKUs (active and inactive).
  List<ProductSku> get skus;

  /// All historical sales invoices (newest first recommended).
  List<SaleInvoice> get invoices;

  /// All recorded line items for profit/top-SKU aggregation and PDF regen.
  List<SaleLineItem> get lineItems;

  /// All recorded stock adjustments for auditability.
  List<StockAdjustment> get stockAdjustments;

  /// Currently active POS cart items.
  List<CartItem> get cartItems;

  /// Selected payment method in the POS checkout deck (`cash`, `upi`, `card`).
  String get selectedPaymentMethod;

  /// Flat discount currently applied to the active cart.
  double get discountAmount;

  /// Optional customer name/phone bound to the active cart.
  String get customerName;
  String get customerPhone;

  /// True while a checkout transaction or PDF export is running.
  bool get isCheckingOut => false;

  /// Count of active SKUs at or below their `lowStockThreshold` (including 0).
  int get lowStockCount => skus
      .where(
        (s) => s.isActive && s.stockQuantity <= s.lowStockThreshold,
      )
      .length;

  /// Cart aggregate helpers.
  double get cartSubtotal =>
      _roundMoney(cartItems.fold<double>(0, (sum, i) => sum + i.lineSubtotal));

  double get cartTaxTotal =>
      _roundMoney(cartItems.fold<double>(0, (sum, i) => sum + i.lineTax));

  double get cartGrandTotal {
    final raw = cartSubtotal + cartTaxTotal - discountAmount;
    return _roundMoney(raw < 0 ? 0 : raw);
  }

  int get cartUnitCount => cartItems.fold<int>(0, (sum, i) => sum + i.quantity);

  /// Aggregated daily metrics (defaults to computing from [invoices]/[lineItems]).
  DailySummarySnapshot get dailySummary => computeDailySummary(
    invoices: invoices,
    lineItems: lineItems,
    skus: skus,
  );

  /// Cart mutations.
  ScanResult addSkuToCart(ProductSku sku);
  ScanResult scanAndAdd(String rawCode);
  void updateCartQuantity(ProductSku sku, int nextQuantity);
  void removeFromCart(ProductSku sku);
  void clearCart();
  void setPaymentMethod(String method);
  void setDiscountAmount(double amount);
  void setCustomerDetails({String? name, String? phone});

  /// Actions & persistence hooks.
  Future<SaleInvoice?> completeSale({required bool generatePdf});
  Future<void> saveSku(SkuDraft draft);
  Future<void> recordStockAdjustment(RestockRequest request);
  Future<void> downloadInvoicePdf(SaleInvoice invoice);
  Future<void> exportCsv();
  Future<void> triggerSync() async {}

  /// Utility to compute current quantity of [sku] in [cartItems].
  int cartQuantityFor(ProductSku sku) {
    final key = sku.id ?? sku.skuCode;
    for (final item in cartItems) {
      if ((item.sku.id ?? item.sku.skuCode) == key) {
        return item.quantity;
      }
    }
    return 0;
  }
}

/// Pure formatting helpers for Indian retail POS currency, dates, and margins.
abstract final class PosFormatters {
  /// Formats a numeric amount using Indian digit grouping (`₹1,23,456` or `₹1,234.50`).
  static String inr(double amount, {bool showDecimals = false}) {
    final isNegative = amount < 0;
    final absVal = amount.abs();
    final fixed = showDecimals
        ? absVal.toStringAsFixed(2)
        : absVal.round().toString();

    final parts = fixed.split('.');
    final intPart = parts[0];
    final grouped = _groupIndian(intPart);
    final suffix = parts.length > 1 ? '.${parts[1]}' : '';
    return '${isNegative ? '-' : ''}₹$grouped$suffix';
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final buf = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      final posFromEnd = rest.length - i;
      buf.write(rest[i]);
      if (posFromEnd > 1 && posFromEnd.isOdd) {
        buf.write(',');
      }
    }
    return '$buf,$lastThree';
  }

  /// Formats `DateTime` as `YYYY-MM-DD` matching `SaleInvoice.dateKey`.
  static String dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats a timestamp compactly for the invoice ledger (`20 Dec • 14:32`).
  static String shortTimestamp(DateTime dt) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[(dt.month - 1).clamp(0, 11)];
    final day = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$day $month • $hh:$mm';
  }

  /// Formats short weekday label (`Mon`, `Tue`, ...) for the 7-day chart.
  static String weekdayShort(DateTime dt) {
    const days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[(dt.weekday - 1).clamp(0, 6)];
  }

  /// Computes gross profit margin percentage `(unit - cost) / unit * 100`.
  static double marginPercent(double unitPrice, double costPrice) {
    if (unitPrice <= 0) return 0;
    return ((unitPrice - costPrice) / unitPrice) * 100.0;
  }

  /// Formats margin percentage compactly (`24.5%`).
  static String percent(double value, {int decimals = 1}) =>
      '${value.toStringAsFixed(decimals)}%';
}

/// Computes [DailySummarySnapshot] from synced invoices, line items, and SKUs.
DailySummarySnapshot computeDailySummary({
  required List<SaleInvoice> invoices,
  required List<SaleLineItem> lineItems,
  required List<ProductSku> skus,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final todayKey = PosFormatters.dateKey(today);

  final costBySkuId = <String, double>{};
  final costBySkuCode = <String, double>{};
  for (final sku in skus) {
    if (sku.id != null) {
      costBySkuId[sku.id!.uuid] = sku.costPrice;
    }
    costBySkuCode[sku.skuCode.toLowerCase()] = sku.costPrice;
  }

  final todayInvoiceIds = <String>{};
  var grossRevenue = 0.0;
  var billsCount = 0;
  var cashTotal = 0.0;
  var upiTotal = 0.0;
  var cardTotal = 0.0;

  final revenueByDay = <String, double>{};
  final billsByDay = <String, int>{};

  for (final inv in invoices) {
    revenueByDay[inv.dateKey] =
        (revenueByDay[inv.dateKey] ?? 0) + inv.grandTotal;
    billsByDay[inv.dateKey] = (billsByDay[inv.dateKey] ?? 0) + 1;

    if (inv.dateKey == todayKey) {
      grossRevenue += inv.grandTotal;
      billsCount += 1;
      if (inv.id != null) todayInvoiceIds.add(inv.id!.uuid);
      switch (inv.paymentMethod.toLowerCase()) {
        case PosPaymentMethods.cash:
          cashTotal += inv.grandTotal;
        case PosPaymentMethods.upi:
          upiTotal += inv.grandTotal;
        case PosPaymentMethods.card:
          cardTotal += inv.grandTotal;
      }
    }
  }

  var todayCost = 0.0;
  final skuStats = <String, _SkuAccumulator>{};

  for (final item in lineItems) {
    final unitCost =
        costBySkuId[item.skuId.uuid] ??
        costBySkuCode[item.skuCode.toLowerCase()] ??
        0.0;
    if (todayInvoiceIds.contains(item.invoiceId.uuid)) {
      todayCost += unitCost * item.quantity;
    }

    final acc = skuStats.putIfAbsent(
      item.skuCode,
      () => _SkuAccumulator(
        skuCode: item.skuCode,
        productName: item.productName,
      ),
    );
    acc.unitsSold += item.quantity;
    acc.revenue += item.lineTotal;
  }

  final lastSevenDays = <DayRevenuePoint>[];
  for (var offset = 6; offset >= 0; offset--) {
    final day = DateTime(today.year, today.month, today.day - offset);
    final key = PosFormatters.dateKey(day);
    lastSevenDays.add(
      DayRevenuePoint(
        dateKey: key,
        label: offset == 0 ? 'Today' : PosFormatters.weekdayShort(day),
        revenue: _roundMoney(revenueByDay[key] ?? 0.0),
        billsCount: billsByDay[key] ?? 0,
      ),
    );
  }

  final topSellingSkus =
      skuStats.values
          .map(
            (acc) => TopSellingSku(
              skuCode: acc.skuCode,
              productName: acc.productName,
              unitsSold: acc.unitsSold,
              revenue: _roundMoney(acc.revenue),
            ),
          )
          .toList()
        ..sort((a, b) => b.revenue.compareTo(a.revenue));

  return DailySummarySnapshot(
    dateKey: todayKey,
    grossRevenue: _roundMoney(grossRevenue),
    netProfit: _roundMoney(grossRevenue - todayCost),
    billsCount: billsCount,
    cashTotal: _roundMoney(cashTotal),
    upiTotal: _roundMoney(upiTotal),
    cardTotal: _roundMoney(cardTotal),
    lastSevenDays: lastSevenDays,
    topSellingSkus: topSellingSkus.take(6).toList(),
  );
}

class _SkuAccumulator {
  _SkuAccumulator({required this.skuCode, required this.productName});

  final String skuCode;
  final String productName;
  int unitsSold = 0;
  double revenue = 0.0;
}

double _roundMoney(double value) => (value * 100.0).round() / 100.0;
