// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pos_pod_client/pos_pod_client.dart';

import '../controllers/pos_controller.dart';
import '../theme/pos_theme.dart';
import 'pos_badges.dart';

enum _StockFilter { all, lowStock, outOfStock }

/// Inventory & Low-Stock Alerts management table with inline restock & edit.
class InventoryView extends StatefulWidget {
  const InventoryView({
    super.key,
    required this.controller,
    required this.onRestock,
    required this.onEditSku,
    required this.onNewSku,
  });

  final PosController controller;
  final ValueChanged<ProductSku> onRestock;
  final ValueChanged<ProductSku> onEditSku;
  final VoidCallback onNewSku;

  @override
  State<InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<InventoryView> {
  final _searchCtrl = TextEditingController();
  _StockFilter _stockFilter = _StockFilter.all;
  String _selectedCategory = PosCategories.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ProductSku> _applyFilters(List<ProductSku> source) {
    final query = _searchQuery.trim().toLowerCase();
    return source.where((sku) {
      if (_stockFilter == _StockFilter.outOfStock && sku.stockQuantity > 0) {
        return false;
      }
      if (_stockFilter == _StockFilter.lowStock &&
          !(sku.stockQuantity > 0 &&
              sku.stockQuantity <= sku.lowStockThreshold)) {
        return false;
      }
      if (_selectedCategory != PosCategories.all &&
          sku.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return sku.name.toLowerCase().contains(query) ||
          sku.skuCode.toLowerCase().contains(query) ||
          sku.barcode.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allSkus = widget.controller.skus;
        final filtered = _applyFilters(allSkus);

        final outCount = allSkus.where((s) => s.stockQuantity <= 0).length;
        final lowCount = allSkus
            .where(
              (s) =>
                  s.stockQuantity > 0 && s.stockQuantity <= s.lowStockThreshold,
            )
            .length;
        final stockValue = allSkus.fold<double>(
          0,
          (sum, s) =>
              sum + (s.stockQuantity > 0 ? s.costPrice * s.stockQuantity : 0),
        );

        return Container(
          color: PosColors.bgObsidian,
          padding: const EdgeInsets.all(PosSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary KPI Strip
              Wrap(
                spacing: PosSpacing.md,
                runSpacing: PosSpacing.md,
                children: [
                  _MiniStatTile(
                    label: 'Total SKUs',
                    value: '${allSkus.length}',
                    accent: PosColors.cyan,
                    icon: Icons.inventory_2_outlined,
                  ),
                  _MiniStatTile(
                    label: 'Low Stock Alerts',
                    value: '$lowCount',
                    accent: PosColors.amber,
                    icon: Icons.warning_amber_rounded,
                  ),
                  _MiniStatTile(
                    label: 'Out of Stock',
                    value: '$outCount',
                    accent: PosColors.crimson,
                    icon: Icons.error_outline,
                  ),
                  _MiniStatTile(
                    label: 'Inventory Cost Value',
                    value: PosFormatters.inr(stockValue),
                    accent: PosColors.emerald,
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ],
              ),
              const SizedBox(height: PosSpacing.lg),

              // Filter Toolbar
              Container(
                padding: const EdgeInsets.all(PosSpacing.md),
                decoration: PosDecorations.panel(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: PosSpacing.md,
                      runSpacing: PosSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Stock Status Segmented Filters
                        _StockFilterChip(
                          label: 'All (${allSkus.length})',
                          selected: _stockFilter == _StockFilter.all,
                          accent: PosColors.cyan,
                          onTap: () =>
                              setState(() => _stockFilter = _StockFilter.all),
                        ),
                        _StockFilterChip(
                          label: 'Low Stock ($lowCount)',
                          selected: _stockFilter == _StockFilter.lowStock,
                          accent: PosColors.amber,
                          onTap: () => setState(
                            () => _stockFilter = _StockFilter.lowStock,
                          ),
                        ),
                        _StockFilterChip(
                          label: 'Out of Stock ($outCount)',
                          selected: _stockFilter == _StockFilter.outOfStock,
                          accent: PosColors.crimson,
                          onTap: () => setState(
                            () => _stockFilter = _StockFilter.outOfStock,
                          ),
                        ),
                        const SizedBox(width: PosSpacing.sm),
                        SizedBox(
                          width: 260,
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            decoration: InputDecoration(
                              hintText: 'Filter SKU, barcode, name...',
                              prefixIcon: const Icon(Icons.search, size: 16),
                              suffixIcon: _searchQuery.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.close, size: 15),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            dropdownColor: PosColors.surfaceElevated,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 9,
                              ),
                            ),
                            items: PosCategories.withAll
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      c,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedCategory = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PosSpacing.md),

              // SKU Data Table
              Expanded(
                child: Container(
                  decoration: PosDecorations.panel(),
                  clipBehavior: Clip.antiAlias,
                  child: filtered.isEmpty
                      ? _EmptyInventoryState(
                          isTrulyEmpty: allSkus.isEmpty,
                          onNewSku: widget.onNewSku,
                          onReset: () {
                            _searchCtrl.clear();
                            setState(() {
                              _searchQuery = '';
                              _stockFilter = _StockFilter.all;
                              _selectedCategory = PosCategories.all;
                            });
                          },
                        )
                      : _InventoryDataTable(
                          skus: filtered,
                          onRestock: widget.onRestock,
                          onEditSku: widget.onEditSku,
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InventoryDataTable extends StatelessWidget {
  const _InventoryDataTable({
    required this.skus,
    required this.onRestock,
    required this.onEditSku,
  });

  final List<ProductSku> skus;
  final ValueChanged<ProductSku> onRestock;
  final ValueChanged<ProductSku> onEditSku;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1040),
          child: DataTable(
            columns: const [
              DataColumn(label: Text('SKU CODE')),
              DataColumn(label: Text('BARCODE')),
              DataColumn(label: Text('PRODUCT NAME')),
              DataColumn(label: Text('COST / UNIT'), numeric: true),
              DataColumn(label: Text('MARGIN %'), numeric: true),
              DataColumn(label: Text('STOCK / THR'), numeric: true),
              DataColumn(label: Text('STATUS')),
              DataColumn(label: Text('ACTIONS')),
            ],
            rows: skus.map((sku) {
              final margin = PosFormatters.marginPercent(
                sku.unitPrice,
                sku.costPrice,
              );
              final marginColor = margin >= 20
                  ? PosColors.emerald
                  : (margin >= 5 ? PosColors.amber : PosColors.crimson);
              final stockColor = PosColors.stockStatus(
                sku.stockQuantity,
                sku.lowStockThreshold,
              );

              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      sku.skuCode,
                      style: PosTypography.code.copyWith(
                        color: PosColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(sku.barcode, style: PosTypography.code),
                  ),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sku.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: PosColors.textPrimary,
                            ),
                          ),
                          Text(
                            sku.isActive
                                ? sku.category
                                : '${sku.category} • Inactive',
                            style: const TextStyle(
                              fontSize: 11,
                              color: PosColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      '${PosFormatters.inr(sku.costPrice, showDecimals: true)} / ${PosFormatters.inr(sku.unitPrice, showDecimals: true)}',
                      style: PosTypography.mono(fontSize: 12),
                    ),
                  ),
                  DataCell(
                    Text(
                      PosFormatters.percent(margin),
                      style: PosTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: marginColor,
                      ),
                    ),
                  ),
                  DataCell(
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${sku.stockQuantity}',
                            style: PosTypography.mono(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: stockColor,
                            ),
                          ),
                          TextSpan(
                            text: ' / ${sku.lowStockThreshold}',
                            style: PosTypography.mono(
                              fontSize: 12,
                              color: PosColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DataCell(
                    StockStatusBadge(
                      quantity: sku.stockQuantity,
                      lowStockThreshold: sku.lowStockThreshold,
                      compact: true,
                    ),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => onRestock(sku),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: PosColors.emerald,
                            side: BorderSide(color: PosColors.emeraldBorder),
                            minimumSize: const Size(0, 30),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 14),
                          label: const Text(
                            'Restock',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: PosSpacing.xs),
                        IconButton(
                          tooltip: 'Edit SKU',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onEditSku(sku),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                        ),
                      ],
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

class _StockFilterChip extends StatelessWidget {
  const _StockFilterChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: PosRadii.borderSm,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: PosSpacing.md,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.14)
              : PosColors.surfaceElevated,
          borderRadius: PosRadii.borderSm,
          border: Border.all(
            color: selected ? accent : PosColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accent : PosColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MiniStatTile extends StatelessWidget {
  const _MiniStatTile({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  final String label;
  final String value;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 210),
      padding: const EdgeInsets.symmetric(
        horizontal: PosSpacing.lg,
        vertical: PosSpacing.md,
      ),
      decoration: PosDecorations.panel(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: PosDecorations.statusPill(accent),
            child: Icon(icon, size: 17, color: accent),
          ),
          const SizedBox(width: PosSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: PosColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: PosTypography.mono(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: PosColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyInventoryState extends StatelessWidget {
  const _EmptyInventoryState({
    required this.isTrulyEmpty,
    required this.onNewSku,
    required this.onReset,
  });

  final bool isTrulyEmpty;
  final VoidCallback onNewSku;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PosSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_outlined,
              size: 42,
              color: PosColors.textMuted,
            ),
            const SizedBox(height: PosSpacing.md),
            Text(
              isTrulyEmpty
                  ? 'No SKUs in inventory yet.'
                  : 'No SKUs match these filters.',
              style: const TextStyle(
                fontSize: 14,
                color: PosColors.textSecondary,
              ),
            ),
            const SizedBox(height: PosSpacing.md),
            isTrulyEmpty
                ? FilledButton.icon(
                    onPressed: onNewSku,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('New SKU'),
                  )
                : OutlinedButton(
                    onPressed: onReset,
                    child: const Text('Reset Filters'),
                  ),
          ],
        ),
      ),
    );
  }
}
