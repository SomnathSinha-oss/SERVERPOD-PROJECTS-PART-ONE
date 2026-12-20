// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos_pod_client/pos_pod_client.dart';

import '../controllers/pos_controller.dart';
import '../theme/pos_theme.dart';
import 'pos_badges.dart';

/// Split-pane POS Checkout Terminal: filterable SKU catalog + live billing deck.
class PosTerminalView extends StatefulWidget {
  const PosTerminalView({
    super.key,
    required this.controller,
    required this.onCheckout,
    this.onScanFeedback,
  });

  final PosController controller;
  final Future<void> Function({required bool generatePdf}) onCheckout;
  final void Function(ScanResult result)? onScanFeedback;

  @override
  State<PosTerminalView> createState() => _PosTerminalViewState();
}

class _PosTerminalViewState extends State<PosTerminalView> {
  final _searchCtrl = TextEditingController();
  final _customerNameCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();

  String _selectedCategory = PosCategories.all;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _syncFieldsFromController();
    widget.controller.addListener(_syncFieldsFromController);
  }

  @override
  void didUpdateWidget(covariant PosTerminalView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncFieldsFromController);
      widget.controller.addListener(_syncFieldsFromController);
      _syncFieldsFromController();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFieldsFromController);
    _searchCtrl.dispose();
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  void _syncFieldsFromController() {
    final ctrl = widget.controller;
    if (ctrl.customerName.isEmpty && _customerNameCtrl.text.isNotEmpty) {
      _customerNameCtrl.clear();
    }
    if (ctrl.customerPhone.isEmpty && _customerPhoneCtrl.text.isNotEmpty) {
      _customerPhoneCtrl.clear();
    }
    if (ctrl.discountAmount == 0 && _discountCtrl.text.isNotEmpty) {
      final parsed = double.tryParse(_discountCtrl.text.trim()) ?? 0;
      if (parsed != 0) _discountCtrl.clear();
    }
  }

  List<ProductSku> get _filteredSkus {
    final query = _searchQuery.trim().toLowerCase();
    return widget.controller.skus.where((sku) {
      if (!sku.isActive) return false;
      if (_selectedCategory != PosCategories.all &&
          sku.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return sku.name.toLowerCase().contains(query) ||
          sku.skuCode.toLowerCase().contains(query) ||
          sku.barcode.toLowerCase().contains(query) ||
          sku.category.toLowerCase().contains(query);
    }).toList();
  }

  void _handleTileTap(ProductSku sku) {
    final result = widget.controller.addSkuToCart(sku);
    widget.onScanFeedback?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final skus = _filteredSkus;
        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            final catalogPane = _CatalogPane(
              skus: skus,
              controller: widget.controller,
              searchController: _searchCtrl,
              selectedCategory: _selectedCategory,
              onCategorySelected: (c) => setState(() => _selectedCategory = c),
              onSearchChanged: (q) => setState(() => _searchQuery = q),
              onTapSku: _handleTileTap,
            );
            final cartPane = _CartBillingDeck(
              controller: widget.controller,
              customerNameController: _customerNameCtrl,
              customerPhoneController: _customerPhoneCtrl,
              discountController: _discountCtrl,
              onCheckout: widget.onCheckout,
            );

            if (isWide) {
              final cartWidth = (constraints.maxWidth * 0.36).clamp(
                360.0,
                440.0,
              );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: catalogPane),
                  Container(width: 1, color: PosColors.border),
                  SizedBox(width: cartWidth, child: cartPane),
                ],
              );
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 480, child: catalogPane),
                  Container(height: 1, color: PosColors.border),
                  SizedBox(height: 620, child: cartPane),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _CatalogPane extends StatelessWidget {
  const _CatalogPane({
    required this.skus,
    required this.controller,
    required this.searchController,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onSearchChanged,
    required this.onTapSku,
  });

  final List<ProductSku> skus;
  final PosController controller;
  final TextEditingController searchController;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ProductSku> onTapSku;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: PosColors.bgObsidian,
      padding: const EdgeInsets.all(PosSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search catalog by name, SKU code, or barcode...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () {
                              searchController.clear();
                              onSearchChanged('');
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(width: PosSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: PosSpacing.md,
                  vertical: 9,
                ),
                decoration: PosDecorations.panel(),
                child: Text(
                  '${skus.length} SKUs',
                  style: PosTypography.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PosColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: PosSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: PosCategories.withAll.map((cat) {
                final selected = cat == selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: PosSpacing.sm),
                  child: FilterChip(
                    label: Text(cat),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (_) => onCategorySelected(cat),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? PosColors.cyan
                          : PosColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: selected ? PosColors.cyan : PosColors.border,
                      width: 1,
                    ),
                    backgroundColor: PosColors.surfaceCharcoal,
                    selectedColor: PosColors.cyanTint,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: PosSpacing.md),
          Expanded(
            child: skus.isEmpty
                ? _EmptyCatalogState(
                    hasFilter:
                        selectedCategory != PosCategories.all ||
                        searchController.text.isNotEmpty,
                    onReset: () {
                      searchController.clear();
                      onSearchChanged('');
                      onCategorySelected(PosCategories.all);
                    },
                  )
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 260,
                          mainAxisSpacing: PosSpacing.md,
                          crossAxisSpacing: PosSpacing.md,
                          childAspectRatio: 1.12,
                        ),
                    itemCount: skus.length,
                    itemBuilder: (context, index) {
                      final sku = skus[index];
                      final qtyInCart = controller.cartQuantityFor(sku);
                      return _SkuCatalogTile(
                        sku: sku,
                        qtyInCart: qtyInCart,
                        onTap: sku.stockQuantity <= 0
                            ? null
                            : () => onTapSku(sku),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SkuCatalogTile extends StatelessWidget {
  const _SkuCatalogTile({
    required this.sku,
    required this.qtyInCart,
    required this.onTap,
  });

  final ProductSku sku;
  final int qtyInCart;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final outOfStock = sku.stockQuantity <= 0;
    final inCart = qtyInCart > 0;
    final borderColor = inCart
        ? PosColors.emerald
        : (outOfStock
              ? PosColors.crimson.withValues(alpha: 0.35)
              : PosColors.border);

    return Opacity(
      opacity: outOfStock ? 0.58 : 1.0,
      child: Material(
        color: PosColors.surfaceCharcoal,
        borderRadius: PosRadii.borderMd,
        child: InkWell(
          onTap: onTap,
          borderRadius: PosRadii.borderMd,
          hoverColor: outOfStock ? Colors.transparent : PosColors.surfaceHover,
          child: Container(
            padding: const EdgeInsets.all(PosSpacing.md),
            decoration: BoxDecoration(
              borderRadius: PosRadii.borderMd,
              border: Border.all(
                color: borderColor,
                width: inCart ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sku.skuCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PosTypography.code.copyWith(
                          fontSize: 11,
                          color: inCart
                              ? PosColors.emerald
                              : PosColors.textMuted,
                        ),
                      ),
                    ),
                    if (inCart)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: PosColors.emerald,
                          borderRadius: PosRadii.borderSm,
                        ),
                        child: Text(
                          '×$qtyInCart',
                          style: PosTypography.mono(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: PosColors.textOnAccent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: PosSpacing.sm),
                Expanded(
                  child: Text(
                    sku.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      color: PosColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: PosSpacing.xs),
                Text(
                  sku.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: PosColors.textMuted,
                  ),
                ),
                const SizedBox(height: PosSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      PosFormatters.inr(sku.unitPrice, showDecimals: true),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PosTypography.price.copyWith(
                        color: outOfStock
                            ? PosColors.textMuted
                            : PosColors.textPrimary,
                      ),
                    ),
                    StockStatusBadge(
                      quantity: sku.stockQuantity,
                      lowStockThreshold: sku.lowStockThreshold,
                      showQuantity: true,
                      compact: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartBillingDeck extends StatelessWidget {
  const _CartBillingDeck({
    required this.controller,
    required this.customerNameController,
    required this.customerPhoneController,
    required this.discountController,
    required this.onCheckout,
  });

  final PosController controller;
  final TextEditingController customerNameController;
  final TextEditingController customerPhoneController;
  final TextEditingController discountController;
  final Future<void> Function({required bool generatePdf}) onCheckout;

  @override
  Widget build(BuildContext context) {
    final items = controller.cartItems;
    final hasItems = items.isNotEmpty;
    final busy = controller.isCheckingOut;

    return Container(
      color: PosColors.surfaceCharcoal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cart Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: PosSpacing.lg,
              vertical: PosSpacing.md,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: PosColors.border, width: 1),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 18,
                  color: PosColors.emerald,
                ),
                const SizedBox(width: PosSpacing.sm),
                const Text(
                  'Active Cart',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PosColors.textPrimary,
                  ),
                ),
                const SizedBox(width: PosSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: PosDecorations.statusPill(
                    hasItems ? PosColors.emerald : PosColors.textMuted,
                  ),
                  child: Text(
                    '${controller.cartUnitCount} items',
                    style: PosTypography.badgeMono.copyWith(
                      color: hasItems
                          ? PosColors.emerald
                          : PosColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ),
                const Spacer(),
                if (hasItems)
                  TextButton.icon(
                    onPressed: busy ? null : controller.clearCart,
                    style: TextButton.styleFrom(
                      foregroundColor: PosColors.crimson,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.delete_sweep_outlined, size: 16),
                    label: const Text('Clear', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),

          // Cart Line Items
          Expanded(
            child: !hasItems
                ? const _EmptyCartState()
                : ListView.separated(
                    padding: const EdgeInsets.all(PosSpacing.md),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: PosSpacing.sm),
                    itemBuilder: (context, index) => _CartLineTile(
                      item: items[index],
                      onDecrement: () => controller.updateCartQuantity(
                        items[index].sku,
                        items[index].quantity - 1,
                      ),
                      onIncrement:
                          items[index].quantity >=
                              items[index].sku.stockQuantity
                          ? null
                          : () => controller.updateCartQuantity(
                              items[index].sku,
                              items[index].quantity + 1,
                            ),
                      onRemove: () =>
                          controller.removeFromCart(items[index].sku),
                    ),
                  ),
          ),

          // Billing Controls & Totals
          Container(
            padding: const EdgeInsets.all(PosSpacing.lg),
            decoration: const BoxDecoration(
              color: PosColors.bgObsidian,
              border: Border(
                top: BorderSide(color: PosColors.border, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Optional Customer Name / Phone
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: customerNameController,
                        onChanged: (v) =>
                            controller.setCustomerDetails(name: v),
                        decoration: const InputDecoration(
                          hintText: 'Customer name (opt.)',
                          prefixIcon: Icon(Icons.person_outline, size: 15),
                        ),
                      ),
                    ),
                    const SizedBox(width: PosSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: customerPhoneController,
                        onChanged: (v) =>
                            controller.setCustomerDetails(phone: v),
                        keyboardType: TextInputType.phone,
                        style: PosTypography.mono(fontSize: 12),
                        decoration: const InputDecoration(
                          hintText: 'Phone (opt.)',
                          prefixIcon: Icon(Icons.phone_outlined, size: 15),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PosSpacing.sm),

                // Payment Method Selector
                Row(
                  children: PosPaymentMethods.values.map((method) {
                    final selected =
                        controller.selectedPaymentMethod.toLowerCase() ==
                        method;
                    final accent = PosColors.paymentMethod(method);
                    final icon = switch (method) {
                      PosPaymentMethods.upi => Icons.qr_code_2,
                      PosPaymentMethods.card => Icons.credit_card,
                      _ => Icons.payments_outlined,
                    };
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: method == PosPaymentMethods.card
                              ? 0
                              : PosSpacing.xs,
                        ),
                        child: InkWell(
                          onTap: () => controller.setPaymentMethod(method),
                          borderRadius: PosRadii.borderSm,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? accent.withValues(alpha: 0.14)
                                  : PosColors.surfaceCharcoal,
                              borderRadius: PosRadii.borderSm,
                              border: Border.all(
                                color: selected ? accent : PosColors.border,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icon,
                                  size: 14,
                                  color: selected
                                      ? accent
                                      : PosColors.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  PosPaymentMethods.label(method),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? accent
                                        : PosColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: PosSpacing.sm),

                // Flat Discount Input
                Row(
                  children: [
                    const Text(
                      'Flat Discount',
                      style: TextStyle(
                        fontSize: 12,
                        color: PosColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 130,
                      child: TextField(
                        controller: discountController,
                        textAlign: TextAlign.right,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}$'),
                          ),
                        ],
                        style: PosTypography.mono(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: PosColors.amber,
                        ),
                        decoration: const InputDecoration(
                          prefixText: '₹ ',
                          hintText: '0.00',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        onChanged: (v) {
                          final val = double.tryParse(v.trim()) ?? 0.0;
                          controller.setDiscountAmount(val < 0 ? 0 : val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PosSpacing.md),
                const Divider(),
                const SizedBox(height: PosSpacing.sm),

                // Itemized Totals
                _TotalRow(
                  label: 'Subtotal',
                  value: PosFormatters.inr(
                    controller.cartSubtotal,
                    showDecimals: true,
                  ),
                ),
                const SizedBox(height: 4),
                _TotalRow(
                  label: 'Tax (GST)',
                  value: PosFormatters.inr(
                    controller.cartTaxTotal,
                    showDecimals: true,
                  ),
                ),
                if (controller.discountAmount > 0) ...[
                  const SizedBox(height: 4),
                  _TotalRow(
                    label: 'Discount',
                    value:
                        '-${PosFormatters.inr(controller.discountAmount, showDecimals: true)}',
                    valueColor: PosColors.amber,
                  ),
                ],
                const SizedBox(height: PosSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text(
                      'GRAND TOTAL',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: PosColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      PosFormatters.inr(
                        controller.cartGrandTotal,
                        showDecimals: true,
                      ),
                      style: PosTypography.totalHero.copyWith(fontSize: 26),
                    ),
                  ],
                ),
                const SizedBox(height: PosSpacing.md),

                // Primary Checkout CTAs
                FilledButton.icon(
                  onPressed: hasItems && !busy
                      ? () => onCheckout(generatePdf: true)
                      : null,
                  icon: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: PosColors.textOnAccent,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Complete Sale & Download PDF'),
                ),
                const SizedBox(height: PosSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: hasItems && !busy
                            ? () => onCheckout(generatePdf: false)
                            : null,
                        icon: const Icon(Icons.check_circle_outline, size: 16),
                        label: const Text('Complete Sale Only'),
                      ),
                    ),
                    const SizedBox(width: PosSpacing.sm),
                    const KeyHintChip('Ctrl+Enter'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({
    required this.item,
    required this.onDecrement,
    required this.onIncrement,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onDecrement;
  final VoidCallback? onIncrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final atMax = onIncrement == null;
    return Container(
      padding: const EdgeInsets.all(PosSpacing.sm + 2),
      decoration: PosDecorations.elevatedPanel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.sku.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: PosColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.sku.skuCode} • ${PosFormatters.inr(item.unitPrice, showDecimals: true)} + ${PosFormatters.percent(item.sku.taxRatePercent, decimals: 0)} tax',
                      style: PosTypography.code.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove item',
                visualDensity: VisualDensity.compact,
                onPressed: onRemove,
                style: IconButton.styleFrom(
                  foregroundColor: PosColors.crimson,
                  hoverColor: PosColors.crimsonTint,
                ),
                icon: const Icon(Icons.close, size: 16),
              ),
            ],
          ),
          const SizedBox(height: PosSpacing.sm),
          Row(
            children: [
              _QtyStepper(
                quantity: item.quantity,
                atMax: atMax,
                onDecrement: onDecrement,
                onIncrement: onIncrement,
              ),
              if (atMax) ...[
                const SizedBox(width: 6),
                Text(
                  'Max (${item.sku.stockQuantity})',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: PosColors.amber,
                  ),
                ),
              ],
              const Spacer(),
              Text(
                PosFormatters.inr(item.lineTotal, showDecimals: true),
                style: PosTypography.price.copyWith(
                  color: PosColors.emerald,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({
    required this.quantity,
    required this.atMax,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final bool atMax;
  final VoidCallback onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PosColors.bgObsidian,
        borderRadius: PosRadii.borderSm,
        border: Border.all(color: PosColors.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(icon: Icons.remove, onTap: onDecrement),
          Container(
            constraints: const BoxConstraints(minWidth: 34),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '$quantity',
              style: PosTypography.mono(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            onTap: onIncrement,
            disabled: atMax,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
    this.disabled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: PosRadii.borderSm,
      child: SizedBox(
        width: 28,
        height: 28,
        child: Icon(
          icon,
          size: 14,
          color: disabled ? PosColors.textMuted : PosColors.textPrimary,
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.valueColor = PosColors.textPrimary,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: PosColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: PosTypography.mono(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _EmptyCatalogState extends StatelessWidget {
  const _EmptyCatalogState({
    required this.hasFilter,
    required this.onReset,
  });

  final bool hasFilter;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 40,
            color: PosColors.textMuted,
          ),
          const SizedBox(height: PosSpacing.md),
          Text(
            hasFilter
                ? 'No SKUs match the current filter.'
                : 'Your catalog is empty. Add a SKU to start selling.',
            style: const TextStyle(
              fontSize: 14,
              color: PosColors.textSecondary,
            ),
          ),
          if (hasFilter) ...[
            const SizedBox(height: PosSpacing.md),
            OutlinedButton(
              onPressed: onReset,
              child: const Text('Reset Filters'),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyCartState extends StatelessWidget {
  const _EmptyCartState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PosSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: PosDecorations.elevatedPanel(),
              child: const Icon(
                Icons.qr_code_scanner,
                size: 26,
                color: PosColors.cyan,
              ),
            ),
            const SizedBox(height: PosSpacing.md),
            const Text(
              'Cart is empty',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: PosColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Scan a barcode or click any SKU tile to begin checkout.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: PosColors.textMuted,
              ),
            ),
            const SizedBox(height: PosSpacing.md),
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KeyHintChip('F2'),
                SizedBox(width: 4),
                Text(
                  'or',
                  style: TextStyle(fontSize: 11, color: PosColors.textMuted),
                ),
                SizedBox(width: 4),
                KeyHintChip('Ctrl+B'),
                SizedBox(width: 6),
                Text(
                  'to focus scanner',
                  style: TextStyle(
                    fontSize: 11,
                    color: PosColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
