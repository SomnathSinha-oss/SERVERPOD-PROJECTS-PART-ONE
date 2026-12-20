import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pos_pod_client/pos_pod_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';

import '../controllers/pos_controller.dart';
import 'invoice_pdf_service.dart';
import 'pos_engine.dart';

/// Local-first SQLite CRDT service implementing [PosController].
///
/// All reads, barcode scans, checkouts, stock deductions, and restocks run
/// against Serverpod 4.2's local SQLite `OfflineSyncDatabaseSession` first, so
/// the terminal works 100% offline with instant optimistic UI updates.
/// Background sync runs `syncOnce` followed by `syncContinuously`, settling
/// cleanly to [SyncStatus.synced] or falling back to [SyncStatus.offline].
class PosSyncService extends PosController {
  PosSyncService({
    required this.client,
    this.enableAutoSeed = true,
    this.reconnectDelay = const Duration(seconds: 8),
  });

  final Client client;
  final bool enableAutoSeed;
  final Duration reconnectDelay;

  OfflineSyncDatabaseSession? _session;
  OfflineSyncSubscription? _syncSubscription;
  Timer? _reconnectTimer;

  final List<StreamSubscription<dynamic>> _watchSubscriptions = [];

  bool _initialized = false;
  bool _disposed = false;
  bool _syncInFlight = false;

  SyncStatus _syncStatus = SyncStatus.offline;
  String? _syncStatusDetail = 'Initializing local vault...';
  bool _isCheckingOut = false;

  List<ProductSku> _skus = const [];
  List<SaleInvoice> _invoices = const [];
  List<SaleLineItem> _lineItems = const [];
  List<StockAdjustment> _stockAdjustments = const [];

  final List<CartItem> _cartItems = [];
  String _selectedPaymentMethod = PosPaymentMethods.cash;
  double _discountAmount = 0.0;
  String _customerName = '';
  String _customerPhone = '';

  @override
  SyncStatus get syncStatus => _syncStatus;

  @override
  String? get syncStatusDetail => _syncStatusDetail;

  @override
  List<ProductSku> get skus => List.unmodifiable(_skus);

  @override
  List<SaleInvoice> get invoices => List.unmodifiable(_invoices);

  @override
  List<SaleLineItem> get lineItems => List.unmodifiable(_lineItems);

  @override
  List<StockAdjustment> get stockAdjustments =>
      List.unmodifiable(_stockAdjustments);

  @override
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);

  @override
  String get selectedPaymentMethod => _selectedPaymentMethod;

  @override
  double get discountAmount => _discountAmount;

  @override
  String get customerName => _customerName;

  @override
  String get customerPhone => _customerPhone;

  @override
  bool get isCheckingOut => _isCheckingOut;

  @override
  double get cartSubtotal => PosEngine.computeCartTotals(
    _cartItems,
    discountAmount: _discountAmount,
  ).subtotal;

  @override
  double get cartTaxTotal => PosEngine.computeCartTotals(
    _cartItems,
    discountAmount: _discountAmount,
  ).taxTotal;

  @override
  double get cartGrandTotal => PosEngine.computeCartTotals(
    _cartItems,
    discountAmount: _discountAmount,
  ).grandTotal;

  @override
  DailySummarySnapshot get dailySummary => PosEngine.aggregateDailySummary(
    invoices: _invoices,
    lineItems: _lineItems,
    skus: _skus,
  );

  /// Opens the local SQLite CRDT vault, seeds demo data on first launch,
  /// subscribes to reactive ORM streams, and kicks off continuous sync.
  Future<void> initialize() async {
    if (_initialized || _disposed) return;

    final authInfo = client.auth.authInfo;
    if (authInfo == null) {
      _setSyncState(SyncStatus.offline, 'Sign in required');
      return;
    }

    final userId = authInfo.authUserId;
    final dbPath = 'pos_pod_${userId.uuid}.db';

    _setSyncState(SyncStatus.syncing, 'Opening local SQLite...');
    final session = await client.createSyncSession(
      dbPath,
      isDebugMode: kDebugMode,
      persistentUserId: userId,
    );

    if (_disposed) {
      await session.close();
      return;
    }

    _session = session;
    _initialized = true;

    if (enableAutoSeed) {
      await _seedIfEmpty(session, userId);
    }

    await _reloadAll(session);
    _attachWatchers(session);

    // Kick off non-blocking initial sync -> continuous stream.
    unawaited(triggerSync());
  }

  void _attachWatchers(OfflineSyncDatabaseSession session) {
    for (final sub in _watchSubscriptions) {
      unawaited(sub.cancel());
    }
    _watchSubscriptions.clear();

    _watchSubscriptions.add(
      ProductSku.db.watch(session, orderBy: (t) => t.name).listen(
        (rows) {
          _skus = rows;
          _reconcileCartWithCatalog();
          _safeNotify();
        },
        onError: (_) {},
      ),
    );
    _watchSubscriptions.add(
      SaleInvoice.db.watch(session).listen(
        (rows) {
          _invoices = List<SaleInvoice>.from(rows)
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          _safeNotify();
        },
        onError: (_) {},
      ),
    );
    _watchSubscriptions.add(
      SaleLineItem.db.watch(session).listen(
        (rows) {
          _lineItems = rows;
          _safeNotify();
        },
        onError: (_) {},
      ),
    );
    _watchSubscriptions.add(
      StockAdjustment.db.watch(session).listen(
        (rows) {
          _stockAdjustments = List<StockAdjustment>.from(rows)
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          _safeNotify();
        },
        onError: (_) {},
      ),
    );
  }

  Future<void> _reloadAll(OfflineSyncDatabaseSession session) async {
    final results = await Future.wait<dynamic>([
      ProductSku.db.find(session, orderBy: (t) => t.name),
      SaleInvoice.db.find(session),
      SaleLineItem.db.find(session),
      StockAdjustment.db.find(session),
    ]);
    _skus = results[0] as List<ProductSku>;
    _invoices = List<SaleInvoice>.from(results[1] as List<SaleInvoice>)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _lineItems = results[2] as List<SaleLineItem>;
    _stockAdjustments = List<StockAdjustment>.from(
      results[3] as List<StockAdjustment>,
    )..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _reconcileCartWithCatalog();
    _safeNotify();
  }

  void _reconcileCartWithCatalog() {
    if (_cartItems.isEmpty) return;
    final skuById = <String, ProductSku>{
      for (final s in _skus)
        if (s.id != null) s.id!.uuid: s,
    };
    final updated = <CartItem>[];
    for (final item in _cartItems) {
      final latest = item.sku.id != null ? skuById[item.sku.id!.uuid] : null;
      if (latest == null) continue;
      if (latest.stockQuantity <= 0) continue;
      final clampedQty = item.quantity.clamp(1, latest.stockQuantity);
      updated.add(CartItem(sku: latest, quantity: clampedQty));
    }
    _cartItems
      ..clear()
      ..addAll(updated);
  }

  // ---------------------------------------------------------------------------
  // Continuous CRDT Sync State Machine
  // ---------------------------------------------------------------------------

  @override
  Future<void> triggerSync() async {
    final session = _session;
    if (_disposed || session == null || _syncInFlight) return;
    if (!client.auth.isAuthenticated) {
      _setSyncState(SyncStatus.offline, 'Sign in required');
      return;
    }

    _reconnectTimer?.cancel();
    _syncInFlight = true;
    _setSyncState(SyncStatus.syncing, 'Syncing changes...');

    try {
      await _syncSubscription?.cancel();
      _syncSubscription = null;

      // 1. Complete a deterministic one-shot sync so status settles reliably.
      await client.offlineSync.syncOnce(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );
      if (_disposed) return;

      _setSyncState(SyncStatus.synced, _syncedLabel());

      // 2. Keep live continuous replication open.
      final sub = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );
      _syncSubscription = sub;

      unawaited(
        sub.done
            .then((_) {
              if (_disposed || _syncSubscription != sub) return;
              _setSyncState(SyncStatus.offline, 'Offline • Reconnecting...');
              _scheduleReconnect();
            })
            .catchError((Object _) {
              if (_disposed || _syncSubscription != sub) return;
              _setSyncState(SyncStatus.offline, 'Offline • Saved locally');
              _scheduleReconnect();
            }),
      );
    } catch (_) {
      if (_disposed) return;
      _setSyncState(SyncStatus.offline, 'Offline • Saved locally');
      _scheduleReconnect();
    } finally {
      _syncInFlight = false;
    }
  }

  void _handleMergeSuccess(OfflineSyncMergeEvent event) {
    if (_disposed) return;
    if (event is OfflineSyncReceivedMerge) {
      final session = _session;
      if (session != null) {
        unawaited(_reloadAll(session));
      }
      _setSyncState(SyncStatus.synced, _syncedLabel());
    } else if (event is OfflineSyncSentMerge) {
      _setSyncState(SyncStatus.synced, _syncedLabel());
    }
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(reconnectDelay, () {
      if (!_disposed && _syncStatus == SyncStatus.offline) {
        unawaited(triggerSync());
      }
    });
  }

  String _syncedLabel() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return 'Synced $hh:$mm';
  }

  void _setSyncState(SyncStatus status, String detail) {
    _syncStatus = status;
    _syncStatusDetail = detail;
    _safeNotify();
  }

  // ---------------------------------------------------------------------------
  // Cart Mutations (100% instant & offline-first)
  // ---------------------------------------------------------------------------

  @override
  ScanResult addSkuToCart(ProductSku sku) {
    if (!sku.isActive) {
      return ScanResult(
        success: false,
        message: '${sku.name} is inactive',
        sku: sku,
      );
    }
    if (sku.stockQuantity <= 0) {
      return ScanResult(
        success: false,
        message: '${sku.name} is out of stock',
        sku: sku,
      );
    }

    final idx = _findCartIndex(sku);
    if (idx >= 0) {
      final current = _cartItems[idx];
      if (current.quantity >= sku.stockQuantity) {
        return ScanResult(
          success: false,
          message:
              'Max stock (${sku.stockQuantity}) reached for ${sku.skuCode}',
          sku: sku,
          cartQuantity: current.quantity,
        );
      }
      final nextQty = current.quantity + 1;
      _cartItems[idx] = current.copyWith(sku: sku, quantity: nextQty);
      _safeNotify();
      return ScanResult(
        success: true,
        message: 'Added 1× ${sku.name} (cart: $nextQty)',
        sku: sku,
        cartQuantity: nextQty,
      );
    }

    _cartItems.add(CartItem(sku: sku, quantity: 1));
    _safeNotify();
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
    if (code.isEmpty) {
      return const ScanResult(
        success: false,
        message: 'Enter a barcode or SKU code',
      );
    }

    for (final sku in _skus) {
      if (sku.barcode.trim().toLowerCase() == code ||
          sku.skuCode.trim().toLowerCase() == code) {
        return addSkuToCart(sku);
      }
    }

    return ScanResult(
      success: false,
      message: 'No SKU matched "$rawCode"',
    );
  }

  @override
  void updateCartQuantity(ProductSku sku, int nextQuantity) {
    final idx = _findCartIndex(sku);
    if (idx < 0) return;

    if (nextQuantity <= 0) {
      _cartItems.removeAt(idx);
      _safeNotify();
      return;
    }

    final clamped = nextQuantity.clamp(1, sku.stockQuantity);
    _cartItems[idx] = _cartItems[idx].copyWith(sku: sku, quantity: clamped);
    _safeNotify();
  }

  @override
  void removeFromCart(ProductSku sku) {
    final idx = _findCartIndex(sku);
    if (idx < 0) return;
    _cartItems.removeAt(idx);
    _safeNotify();
  }

  @override
  void clearCart() {
    _cartItems.clear();
    _discountAmount = 0.0;
    _customerName = '';
    _customerPhone = '';
    _safeNotify();
  }

  @override
  void setPaymentMethod(String method) {
    _selectedPaymentMethod = method.toLowerCase();
    _safeNotify();
  }

  @override
  void setDiscountAmount(double amount) {
    _discountAmount = amount < 0 ? 0.0 : PosEngine.roundMoney(amount);
    _safeNotify();
  }

  @override
  void setCustomerDetails({String? name, String? phone}) {
    if (name != null) _customerName = name;
    if (phone != null) _customerPhone = phone;
    _safeNotify();
  }

  int _findCartIndex(ProductSku sku) {
    final key = sku.id?.uuid ?? sku.skuCode.toLowerCase();
    return _cartItems.indexWhere(
      (i) => (i.sku.id?.uuid ?? i.sku.skuCode.toLowerCase()) == key,
    );
  }

  // ---------------------------------------------------------------------------
  // Offline-First SQLite CRUD (CRDT Narrow-Column Updates)
  // ---------------------------------------------------------------------------

  @override
  Future<SaleInvoice?> completeSale({required bool generatePdf}) async {
    final session = _session;
    if (session == null) {
      throw StateError('Local database is not initialized.');
    }
    if (_cartItems.isEmpty) return null;

    _isCheckingOut = true;
    _safeNotify();

    try {
      final itemsSnapshot = List<CartItem>.from(_cartItems);

      // 1. Validate stock availability against latest catalog rows.
      final freshSkus = <String, ProductSku>{};
      for (final item in itemsSnapshot) {
        final skuId = item.sku.id;
        if (skuId == null) {
          throw StateError(
            'SKU ${item.sku.skuCode} is missing a persisted ID.',
          );
        }
        final latest = await ProductSku.db.findById(session, skuId);
        if (latest == null) {
          throw StateError('${item.sku.name} no longer exists.');
        }
        if (!PosEngine.canDeductStock(latest.stockQuantity, item.quantity)) {
          throw StateError(
            'Insufficient stock for ${latest.name} (available: ${latest.stockQuantity}).',
          );
        }
        freshSkus[skuId.uuid] = latest;
      }

      // 2. Compute deterministic totals & sequential invoice number.
      final now = DateTime.now();
      final dateKey = PosFormatters.dateKey(now);
      final totals = PosEngine.computeCartTotals(
        itemsSnapshot,
        discountAmount: _discountAmount,
      );
      final invoiceNumber = PosEngine.nextInvoiceNumber(
        dateKey: dateKey,
        existingInvoices: _invoices,
      );

      final invoice = SaleInvoice(
        invoiceNumber: invoiceNumber,
        customerName: _customerName.trim().isEmpty
            ? null
            : _customerName.trim(),
        customerPhone: _customerPhone.trim().isEmpty
            ? null
            : _customerPhone.trim(),
        paymentMethod: _selectedPaymentMethod,
        subtotal: totals.subtotal,
        taxTotal: totals.taxTotal,
        discountAmount: totals.appliedDiscount,
        grandTotal: totals.grandTotal,
        dateKey: dateKey,
        createdAt: now,
      );

      // 3. Persist invoice, line items, stock deductions, and audit logs.
      final savedInvoice = await SaleInvoice.db.insertRow(session, invoice);
      final invoiceId = savedInvoice.id!;

      final lineItemsToInsert = <SaleLineItem>[];
      final adjustmentsToInsert = <StockAdjustment>[];
      final updatedSkus = <ProductSku>[];

      for (var i = 0; i < itemsSnapshot.length; i++) {
        final item = itemsSnapshot[i];
        final latest = freshSkus[item.sku.id!.uuid]!;
        final nextStock = PosEngine.applyStockDelta(
          latest.stockQuantity,
          -item.quantity,
        );

        lineItemsToInsert.add(
          SaleLineItem(
            invoiceId: invoiceId,
            skuId: latest.id!,
            skuCode: latest.skuCode,
            productName: latest.name,
            quantity: item.quantity,
            unitPrice: latest.unitPrice,
            taxRatePercent: latest.taxRatePercent,
            lineTotal: totals.lineTotals[i],
          ),
        );

        adjustmentsToInsert.add(
          StockAdjustment(
            skuId: latest.id!,
            delta: -item.quantity,
            reason: 'sale',
            note: 'Sold on $invoiceNumber',
            createdAt: now,
          ),
        );

        // CRDT rule: update ONLY the columns that changed.
        final updated = await ProductSku.db.updateRow(
          session,
          latest.copyWith(stockQuantity: nextStock, updatedAt: now),
          columns: (t) => [t.stockQuantity, t.updatedAt],
        );
        updatedSkus.add(updated);
      }

      final savedLines = await SaleLineItem.db.insert(
        session,
        lineItemsToInsert,
      );
      final savedAdjustments = await StockAdjustment.db.insert(
        session,
        adjustmentsToInsert,
      );

      // 4. Optimistic UI state update before stream ticks.
      final updatedById = {for (final s in updatedSkus) s.id!.uuid: s};
      _skus = _skus
          .map((s) => updatedById[s.id?.uuid] ?? s)
          .toList(growable: false);
      _invoices = [savedInvoice, ..._invoices];
      _lineItems = [..._lineItems, ...savedLines];
      _stockAdjustments = [...savedAdjustments, ..._stockAdjustments];
      clearCart();

      // 5. Optional 100% offline local PDF invoice generation & download.
      if (generatePdf) {
        await InvoicePdfService.downloadInvoicePdf(
          invoice: savedInvoice,
          items: savedLines,
        );
      }

      return savedInvoice;
    } finally {
      _isCheckingOut = false;
      _safeNotify();
    }
  }

  @override
  Future<void> saveSku(SkuDraft draft) async {
    final session = _session;
    if (session == null) {
      throw StateError('Local database is not initialized.');
    }
    final now = DateTime.now();

    if (draft.isEditing) {
      final existing = await ProductSku.db.findById(session, draft.existingId!);
      if (existing == null) {
        throw StateError('SKU not found.');
      }
      final updated = await ProductSku.db.updateRow(
        session,
        existing.copyWith(
          skuCode: draft.skuCode,
          barcode: draft.barcode,
          name: draft.name,
          category: draft.category,
          unitPrice: draft.unitPrice,
          costPrice: draft.costPrice,
          taxRatePercent: draft.taxRatePercent,
          stockQuantity: draft.stockQuantity,
          lowStockThreshold: draft.lowStockThreshold,
          isActive: draft.isActive,
          updatedAt: now,
        ),
        columns: (t) => [
          t.skuCode,
          t.barcode,
          t.name,
          t.category,
          t.unitPrice,
          t.costPrice,
          t.taxRatePercent,
          t.stockQuantity,
          t.lowStockThreshold,
          t.isActive,
          t.updatedAt,
        ],
      );
      _skus = _skus
          .map((s) => s.id == updated.id ? updated : s)
          .toList(growable: false);
      _safeNotify();
      return;
    }

    final created = await ProductSku.db.insertRow(
      session,
      ProductSku(
        skuCode: draft.skuCode,
        barcode: draft.barcode,
        name: draft.name,
        category: draft.category,
        unitPrice: draft.unitPrice,
        costPrice: draft.costPrice,
        taxRatePercent: draft.taxRatePercent,
        stockQuantity: draft.stockQuantity,
        lowStockThreshold: draft.lowStockThreshold,
        isActive: draft.isActive,
        updatedAt: now,
      ),
    );
    _skus = [..._skus, created]..sort((a, b) => a.name.compareTo(b.name));
    _safeNotify();
  }

  @override
  Future<void> recordStockAdjustment(RestockRequest request) async {
    await adjustStock(
      sku: request.sku,
      delta: request.delta,
      reason: request.reason,
      note: request.note,
    );
  }

  /// Updates [ProductSku.stockQuantity] and records a [StockAdjustment] row.
  Future<void> adjustStock({
    required ProductSku sku,
    required int delta,
    required String reason,
    String? note,
  }) async {
    final session = _session;
    if (session == null) {
      throw StateError('Local database is not initialized.');
    }
    final skuId = sku.id;
    if (skuId == null) {
      throw StateError('SKU ${sku.skuCode} is missing a persisted ID.');
    }

    final latest = await ProductSku.db.findById(session, skuId) ?? sku;
    final nextStock = PosEngine.applyStockDelta(latest.stockQuantity, delta);
    final now = DateTime.now();

    final updated = await ProductSku.db.updateRow(
      session,
      latest.copyWith(stockQuantity: nextStock, updatedAt: now),
      columns: (t) => [t.stockQuantity, t.updatedAt],
    );

    final adj = await StockAdjustment.db.insertRow(
      session,
      StockAdjustment(
        skuId: skuId,
        delta: delta,
        reason: reason,
        note: note,
        createdAt: now,
      ),
    );

    _skus = _skus
        .map((s) => s.id == updated.id ? updated : s)
        .toList(growable: false);
    _stockAdjustments = [adj, ..._stockAdjustments];
    _reconcileCartWithCatalog();
    _safeNotify();
  }

  @override
  Future<void> downloadInvoicePdf(SaleInvoice invoice) async {
    final items = invoice.id == null
        ? const <SaleLineItem>[]
        : _lineItems
              .where((item) => item.invoiceId.uuid == invoice.id!.uuid)
              .toList();
    await InvoicePdfService.downloadInvoicePdf(
      invoice: invoice,
      items: items,
    );
  }

  @override
  Future<void> exportCsv() async {
    await InvoicePdfService.downloadCatalogAndSalesCsv(
      skus: _skus,
      invoices: _invoices,
    );
  }

  // ---------------------------------------------------------------------------
  // First-Run Deterministic Demo Seeding (UUIDv5 per user space)
  // ---------------------------------------------------------------------------

  Future<void> _seedIfEmpty(
    OfflineSyncDatabaseSession session,
    UuidValue userId,
  ) async {
    final skuCount = await ProductSku.db.count(session);
    final invCount = await SaleInvoice.db.count(session);
    if (skuCount > 0 || invCount > 0) return;

    const uuid = Uuid();
    UuidValue seedId(String key) => uuid.v5obj(userId.uuid, 'pospod:seed:$key');
    final now = DateTime.now();

    // 8 realistic SKUs: 5 healthy, 2 low-stock, 1 out-of-stock
    final demoSkus = <ProductSku>[
      ProductSku(
        id: seedId('sku:EL-101'),
        skuCode: 'EL-101',
        barcode: '8901001001011',
        name: 'USB-C Fast Charging Cable 1m',
        category: 'Electronics',
        unitPrice: 299.00,
        costPrice: 145.00,
        taxRatePercent: 18.0,
        stockQuantity: 28,
        lowStockThreshold: 6,
        updatedAt: now,
      ),
      ProductSku(
        id: seedId('sku:EL-102'),
        skuCode: 'EL-102',
        barcode: '8901001001028',
        name: 'Wireless Optical Mouse 2.4GHz',
        category: 'Electronics',
        unitPrice: 649.00,
        costPrice: 380.00,
        taxRatePercent: 18.0,
        stockQuantity: 3, // Low stock!
        lowStockThreshold: 5,
        updatedAt: now,
      ),
      ProductSku(
        id: seedId('sku:ST-201'),
        skuCode: 'ST-201',
        barcode: '8901001001035',
        name: 'A5 Hardcover Dotted Notebook',
        category: 'Stationery',
        unitPrice: 199.00,
        costPrice: 95.00,
        taxRatePercent: 12.0,
        stockQuantity: 42,
        lowStockThreshold: 8,
        updatedAt: now,
      ),
      ProductSku(
        id: seedId('sku:ST-202'),
        skuCode: 'ST-202',
        barcode: '8901001001042',
        name: 'Gel Roller Pen Pack (10s)',
        category: 'Stationery',
        unitPrice: 150.00,
        costPrice: 82.00,
        taxRatePercent: 12.0,
        stockQuantity: 4, // Low stock!
        lowStockThreshold: 6,
        updatedAt: now,
      ),
      ProductSku(
        id: seedId('sku:BV-301'),
        skuCode: 'BV-301',
        barcode: '8901001001059',
        name: 'Cold Brew Coffee Can 250ml',
        category: 'Beverages',
        unitPrice: 120.00,
        costPrice: 68.00,
        taxRatePercent: 5.0,
        stockQuantity: 36,
        lowStockThreshold: 10,
        updatedAt: now,
      ),
      ProductSku(
        id: seedId('sku:BV-302'),
        skuCode: 'BV-302',
        barcode: '8901001001066',
        name: 'Sparkling Lime Soda 330ml',
        category: 'Beverages',
        unitPrice: 65.00,
        costPrice: 34.00,
        taxRatePercent: 12.0,
        stockQuantity: 54,
        lowStockThreshold: 12,
        updatedAt: now,
      ),
      ProductSku(
        id: seedId('sku:AC-401'),
        skuCode: 'AC-401',
        barcode: '8901001001073',
        name: 'Braided MagSafe Phone Stand',
        category: 'Accessories',
        unitPrice: 499.00,
        costPrice: 260.00,
        taxRatePercent: 18.0,
        stockQuantity: 0, // Out of stock!
        lowStockThreshold: 5,
        updatedAt: now,
      ),
      ProductSku(
        id: seedId('sku:AC-402'),
        skuCode: 'AC-402',
        barcode: '8901001001080',
        name: 'Minimalist Aluminum Card Holder',
        category: 'Accessories',
        unitPrice: 449.00,
        costPrice: 215.00,
        taxRatePercent: 18.0,
        stockQuantity: 19,
        lowStockThreshold: 5,
        updatedAt: now,
      ),
    ];

    await ProductSku.db.insert(session, demoSkus, ignoreConflicts: true);

    final day0 = DateTime(now.year, now.month, now.day, 10, 15);
    final day0b = DateTime(now.year, now.month, now.day, 12, 40);
    final day1 = DateTime(now.year, now.month, now.day - 1, 16, 20);
    final day2 = DateTime(now.year, now.month, now.day - 2, 14, 5);

    final skuByCode = {for (final s in demoSkus) s.skuCode: s};

    final seedDefs = <_SeedInvoiceDef>[
      _SeedInvoiceDef(
        key: 'inv:1',
        createdAt: day2,
        paymentMethod: PosPaymentMethods.cash,
        customerName: 'Aarav Mehta',
        customerPhone: '9820112233',
        discount: 0,
        lines: [
          ('EL-101', 2),
          ('ST-201', 1),
        ],
      ),
      _SeedInvoiceDef(
        key: 'inv:2',
        createdAt: day1,
        paymentMethod: PosPaymentMethods.upi,
        customerName: 'Priya Nair',
        customerPhone: '9876543210',
        discount: 50,
        lines: [
          ('EL-102', 1),
          ('BV-301', 3),
          ('AC-402', 1),
        ],
      ),
      _SeedInvoiceDef(
        key: 'inv:3',
        createdAt: day0,
        paymentMethod: PosPaymentMethods.upi,
        customerName: 'Rohan Kapoor',
        discount: 0,
        lines: [
          ('EL-101', 1),
          ('BV-301', 2),
          ('ST-202', 1),
        ],
      ),
      _SeedInvoiceDef(
        key: 'inv:4',
        createdAt: day0b,
        paymentMethod: PosPaymentMethods.card,
        customerName: 'Ananya Verma',
        customerPhone: '9911223344',
        discount: 25,
        lines: [
          ('AC-402', 2),
          ('BV-302', 4),
        ],
      ),
    ];

    final existingSoFar = <SaleInvoice>[];
    final invoicesToInsert = <SaleInvoice>[];
    final lineItemsToInsert = <SaleLineItem>[];

    for (final def in seedDefs) {
      final dKey = PosFormatters.dateKey(def.createdAt);
      final invNumber = PosEngine.nextInvoiceNumber(
        dateKey: dKey,
        existingInvoices: existingSoFar,
      );
      final cartItems = def.lines
          .map((pair) => CartItem(sku: skuByCode[pair.$1]!, quantity: pair.$2))
          .toList();
      final totals = PosEngine.computeCartTotals(
        cartItems,
        discountAmount: def.discount,
      );
      final invId = seedId(def.key);

      final inv = SaleInvoice(
        id: invId,
        invoiceNumber: invNumber,
        customerName: def.customerName,
        customerPhone: def.customerPhone,
        paymentMethod: def.paymentMethod,
        subtotal: totals.subtotal,
        taxTotal: totals.taxTotal,
        discountAmount: totals.appliedDiscount,
        grandTotal: totals.grandTotal,
        dateKey: dKey,
        createdAt: def.createdAt,
      );
      existingSoFar.add(inv);
      invoicesToInsert.add(inv);

      for (var i = 0; i < cartItems.length; i++) {
        final item = cartItems[i];
        lineItemsToInsert.add(
          SaleLineItem(
            id: seedId('${def.key}:line:$i'),
            invoiceId: invId,
            skuId: item.sku.id!,
            skuCode: item.sku.skuCode,
            productName: item.sku.name,
            quantity: item.quantity,
            unitPrice: item.sku.unitPrice,
            taxRatePercent: item.sku.taxRatePercent,
            lineTotal: totals.lineTotals[i],
          ),
        );
      }
    }

    await SaleInvoice.db.insert(
      session,
      invoicesToInsert,
      ignoreConflicts: true,
    );
    await SaleLineItem.db.insert(
      session,
      lineItemsToInsert,
      ignoreConflicts: true,
    );
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    for (final sub in _watchSubscriptions) {
      unawaited(sub.cancel());
    }
    _watchSubscriptions.clear();
    final syncSub = _syncSubscription;
    _syncSubscription = null;
    final session = _session;
    _session = null;
    if (syncSub != null) {
      unawaited(
        syncSub.cancel().whenComplete(() {
          if (session != null) unawaited(session.close());
        }),
      );
    } else if (session != null) {
      unawaited(session.close());
    }
    super.dispose();
  }
}

class _SeedInvoiceDef {
  const _SeedInvoiceDef({
    required this.key,
    required this.createdAt,
    required this.paymentMethod,
    required this.discount,
    required this.lines,
    this.customerName,
    this.customerPhone,
  });

  final String key;
  final DateTime createdAt;
  final String paymentMethod;
  final double discount;
  final String? customerName;
  final String? customerPhone;
  final List<(String skuCode, int qty)> lines;
}
