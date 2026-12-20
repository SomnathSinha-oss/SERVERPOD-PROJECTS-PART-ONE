import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pos_pod_client/pos_pod_client.dart';

import '../controllers/pos_controller.dart';
import 'web_download_stub.dart'
    if (dart.library.js_interop) 'web_download_web.dart';

/// 100% client-side offline PDF invoice generator and CSV exporter.
///
/// Uses `package:pdf` standard Type-1 fonts (Helvetica / Courier) with `INR`
/// currency prefix so PDFs render crisply offline with zero missing glyphs or
/// network round-trips.
abstract final class InvoicePdfService {
  static const String shopName = 'PosPod Retail';
  static const String shopTagline = 'Local-First Small-Shop POS & Inventory';

  /// Builds the raw PDF bytes for [invoice] and its [items].
  static Future<Uint8List> buildInvoicePdfBytes({
    required SaleInvoice invoice,
    required List<SaleLineItem> items,
  }) async {
    final doc = pw.Document(
      title: 'Invoice ${invoice.invoiceNumber}',
      author: shopName,
    );

    final darkInk = PdfColor.fromHex('#0F172A');
    final slate = PdfColor.fromHex('#475569');
    final border = PdfColor.fromHex('#CBD5E1');
    final surface = PdfColor.fromHex('#F8FAFC');
    final accent = PdfColor.fromHex('#059669');

    final timestamp = PosFormatters.shortTimestamp(
      invoice.createdAt,
    ).replaceAll('•', '|');
    final paymentLabel = PosPaymentMethods.label(
      invoice.paymentMethod,
    ).toUpperCase();
    final hasCustomer =
        (invoice.customerName?.trim().isNotEmpty ?? false) ||
        (invoice.customerPhone?.trim().isNotEmpty ?? false);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Shop Header + Invoice Meta
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: surface,
                  border: pw.Border.all(color: border, width: 1),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          shopName,
                          style: pw.TextStyle(
                            fontSize: 20,
                            fontWeight: pw.FontWeight.bold,
                            color: darkInk,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          shopTagline,
                          style: pw.TextStyle(fontSize: 9, color: slate),
                        ),
                        if (hasCustomer) ...[
                          pw.SizedBox(height: 12),
                          pw.Text(
                            'BILL TO',
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: slate,
                            ),
                          ),
                          pw.SizedBox(height: 2),
                          if (invoice.customerName?.trim().isNotEmpty ?? false)
                            pw.Text(
                              invoice.customerName!.trim(),
                              style: pw.TextStyle(
                                fontSize: 10.5,
                                fontWeight: pw.FontWeight.bold,
                                color: darkInk,
                              ),
                            ),
                          if (invoice.customerPhone?.trim().isNotEmpty ?? false)
                            pw.Text(
                              invoice.customerPhone!.trim(),
                              style: pw.TextStyle(
                                font: pw.Font.courier(),
                                fontSize: 9.5,
                                color: slate,
                              ),
                            ),
                        ],
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: pw.BoxDecoration(
                            color: PdfColor.fromHex('#ECFDF5'),
                            border: pw.Border.all(color: accent, width: 0.8),
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                          child: pw.Text(
                            'TAX INVOICE',
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: accent,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          invoice.invoiceNumber,
                          style: pw.TextStyle(
                            font: pw.Font.courierBold(),
                            fontSize: 12,
                            color: darkInk,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          timestamp,
                          style: pw.TextStyle(fontSize: 9, color: slate),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          'Payment: $paymentLabel',
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: darkInk,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Itemized Table
              pw.TableHelper.fromTextArray(
                border: pw.TableBorder.all(color: border, width: 0.6),
                headerStyle: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: pw.BoxDecoration(color: darkInk),
                headerPadding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 7,
                ),
                cellStyle: pw.TextStyle(fontSize: 9, color: darkInk),
                cellPadding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                oddRowDecoration: pw.BoxDecoration(color: surface),
                columnWidths: {
                  0: const pw.FixedColumnWidth(72),
                  1: const pw.FlexColumnWidth(2.6),
                  2: const pw.FixedColumnWidth(42),
                  3: const pw.FixedColumnWidth(78),
                  4: const pw.FixedColumnWidth(48),
                  5: const pw.FixedColumnWidth(84),
                },
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                  5: pw.Alignment.centerRight,
                },
                headers: const <String>[
                  'SKU',
                  'Item',
                  'Qty',
                  'Unit Price',
                  'Tax %',
                  'Line Total',
                ],
                data: items
                    .map(
                      (item) => <String>[
                        item.skuCode,
                        item.productName,
                        item.quantity.toString(),
                        _money(item.unitPrice),
                        '${item.taxRatePercent.toStringAsFixed(0)}%',
                        _money(item.lineTotal),
                      ],
                    )
                    .toList(),
              ),
              pw.SizedBox(height: 18),

              // Summary Block
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  width: 248,
                  padding: const pw.EdgeInsets.all(14),
                  decoration: pw.BoxDecoration(
                    color: surface,
                    border: pw.Border.all(color: border, width: 1),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: [
                      _summaryRow('Subtotal', _money(invoice.subtotal), slate),
                      pw.SizedBox(height: 5),
                      _summaryRow('Tax Total', _money(invoice.taxTotal), slate),
                      if (invoice.discountAmount > 0) ...[
                        pw.SizedBox(height: 5),
                        _summaryRow(
                          'Discount',
                          '-${_money(invoice.discountAmount)}',
                          PdfColor.fromHex('#B45309'),
                        ),
                      ],
                      pw.SizedBox(height: 8),
                      pw.Divider(color: border, thickness: 1),
                      pw.SizedBox(height: 6),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'GRAND TOTAL',
                            style: pw.TextStyle(
                              fontSize: 10.5,
                              fontWeight: pw.FontWeight.bold,
                              color: darkInk,
                            ),
                          ),
                          pw.Text(
                            _money(invoice.grandTotal),
                            style: pw.TextStyle(
                              font: pw.Font.courierBold(),
                              fontSize: 13,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              pw.Spacer(),
              pw.Divider(color: border, thickness: 0.8),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Thank you for shopping with $shopName!',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: darkInk,
                    ),
                  ),
                  pw.Text(
                    'Generated locally on device - PosPod Offline Invoice',
                    style: pw.TextStyle(fontSize: 8, color: slate),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Generates and triggers an instant browser download for `<invoiceNumber>.pdf`.
  static Future<void> downloadInvoicePdf({
    required SaleInvoice invoice,
    required List<SaleLineItem> items,
  }) async {
    final bytes = await buildInvoicePdfBytes(invoice: invoice, items: items);
    await triggerBrowserDownload(
      bytes: bytes,
      filename: '${invoice.invoiceNumber}.pdf',
      mimeType: 'application/pdf',
    );
  }

  /// UTF-8 Byte Order Mark so Microsoft Excel on Windows renders Unicode cleanly.
  static const String utf8Bom = '\uFEFF';

  /// Builds a unified UTF-8 BOM CSV containing both sales ledger and inventory rows.
  ///
  /// Columns:
  /// `recordType,invoiceOrSku,nameOrCustomer,categoryOrPayment,quantity,subtotalOrCost,taxOrThreshold,grandTotalOrPrice,dateKey`
  static String buildCatalogAndSalesCsv({
    required List<ProductSku> skus,
    required List<SaleInvoice> invoices,
  }) {
    final buf = StringBuffer()
      ..write(utf8Bom)
      ..writeln(
        'recordType,invoiceOrSku,nameOrCustomer,categoryOrPayment,quantity,subtotalOrCost,taxOrThreshold,grandTotalOrPrice,dateKey',
      );

    for (final s in skus) {
      buf.writeln(
        [
          'inventory',
          _csv(s.skuCode),
          _csv(s.name),
          _csv(s.category),
          s.stockQuantity.toString(),
          s.costPrice.toStringAsFixed(2),
          s.lowStockThreshold.toString(),
          s.unitPrice.toStringAsFixed(2),
          _csv(PosFormatters.dateKey(s.updatedAt)),
        ].join(','),
      );
    }

    for (final i in invoices) {
      final customer = [
        if (i.customerName?.trim().isNotEmpty ?? false) i.customerName!.trim(),
        if (i.customerPhone?.trim().isNotEmpty ?? false)
          i.customerPhone!.trim(),
      ].join(' / ');
      buf.writeln(
        [
          'sale',
          _csv(i.invoiceNumber),
          _csv(customer.isEmpty ? 'Walk-in' : customer),
          _csv(i.paymentMethod),
          '1',
          i.subtotal.toStringAsFixed(2),
          i.taxTotal.toStringAsFixed(2),
          i.grandTotal.toStringAsFixed(2),
          _csv(i.dateKey),
        ].join(','),
      );
    }

    return buf.toString();
  }

  /// Generates and downloads a UTF-8 BOM CSV snapshot of sales and inventory.
  static Future<void> downloadCatalogAndSalesCsv({
    required List<ProductSku> skus,
    required List<SaleInvoice> invoices,
  }) async {
    final csv = buildCatalogAndSalesCsv(skus: skus, invoices: invoices);
    final today = PosFormatters.dateKey(DateTime.now());
    final bytes = Uint8List.fromList(utf8.encode(csv));
    await triggerBrowserDownload(
      bytes: bytes,
      filename: 'pospod_export_$today.csv',
      mimeType: 'text/csv;charset=utf-8',
    );
  }

  static pw.Widget _summaryRow(String label, String value, PdfColor color) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 9.5, color: color)),
        pw.Text(
          value,
          style: pw.TextStyle(
            font: pw.Font.courier(),
            fontSize: 9.5,
            color: color,
          ),
        ),
      ],
    );
  }

  static String _money(double amount) => 'INR ${amount.toStringAsFixed(2)}';

  static String _csv(String raw) {
    if (raw.contains(',') || raw.contains('"') || raw.contains('\n')) {
      return '"${raw.replaceAll('"', '""')}"';
    }
    return raw;
  }
}
