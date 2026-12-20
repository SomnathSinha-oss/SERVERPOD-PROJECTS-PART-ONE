// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos_pod_client/pos_pod_client.dart';

import '../controllers/pos_controller.dart';
import '../theme/pos_theme.dart';
import 'pos_badges.dart';

/// Opens the compact modal for creating a new SKU or editing an existing one.
Future<SkuDraft?> showSkuFormDialog(
  BuildContext context, {
  ProductSku? existingSku,
}) {
  return showDialog<SkuDraft>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    builder: (context) => _SkuFormDialog(existingSku: existingSku),
  );
}

/// Opens the compact modal for logging a `StockAdjustment` (`restock`/`audit`).
Future<RestockRequest?> showRestockDialog(
  BuildContext context, {
  required ProductSku sku,
}) {
  return showDialog<RestockRequest>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    builder: (context) => _RestockDialog(sku: sku),
  );
}

class _EscapeDismissWrapper extends StatelessWidget {
  const _EscapeDismissWrapper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              Navigator.of(context).maybePop();
              return null;
            },
          ),
        },
        child: Focus(autofocus: false, child: child),
      ),
    );
  }
}

class _SkuFormDialog extends StatefulWidget {
  const _SkuFormDialog({this.existingSku});

  final ProductSku? existingSku;

  @override
  State<_SkuFormDialog> createState() => _SkuFormDialogState();
}

class _SkuFormDialogState extends State<_SkuFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _skuCodeCtrl;
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _unitPriceCtrl;
  late final TextEditingController _costPriceCtrl;
  late final TextEditingController _taxCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _thresholdCtrl;

  late String _category;
  late bool _isActive;

  bool get _isEditing => widget.existingSku != null;

  @override
  void initState() {
    super.initState();
    final sku = widget.existingSku;
    _skuCodeCtrl = TextEditingController(text: sku?.skuCode ?? '');
    _barcodeCtrl = TextEditingController(text: sku?.barcode ?? '');
    _nameCtrl = TextEditingController(text: sku?.name ?? '');
    _unitPriceCtrl = TextEditingController(
      text: sku != null ? sku.unitPrice.toStringAsFixed(2) : '',
    );
    _costPriceCtrl = TextEditingController(
      text: sku != null ? sku.costPrice.toStringAsFixed(2) : '',
    );
    _taxCtrl = TextEditingController(
      text: (sku?.taxRatePercent ?? 18.0).toStringAsFixed(1),
    );
    _stockCtrl = TextEditingController(
      text: (sku?.stockQuantity ?? 0).toString(),
    );
    _thresholdCtrl = TextEditingController(
      text: (sku?.lowStockThreshold ?? 5).toString(),
    );
    _category = PosCategories.values.contains(sku?.category)
        ? sku!.category
        : PosCategories.values.first;
    _isActive = sku?.isActive ?? true;
  }

  @override
  void dispose() {
    _skuCodeCtrl.dispose();
    _barcodeCtrl.dispose();
    _nameCtrl.dispose();
    _unitPriceCtrl.dispose();
    _costPriceCtrl.dispose();
    _taxCtrl.dispose();
    _stockCtrl.dispose();
    _thresholdCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final draft = SkuDraft(
      existingId: widget.existingSku?.id,
      skuCode: _skuCodeCtrl.text.trim().toUpperCase(),
      barcode: _barcodeCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      category: _category,
      unitPrice: double.parse(_unitPriceCtrl.text.trim()),
      costPrice: double.parse(_costPriceCtrl.text.trim()),
      taxRatePercent: double.parse(_taxCtrl.text.trim()),
      stockQuantity: int.parse(_stockCtrl.text.trim()),
      lowStockThreshold: int.parse(_thresholdCtrl.text.trim()),
      isActive: _isActive,
    );
    Navigator.of(context).pop(draft);
  }

  double get _previewMargin {
    final unit = double.tryParse(_unitPriceCtrl.text.trim()) ?? 0;
    final cost = double.tryParse(_costPriceCtrl.text.trim()) ?? 0;
    return PosFormatters.marginPercent(unit, cost);
  }

  @override
  Widget build(BuildContext context) {
    final margin = _previewMargin;
    final marginColor = margin >= 20
        ? PosColors.emerald
        : (margin >= 5 ? PosColors.amber : PosColors.crimson);

    return _EscapeDismissWrapper(
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(PosSpacing.xl),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: PosDecorations.statusPill(
                            _isEditing ? PosColors.cyan : PosColors.emerald,
                          ),
                          child: Icon(
                            _isEditing ? Icons.edit_outlined : Icons.add_box,
                            size: 18,
                            color: _isEditing
                                ? PosColors.cyan
                                : PosColors.emerald,
                          ),
                        ),
                        const SizedBox(width: PosSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isEditing ? 'Edit SKU' : 'New Product SKU',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                              Text(
                                _isEditing
                                    ? 'Update pricing, barcode, or low-stock threshold.'
                                    : 'Add a tracked item to your local-first catalog.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const KeyHintChip('Esc'),
                        const SizedBox(width: PosSpacing.xs),
                        IconButton(
                          tooltip: 'Close (Esc)',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: PosSpacing.lg),
                    const Divider(),
                    const SizedBox(height: PosSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _LabeledField(
                            label: 'SKU Code *',
                            child: TextFormField(
                              controller: _skuCodeCtrl,
                              autofocus: !_isEditing,
                              textCapitalization: TextCapitalization.characters,
                              style: PosTypography.mono(fontSize: 13),
                              decoration: const InputDecoration(
                                hintText: 'EL-1042',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: PosSpacing.md),
                        Expanded(
                          child: _LabeledField(
                            label: 'Barcode *',
                            child: TextFormField(
                              controller: _barcodeCtrl,
                              style: PosTypography.mono(fontSize: 13),
                              decoration: const InputDecoration(
                                hintText: '8901234567890',
                                prefixIcon: Icon(
                                  Icons.qr_code_scanner,
                                  size: 16,
                                ),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PosSpacing.md),
                    _LabeledField(
                      label: 'Product Name *',
                      child: TextFormField(
                        controller: _nameCtrl,
                        autofocus: _isEditing,
                        decoration: const InputDecoration(
                          hintText: 'USB-C Fast Charging Cable 1m',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(height: PosSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: _LabeledField(
                            label: 'Category',
                            child: DropdownButtonFormField<String>(
                              initialValue: _category,
                              dropdownColor: PosColors.surfaceElevated,
                              items: PosCategories.values
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _category = v);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: PosSpacing.md),
                        Expanded(
                          flex: 2,
                          child: _LabeledField(
                            label: 'GST / Tax %',
                            child: TextFormField(
                              controller: _taxCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: PosTypography.mono(fontSize: 13),
                              decoration: const InputDecoration(
                                suffixText: '%',
                              ),
                              validator: _validateNonNegativeDouble,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PosSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _LabeledField(
                            label: 'Cost Price (₹) *',
                            child: TextFormField(
                              controller: _costPriceCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: PosTypography.mono(fontSize: 13),
                              decoration: const InputDecoration(
                                prefixText: '₹ ',
                              ),
                              onChanged: (_) => setState(() {}),
                              validator: _validateNonNegativeDouble,
                            ),
                          ),
                        ),
                        const SizedBox(width: PosSpacing.md),
                        Expanded(
                          child: _LabeledField(
                            label: 'Unit Price (₹) *',
                            child: TextFormField(
                              controller: _unitPriceCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: PosTypography.mono(
                                fontSize: 13,
                                color: PosColors.emerald,
                              ),
                              decoration: const InputDecoration(
                                prefixText: '₹ ',
                              ),
                              onChanged: (_) => setState(() {}),
                              validator: _validatePositiveDouble,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PosSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PosSpacing.md,
                        vertical: PosSpacing.sm,
                      ),
                      decoration: PosDecorations.elevatedPanel(
                        borderColor: marginColor.withValues(alpha: 0.35),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.analytics_outlined,
                            size: 14,
                            color: marginColor,
                          ),
                          const SizedBox(width: PosSpacing.sm),
                          const Text(
                            'Estimated Margin',
                            style: TextStyle(
                              fontSize: 12,
                              color: PosColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            PosFormatters.percent(margin),
                            style: PosTypography.mono(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: marginColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PosSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _LabeledField(
                            label: _isEditing
                                ? 'Current Stock'
                                : 'Opening Stock *',
                            child: TextFormField(
                              controller: _stockCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: PosTypography.mono(fontSize: 13),
                              validator: _validateNonNegativeInt,
                            ),
                          ),
                        ),
                        const SizedBox(width: PosSpacing.md),
                        Expanded(
                          child: _LabeledField(
                            label: 'Low-Stock Threshold *',
                            child: TextFormField(
                              controller: _thresholdCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: PosTypography.mono(fontSize: 13),
                              validator: _validateNonNegativeInt,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PosSpacing.md),
                    Row(
                      children: [
                        Switch(
                          value: _isActive,
                          onChanged: (v) => setState(() => _isActive = v),
                        ),
                        const SizedBox(width: PosSpacing.sm),
                        const Text(
                          'Active in POS catalog',
                          style: TextStyle(
                            fontSize: 13,
                            color: PosColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PosSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: PosSpacing.sm),
                        FilledButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.check, size: 17),
                          label: Text(_isEditing ? 'Save Changes' : 'Add SKU'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestockDialog extends StatefulWidget {
  const _RestockDialog({required this.sku});

  final ProductSku sku;

  @override
  State<_RestockDialog> createState() => _RestockDialogState();
}

class _RestockDialogState extends State<_RestockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController(text: '10');
  final _noteCtrl = TextEditingController();
  String _reason = 'restock';

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  int get _parsedDelta => int.tryParse(_qtyCtrl.text.trim()) ?? 0;

  int get _projectedStock => widget.sku.stockQuantity + _parsedDelta;

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final delta = int.parse(_qtyCtrl.text.trim());
    Navigator.of(context).pop(
      RestockRequest(
        sku: widget.sku,
        delta: delta,
        reason: _reason,
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projected = _projectedStock;
    final projectedColor = PosColors.stockStatus(
      projected,
      widget.sku.lowStockThreshold,
    );

    return _EscapeDismissWrapper(
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(PosSpacing.xl),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: PosDecorations.statusPill(PosColors.amber),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          size: 18,
                          color: PosColors.amber,
                        ),
                      ),
                      const SizedBox(width: PosSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Adjust Stock',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            Text(
                              '${widget.sku.skuCode} • ${widget.sku.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PosTypography.code.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const KeyHintChip('Esc'),
                    ],
                  ),
                  const SizedBox(height: PosSpacing.lg),
                  const Divider(),
                  const SizedBox(height: PosSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _ReasonChip(
                          label: 'Restock (+)',
                          icon: Icons.add_circle_outline,
                          selected: _reason == 'restock',
                          accent: PosColors.emerald,
                          onTap: () => setState(() => _reason = 'restock'),
                        ),
                      ),
                      const SizedBox(width: PosSpacing.sm),
                      Expanded(
                        child: _ReasonChip(
                          label: 'Audit (+/-)',
                          icon: Icons.fact_check_outlined,
                          selected: _reason == 'audit',
                          accent: PosColors.cyan,
                          onTap: () => setState(() => _reason = 'audit'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: PosSpacing.md),
                  _LabeledField(
                    label: _reason == 'restock'
                        ? 'Quantity to Add *'
                        : 'Adjustment Delta (+/-) *',
                    child: TextFormField(
                      controller: _qtyCtrl,
                      autofocus: true,
                      keyboardType: TextInputType.numberWithOptions(
                        signed: _reason == 'audit',
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          _reason == 'audit'
                              ? RegExp(r'^-?\d*$')
                              : RegExp(r'^\d*$'),
                        ),
                      ],
                      style: PosTypography.mono(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final n = int.tryParse(v?.trim() ?? '');
                        if (n == null || n == 0) {
                          return 'Enter a non-zero quantity';
                        }
                        if (_reason == 'restock' && n < 0) {
                          return 'Use Audit for negative adjustments';
                        }
                        if (widget.sku.stockQuantity + n < 0) {
                          return 'Stock cannot go below 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: PosSpacing.md),
                  Row(
                    children: [
                      for (final preset in const <int>[5, 10, 25, 50])
                        Padding(
                          padding: const EdgeInsets.only(right: PosSpacing.xs),
                          child: ActionChip(
                            label: Text(
                              '+$preset',
                              style: PosTypography.mono(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              _qtyCtrl.text = preset.toString();
                              setState(() {});
                            },
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: PosSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PosSpacing.md,
                      vertical: PosSpacing.sm,
                    ),
                    decoration: PosDecorations.elevatedPanel(
                      borderColor: projectedColor.withValues(alpha: 0.35),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '${widget.sku.stockQuantity}',
                          style: PosTypography.mono(
                            fontSize: 14,
                            color: PosColors.textSecondary,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.arrow_forward,
                            size: 14,
                            color: PosColors.textMuted,
                          ),
                        ),
                        Text(
                          '$projected units',
                          style: PosTypography.mono(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: projectedColor,
                          ),
                        ),
                        const Spacer(),
                        StockStatusBadge(
                          quantity: projected,
                          lowStockThreshold: widget.sku.lowStockThreshold,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PosSpacing.md),
                  _LabeledField(
                    label: 'Note (Optional)',
                    child: TextFormField(
                      controller: _noteCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Supplier delivery #PO-209 or shelf count...',
                      ),
                    ),
                  ),
                  const SizedBox(height: PosSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: PosSpacing.sm),
                      FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check, size: 17),
                        label: const Text('Log Adjustment'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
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
          vertical: PosSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.14)
              : PosColors.surfaceElevated,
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
              size: 16,
              color: selected ? accent : PosColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? accent : PosColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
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
        const SizedBox(height: 5),
        child,
      ],
    );
  }
}

String? _validateNonNegativeDouble(String? v) {
  final n = double.tryParse(v?.trim() ?? '');
  if (n == null || n < 0) return 'Enter >= 0';
  return null;
}

String? _validatePositiveDouble(String? v) {
  final n = double.tryParse(v?.trim() ?? '');
  if (n == null || n <= 0) return 'Enter > 0';
  return null;
}

String? _validateNonNegativeInt(String? v) {
  final n = int.tryParse(v?.trim() ?? '');
  if (n == null || n < 0) return 'Enter >= 0';
  return null;
}
