// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_pod/controllers/pos_controller.dart';
import 'package:pos_pod/screens/pos_shell.dart';
import 'package:pos_pod/services/pos_engine.dart';
import 'package:pos_pod/theme/pos_theme.dart';
import 'package:pos_pod_client/pos_pod_client.dart';

class _FakePosController extends PosController {
  _FakePosController({
    List<ProductSku>? initialSkus,
    List<SaleInvoice>? initialInvoices,
  }) : _skus = initialSkus ?? const [],
       _invoices = initialInvoices ?? const [];

  final List<ProductSku> _skus;
  final List<SaleInvoice> _invoices;
  final List<CartItem> _cart = [];
  String _payment = PosPaymentMethods.cash;
  double _discount = 0;
  String _customerName = '';
  String _customerPhone = '';

  @override
  SyncStatus get syncStatus => SyncStatus.synced;

  @override
  List<ProductSku> get skus => List.unmodifiable(_skus);

  @override
  List<SaleInvoice> get invoices => List.unmodifiable(_invoices);

  @override
  List<SaleLineItem> get lineItems => const [];

  @override
  List<StockAdjustment> get stockAdjustments => const [];

  @override
  List<CartItem> get cartItems => List.unmodifiable(_cart);

  @override
  String get selectedPaymentMethod => _payment;

  @override
  double get discountAmount => _discount;

  @override
  String get customerName => _customerName;

  @override
  String get customerPhone => _customerPhone;

  @override
  DailySummarySnapshot get dailySummary => PosEngine.aggregateDailySummary(
    invoices: _invoices,
    lineItems: const [],
    skus: _skus,
  );

  @override
  ScanResult addSkuToCart(ProductSku sku) {
    if (sku.stockQuantity <= 0) {
      return ScanResult(
        success: false,
        message: '${sku.name} is out of stock',
        sku: sku,
      );
    }
    final idx = _cart.indexWhere((i) => i.sku.skuCode == sku.skuCode);
    if (idx >= 0) {
      final current = _cart[idx];
      if (current.quantity >= sku.stockQuantity) {
        return ScanResult(
          success: false,
          message:
              'Max stock (${sku.stockQuantity}) reached for ${sku.skuCode}',
          sku: sku,
          cartQuantity: current.quantity,
        );
      }
      final next = current.quantity + 1;
      _cart[idx] = current.copyWith(quantity: next);
      notifyListeners();
      return ScanResult(
        success: true,
        message: 'Added 1× ${sku.name} (cart: $next)',
        sku: sku,
        cartQuantity: next,
      );
    }
    _cart.add(CartItem(sku: sku, quantity: 1));
    notifyListeners();
    return ScanResult(
      success: true,
      message: 'Added 1× ${sku.name} (cart: 1)',
      sku: sku,
      cartQuantity: 1,
    );
  }

  @override
  ScanResult scanAndAdd(String rawCode) {
    final code = rawCode.trim().toLowerCase();
    for (final s in _skus) {
      if (s.barcode.toLowerCase() == code || s.skuCode.toLowerCase() == code) {
        return addSkuToCart(s);
      }
    }
    return ScanResult(success: false, message: 'No SKU matched "$rawCode"');
  }

  @override
  void updateCartQuantity(ProductSku sku, int nextQuantity) {
    final idx = _cart.indexWhere((i) => i.sku.skuCode == sku.skuCode);
    if (idx < 0) return;
    if (nextQuantity <= 0) {
      _cart.removeAt(idx);
    } else {
      _cart[idx] = _cart[idx].copyWith(
        quantity: nextQuantity.clamp(1, sku.stockQuantity),
      );
    }
    notifyListeners();
  }

  @override
  void removeFromCart(ProductSku sku) {
    _cart.removeWhere((i) => i.sku.skuCode == sku.skuCode);
    notifyListeners();
  }

  @override
  void clearCart() {
    _cart.clear();
    _discount = 0;
    _customerName = '';
    _customerPhone = '';
    notifyListeners();
  }

  @override
  void setPaymentMethod(String method) {
    _payment = method;
    notifyListeners();
  }

  @override
  void setDiscountAmount(double amount) {
    _discount = amount;
    notifyListeners();
  }

  @override
  void setCustomerDetails({String? name, String? phone}) {
    if (name != null) _customerName = name;
    if (phone != null) _customerPhone = phone;
    notifyListeners();
  }

  @override
  Future<SaleInvoice?> completeSale({required bool generatePdf}) async => null;

  @override
  Future<void> saveSku(SkuDraft draft) async {}

  @override
  Future<void> recordStockAdjustment(RestockRequest request) async {}

  @override
  Future<void> downloadInvoicePdf(SaleInvoice invoice) async {}

  @override
  Future<void> exportCsv() async {}
}

Widget _wrapDesktop(
  PosController controller, {
  PosNavTab tab = PosNavTab.terminal,
}) {
  return MaterialApp(
    theme: PosTheme.dark(),
    home: PosShell(controller: controller, initialTab: tab),
  );
}

void main() {
  final sampleSkus = [
    ProductSku(
      id: UuidValue.fromString('00000000-0000-7000-8000-000000000001'),
      skuCode: 'EL-101',
      barcode: '8901001001011',
      name: 'USB-C Fast Cable',
      category: 'Electronics',
      unitPrice: 299,
      costPrice: 145,
      stockQuantity: 2,
      lowStockThreshold: 5,
    ),
    ProductSku(
      id: UuidValue.fromString('00000000-0000-7000-8000-000000000002'),
      skuCode: 'AC-401',
      barcode: '8901001001073',
      name: 'Phone Stand',
      category: 'Accessories',
      unitPrice: 499,
      costPrice: 260,
      stockQuantity: 0,
      lowStockThreshold: 5,
    ),
  ];

  testWidgets(
    'barcode lookup adds SKU, caps at stock, and rejects unknown code',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = _FakePosController(initialSkus: sampleSkus);
      await tester.pumpWidget(_wrapDesktop(ctrl));

      expect(find.text('Cart is empty'), findsOneWidget);

      final scannerField = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText ==
                'Scan barcode or type SKU code + Enter...',
      );

      // 1st valid scan -> cart: 1
      await tester.enterText(scannerField, '8901001001011');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(ctrl.cartItems.single.quantity, 1);
      expect(
        find.textContaining('Added 1× USB-C Fast Cable (cart: 1)'),
        findsOneWidget,
      );

      // 2nd valid scan -> cart: 2 (max stock)
      await tester.enterText(scannerField, 'EL-101');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(ctrl.cartItems.single.quantity, 2);
      expect(find.textContaining('Max (2)'), findsOneWidget);

      // 3rd scan -> capped at stockQuantity (2)
      await tester.enterText(scannerField, '8901001001011');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(ctrl.cartItems.single.quantity, 2);
      expect(find.textContaining('Max stock (2) reached'), findsOneWidget);

      // Unknown barcode -> crimson error feedback
      await tester.enterText(scannerField, '9999999999999');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(
        find.textContaining('No SKU matched "9999999999999"'),
        findsOneWidget,
      );

      // Advance past toast timer to avoid pending timer assertions.
      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'empty Daily Summary & Sales Ledger render cleanly with zero sales',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = _FakePosController(initialSkus: sampleSkus);
      await tester.pumpWidget(_wrapDesktop(ctrl, tab: PosNavTab.dailySummary));
      await tester.pumpAndSettle();

      expect(find.text('Daily Summary'), findsAtLeastNWidgets(1));
      expect(find.text('Complete a sale to see top movers.'), findsOneWidget);
      expect(find.textContaining('Today: ₹0'), findsOneWidget);

      await tester.tap(find.text('Sales & Invoices'));
      await tester.pumpAndSettle();
      expect(find.text('No matching invoices yet.'), findsOneWidget);
    },
  );
}
