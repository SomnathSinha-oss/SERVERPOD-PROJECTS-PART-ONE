import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_pod/controllers/pos_controller.dart';
import 'package:pos_pod/services/invoice_pdf_service.dart';
import 'package:pos_pod/services/pos_engine.dart';
import 'package:pos_pod_client/pos_pod_client.dart';

void main() {
  final cable = ProductSku(
    id: UuidValue.fromString('00000000-0000-7000-8000-000000000001'),
    skuCode: 'EL-101',
    barcode: '8901001001011',
    name: 'USB-C Cable',
    category: 'Electronics',
    unitPrice: 200.0,
    costPrice: 120.0,
    taxRatePercent: 18.0,
    stockQuantity: 10,
    lowStockThreshold: 5,
  );

  final coffee = ProductSku(
    id: UuidValue.fromString('00000000-0000-7000-8000-000000000002'),
    skuCode: 'BV-301',
    barcode: '8901001001059',
    name: 'Cold Brew',
    category: 'Beverages',
    unitPrice: 100.0,
    costPrice: 60.0,
    taxRatePercent: 5.0,
    stockQuantity: 3,
    lowStockThreshold: 5,
  );

  final stand = ProductSku(
    id: UuidValue.fromString('00000000-0000-7000-8000-000000000003'),
    skuCode: 'AC-401',
    barcode: '8901001001073',
    name: 'Phone Stand',
    category: 'Accessories',
    unitPrice: 500.0,
    costPrice: 250.0,
    taxRatePercent: 18.0,
    stockQuantity: 0,
    lowStockThreshold: 5,
  );

  group('PosEngine.computeCartTotals', () {
    test('computes per-line tax, subtotal, taxTotal, and grandTotal', () {
      final totals = PosEngine.computeCartTotals(
        [
          CartItem(sku: cable, quantity: 2), // 400 + 72 = 472
          CartItem(sku: coffee, quantity: 1), // 100 + 5 = 105
        ],
        discountAmount: 27.0,
      );
      expect(totals.subtotal, 500.0);
      expect(totals.taxTotal, 77.0);
      expect(totals.appliedDiscount, 27.0);
      expect(totals.grandTotal, 550.0);
      expect(totals.lineTotals, [472.0, 105.0]);
    });

    test('rounds fractional prices and taxes cleanly to 2 decimals', () {
      final oddItem = cable.copyWith(unitPrice: 33.33, taxRatePercent: 18.0);
      final totals = PosEngine.computeCartTotals(
        [CartItem(sku: oddItem, quantity: 3)],
        discountAmount: 0.004,
      );
      expect(totals.subtotal, 99.99);
      expect(totals.taxTotal, 18.0);
      expect(totals.appliedDiscount, 0.0);
      expect(totals.grandTotal, 117.99);
    });

    test('clamps discount to never exceed subtotal + tax or go negative', () {
      final over = PosEngine.computeCartTotals(
        [CartItem(sku: coffee, quantity: 1)], // 105
        discountAmount: 500.0,
      );
      expect(over.appliedDiscount, 105.0);
      expect(over.grandTotal, 0.0);

      final negative = PosEngine.computeCartTotals(
        [CartItem(sku: coffee, quantity: 1)],
        discountAmount: -50.0,
      );
      expect(negative.appliedDiscount, 0.0);
      expect(negative.grandTotal, 105.0);
    });

    test('returns zeros for an empty cart', () {
      final totals = PosEngine.computeCartTotals(const [], discountAmount: 20);
      expect(totals.subtotal, 0.0);
      expect(totals.taxTotal, 0.0);
      expect(totals.appliedDiscount, 0.0);
      expect(totals.grandTotal, 0.0);
    });
  });

  group('PosEngine.nextInvoiceNumber', () {
    test('starts at 001 and increments deterministically per dateKey', () {
      expect(
        PosEngine.nextInvoiceNumber(
          dateKey: '2026-12-20',
          existingInvoices: const [],
        ),
        'INV-20261220-001',
      );

      final first = SaleInvoice(
        invoiceNumber: 'INV-20261220-001',
        paymentMethod: 'cash',
        subtotal: 100,
        taxTotal: 5,
        grandTotal: 105,
        dateKey: '2026-12-20',
      );
      expect(
        PosEngine.nextInvoiceNumber(
          dateKey: '2026-12-20',
          existingInvoices: [first],
        ),
        'INV-20261220-002',
      );

      final existing = [
        first,
        SaleInvoice(
          invoiceNumber: 'INV-20261220-004',
          paymentMethod: 'upi',
          subtotal: 200,
          taxTotal: 36,
          grandTotal: 236,
          dateKey: '2026-12-20',
        ),
        SaleInvoice(
          invoiceNumber: 'INV-20261219-009',
          paymentMethod: 'card',
          subtotal: 200,
          taxTotal: 36,
          grandTotal: 236,
          dateKey: '2026-12-19',
        ),
      ];
      expect(
        PosEngine.nextInvoiceNumber(
          dateKey: '2026-12-20',
          existingInvoices: existing,
        ),
        'INV-20261220-005',
      );
    });
  });

  group('PosEngine stock guards & classification', () {
    test('classifies out_of_stock, low_stock, and healthy', () {
      expect(PosEngine.classifyStockKey(stand), 'out_of_stock');
      expect(PosEngine.classifyStockKey(coffee), 'low_stock');
      expect(PosEngine.classifyStockKey(cable), 'healthy');
    });

    test('never allows stock deduction below zero', () {
      expect(PosEngine.applyStockDelta(3, -10), 0);
      expect(PosEngine.applyStockDelta(0, -1), 0);
      expect(PosEngine.applyStockDelta(5, -2), 3);
      expect(PosEngine.applyStockDelta(5, 7), 12);

      expect(PosEngine.canDeductStock(3, 3), isTrue);
      expect(PosEngine.canDeductStock(3, 4), isFalse);
      expect(PosEngine.canDeductStock(0, 1), isFalse);
      expect(PosEngine.canDeductStock(5, 0), isFalse);
    });
  });

  group('PosEngine analytics', () {
    test('computes gross profit and payment split accurately', () {
      final invId = UuidValue.fromString(
        '00000000-0000-7000-8000-000000000010',
      );
      final inv2Id = UuidValue.fromString(
        '00000000-0000-7000-8000-000000000011',
      );
      final now = DateTime(2026, 12, 20, 11, 30);
      final inv = SaleInvoice(
        id: invId,
        invoiceNumber: 'INV-20261220-001',
        paymentMethod: 'upi',
        subtotal: 500,
        taxTotal: 77,
        grandTotal: 577,
        dateKey: '2026-12-20',
        createdAt: now,
      );
      final inv2 = SaleInvoice(
        id: inv2Id,
        invoiceNumber: 'INV-20261220-002',
        paymentMethod: 'cash',
        subtotal: 100,
        taxTotal: 5,
        grandTotal: 105,
        dateKey: '2026-12-20',
        createdAt: now,
      );
      final items = [
        SaleLineItem(
          invoiceId: invId,
          skuId: cable.id!,
          skuCode: cable.skuCode,
          productName: cable.name,
          quantity: 2,
          unitPrice: 200,
          taxRatePercent: 18,
          lineTotal: 472,
        ),
        SaleLineItem(
          invoiceId: invId,
          skuId: coffee.id!,
          skuCode: coffee.skuCode,
          productName: coffee.name,
          quantity: 1,
          unitPrice: 100,
          taxRatePercent: 5,
          lineTotal: 105,
        ),
        SaleLineItem(
          invoiceId: inv2Id,
          skuId: coffee.id!,
          skuCode: coffee.skuCode,
          productName: coffee.name,
          quantity: 1,
          unitPrice: 100,
          taxRatePercent: 5,
          lineTotal: 105,
        ),
      ];

      final summary = PosEngine.aggregateDailySummary(
        invoices: [inv, inv2],
        lineItems: items,
        skus: [cable, coffee, stand],
        now: now,
      );
      expect(summary.grossRevenue, 682.0);
      // (200 - 120)*2 + (100 - 60)*2 = 160 + 80 = 240
      expect(summary.netProfit, 240.0);
      expect(summary.billsCount, 2);
      expect(summary.averageBasketValue, 341.0);
      expect(summary.upiTotal, 577.0);
      expect(summary.cashTotal, 105.0);
      expect(summary.cardTotal, 0.0);
      expect(summary.lastSevenDays.length, 7);
    });

    test('handles zero sales cleanly with no NaN / division by zero', () {
      final summary = PosEngine.aggregateDailySummary(
        invoices: const [],
        lineItems: const [],
        skus: [cable],
        now: DateTime(2026, 12, 20),
      );
      expect(summary.grossRevenue, 0.0);
      expect(summary.netProfit, 0.0);
      expect(summary.billsCount, 0);
      expect(summary.averageBasketValue, 0.0);
      expect(summary.shareFor('cash'), 0.0);
      expect(summary.shareFor('upi'), 0.0);
      expect(summary.shareFor('card'), 0.0);
      expect(PosFormatters.marginPercent(0, 100), 0.0);
    });
  });

  group('InvoicePdfService', () {
    test('generates valid offline PDF bytes starting with %PDF-', () async {
      final invId = UuidValue.fromString(
        '00000000-0000-7000-8000-000000000020',
      );
      final inv = SaleInvoice(
        id: invId,
        invoiceNumber: 'INV-20261220-001',
        customerName: 'Aarav Mehta',
        paymentMethod: 'upi',
        subtotal: 200,
        taxTotal: 36,
        discountAmount: 10,
        grandTotal: 226,
        dateKey: '2026-12-20',
        createdAt: DateTime(2026, 12, 20, 12, 0),
      );
      final bytes = await InvoicePdfService.buildInvoicePdfBytes(
        invoice: inv,
        items: [
          SaleLineItem(
            invoiceId: invId,
            skuId: cable.id!,
            skuCode: cable.skuCode,
            productName: cable.name,
            quantity: 1,
            unitPrice: 200,
            taxRatePercent: 18,
            lineTotal: 236,
          ),
        ],
      );
      expect(bytes, isNotEmpty);
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });

    test('exports UTF-8 BOM CSV with unified inventory & sales columns', () {
      final inv = SaleInvoice(
        invoiceNumber: 'INV-20261220-001',
        customerName: 'Meera, K',
        paymentMethod: 'card',
        subtotal: 200,
        taxTotal: 36,
        grandTotal: 236,
        dateKey: '2026-12-20',
        createdAt: DateTime(2026, 12, 20, 12, 0),
      );
      final csv = InvoicePdfService.buildCatalogAndSalesCsv(
        skus: [cable],
        invoices: [inv],
      );
      expect(csv.startsWith('\uFEFF'), isTrue);
      final lines = csv.substring(1).trim().split('\n');
      expect(
        lines[0].trim(),
        'recordType,invoiceOrSku,nameOrCustomer,categoryOrPayment,quantity,subtotalOrCost,taxOrThreshold,grandTotalOrPrice,dateKey',
      );
      expect(lines[1], startsWith('inventory,EL-101,USB-C Cable,Electronics,'));
      expect(lines[2], startsWith('sale,INV-20261220-001,"Meera, K",card,'));
    });
  });
}
