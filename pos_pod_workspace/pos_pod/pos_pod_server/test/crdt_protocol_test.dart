import 'dart:io';

import 'package:pos_pod_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

void main() {
  group('PosPod CRDT model serialization', () {
    test('ProductSku round-trips JSON with defaults preserved', () {
      final sku = ProductSku(
        skuCode: 'EL-101',
        barcode: '8901001001011',
        name: 'USB-C Fast Cable',
        category: 'Electronics',
        unitPrice: 299.0,
        costPrice: 145.0,
        stockQuantity: 12,
      );

      expect(sku.taxRatePercent, 18.0);
      expect(sku.lowStockThreshold, 5);
      expect(sku.isActive, isTrue);

      final decoded = ProductSku.fromJson(sku.toJson());
      expect(decoded.skuCode, 'EL-101');
      expect(decoded.barcode, '8901001001011');
      expect(decoded.unitPrice, 299.0);
      expect(decoded.costPrice, 145.0);
      expect(decoded.taxRatePercent, 18.0);
      expect(decoded.stockQuantity, 12);
      expect(decoded.lowStockThreshold, 5);
      expect(decoded.isActive, isTrue);
    });

    test('SaleInvoice round-trips JSON with discount default 0.0', () {
      final inv = SaleInvoice(
        invoiceNumber: 'INV-20261220-001',
        customerName: 'Aarav Mehta',
        paymentMethod: 'upi',
        subtotal: 299.0,
        taxTotal: 53.82,
        grandTotal: 352.82,
        dateKey: '2026-12-20',
      );
      expect(inv.discountAmount, 0.0);

      final decoded = SaleInvoice.fromJson(inv.toJson());
      expect(decoded.invoiceNumber, 'INV-20261220-001');
      expect(decoded.customerName, 'Aarav Mehta');
      expect(decoded.paymentMethod, 'upi');
      expect(decoded.grandTotal, 352.82);
    });

    test('SaleLineItem and StockAdjustment round-trip JSON cleanly', () {
      final invId = UuidValue.fromString(
        '00000000-0000-7000-8000-000000000001',
      );
      final skuId = UuidValue.fromString(
        '00000000-0000-7000-8000-000000000002',
      );

      final line = SaleLineItem(
        invoiceId: invId,
        skuId: skuId,
        skuCode: 'EL-101',
        productName: 'USB-C Fast Cable',
        quantity: 2,
        unitPrice: 299.0,
        taxRatePercent: 18.0,
        lineTotal: 705.64,
      );
      final decodedLine = SaleLineItem.fromJson(line.toJson());
      expect(decodedLine.invoiceId, invId);
      expect(decodedLine.skuId, skuId);
      expect(decodedLine.lineTotal, 705.64);

      final adj = StockAdjustment(
        skuId: skuId,
        delta: -2,
        reason: 'sale',
        note: 'Sold on INV-20261220-001',
      );
      final decodedAdj = StockAdjustment.fromJson(adj.toJson());
      expect(decodedAdj.skuId, skuId);
      expect(decodedAdj.delta, -2);
      expect(decodedAdj.reason, 'sale');
      expect(decodedAdj.note, 'Sold on INV-20261220-001');
    });
  });

  group('PostgreSQL CRDT migration integrity', () {
    test(
      'latest migration creates synced tables, scoped unique indexes, and deferred cascade FKs',
      () {
        final migrationsDir = Directory('migrations');
        final entries = migrationsDir.listSync().whereType<Directory>().toList()
          ..sort((a, b) => a.path.compareTo(b.path));
        expect(entries, isNotEmpty);

        final latestSql = File(
          '${entries.last.path}${Platform.pathSeparator}migration.sql',
        ).readAsStringSync();

        // All 4 domain tables
        expect(latestSql, contains('CREATE TABLE "product_skus"'));
        expect(latestSql, contains('CREATE TABLE "sale_invoices"'));
        expect(latestSql, contains('CREATE TABLE "sale_line_items"'));
        expect(latestSql, contains('CREATE TABLE "stock_adjustments"'));

        // Offline sync / CRDT engine tables
        expect(latestSql, contains('CREATE TABLE "crdt_data_rows"'));
        expect(latestSql, contains('CREATE TABLE "crdt_data_fields"'));
        expect(latestSql, contains('CREATE TABLE "crdt_data_tombstone"'));
        expect(latestSql, contains('CREATE TABLE "offline_sync_spaces"'));

        // spaceId-scoped unique indexes
        expect(
          latestSql,
          contains('UNIQUE INDEX "product_skus__spaceId__skuCode__unique_idx"'),
        );
        expect(
          latestSql,
          contains('UNIQUE INDEX "product_skus__spaceId__barcode__unique_idx"'),
        );
        expect(
          latestSql,
          contains(
            'UNIQUE INDEX "sale_invoices__spaceId__invoiceNumber__unique_idx"',
          ),
        );

        // Deferred Cascade FKs on domain tables (and never RESTRICT)
        expect(latestSql, contains('ON DELETE CASCADE'));
        expect(latestSql, contains('DEFERRABLE INITIALLY DEFERRED'));
        expect(latestSql, isNot(contains('ON DELETE RESTRICT')));
      },
    );
  });
}
