// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pantry_pod_client/pantry_pod_client.dart';

import '../models/pantry_controller.dart';
import '../theme/pantry_theme.dart';
import 'telemetry_widgets.dart';

/// Aisle-grouped Smart Grocery List with quick-add bar and Completed restock flow.
class GroceryListView extends StatefulWidget {
  const GroceryListView({
    super.key,
    required this.controller,
    required this.items,
    required this.onNotify,
  });

  final PantryController controller;
  final List<GroceryItem> items;
  final ValueChanged<String> onNotify;

  @override
  State<GroceryListView> createState() => _GroceryListViewState();
}

class _GroceryListViewState extends State<GroceryListView> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  String _unit = 'pcs';
  String _aisle = 'Produce';

  final Set<String> _collapsedAisles = {};
  bool _completedCollapsed = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleQuickAdd() async {
    final name = _nameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (name.isEmpty || qty <= 0) {
      widget.onNotify('Enter an item name and positive quantity.');
      return;
    }
    await widget.controller.addGroceryItem(
      name: name,
      quantity: qty,
      unit: _unit,
      aisle: _aisle,
    );
    _nameCtrl.clear();
    _qtyCtrl.text = '1';
    widget.onNotify('Added $name to $_aisle.');
  }

  @override
  Widget build(BuildContext context) {
    final unchecked = widget.items.where((g) => !g.isChecked).toList();
    final checked = widget.items.where((g) => g.isChecked).toList();

    final grouped = <String, List<GroceryItem>>{};
    for (final aisle in PantryConstants.aisles) {
      final aisleItems = unchecked.where((g) => g.aisle == aisle).toList();
      if (aisleItems.isNotEmpty) {
        grouped[aisle] = aisleItems;
      }
    }
    // Include any unexpected custom aisle strings safely.
    for (final item in unchecked) {
      if (!PantryConstants.aisles.contains(item.aisle)) {
        grouped.putIfAbsent(item.aisle, () => []).add(item);
      }
    }

    return Column(
      children: [
        // Quick-add bar.
        Container(
          margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PantryColors.surface,
            borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
            border: Border.fromBorderSide(PantryColors.hairlineBorder),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 680;
              final nameField = TextField(
                controller: _nameCtrl,
                onSubmitted: (_) => _handleQuickAdd(),
                decoration: const InputDecoration(
                  hintText: 'Quick add item (e.g., Avocados, Olive Oil)...',
                  prefixIcon: Icon(
                    Icons.add_shopping_cart_outlined,
                    size: 16,
                    color: PantryColors.textMuted,
                  ),
                ),
              );
              final qtyField = SizedBox(
                width: 78,
                child: TextField(
                  controller: _qtyCtrl,
                  onSubmitted: (_) => _handleQuickAdd(),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: PantryTypography.mono(),
                  decoration: const InputDecoration(hintText: 'Qty'),
                ),
              );
              final unitField = SizedBox(
                width: 92,
                child: DropdownButtonFormField<String>(
                  initialValue: _unit,
                  isExpanded: true,
                  dropdownColor: PantryColors.surfaceElevated,
                  style: PantryTypography.mono(fontSize: 12.5),
                  decoration: const InputDecoration(),
                  items: PantryConstants.units
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _unit = v);
                  },
                ),
              );
              final aisleField = SizedBox(
                width: 126,
                child: DropdownButtonFormField<String>(
                  initialValue: _aisle,
                  isExpanded: true,
                  dropdownColor: PantryColors.surfaceElevated,
                  decoration: const InputDecoration(),
                  items: PantryConstants.aisles
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _aisle = v);
                  },
                ),
              );
              final addBtn = FilledButton.icon(
                onPressed: _handleQuickAdd,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add'),
              );

              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    nameField,
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [qtyField, unitField, aisleField, addBtn],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: nameField),
                  const SizedBox(width: 8),
                  qtyField,
                  const SizedBox(width: 8),
                  unitField,
                  const SizedBox(width: 8),
                  aisleField,
                  const SizedBox(width: 10),
                  addBtn,
                ],
              );
            },
          ),
        ),

        // Action summary strip for checked items.
        if (checked.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: PantryColors.emeraldContainer,
                borderRadius: BorderRadius.circular(PantryTheme.radiusSm),
                border: Border.all(
                  color: PantryColors.emerald.withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: PantryColors.emerald,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${checked.length} checked item${checked.length == 1 ? '' : 's'} ready to restock',
                      style: PantryTypography.mono(
                        fontSize: 12,
                        color: PantryColors.emerald,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () async {
                      final moved = await widget.controller
                          .moveCheckedToPantry();
                      widget.onNotify(
                        'Restocked $moved item${moved == 1 ? '' : 's'} into Pantry Inventory.',
                      );
                    },
                    icon: const Icon(Icons.move_to_inbox_outlined, size: 16),
                    label: const Text('Move Checked to Pantry'),
                  ),
                ],
              ),
            ),
          ),

        // Scrollable aisle groups + Completed section.
        Expanded(
          child: widget.items.isEmpty
              ? EmptyStatePanel(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Your grocery list is clear',
                  subtitle:
                      'Add items manually above or click "Add Missing" inside any recipe inspector.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  children: [
                    for (final entry in grouped.entries)
                      _buildAisleSection(entry.key, entry.value),
                    if (checked.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildCompletedSection(checked),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildAisleSection(String aisle, List<GroceryItem> aisleItems) {
    final collapsed = _collapsedAisles.contains(aisle);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: PantryColors.surface,
        borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
        border: Border.fromBorderSide(PantryColors.hairlineBorder),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(PantryTheme.radiusMd),
              bottom: collapsed
                  ? const Radius.circular(PantryTheme.radiusMd)
                  : Radius.zero,
            ),
            onTap: () {
              setState(() {
                if (collapsed) {
                  _collapsedAisles.remove(aisle);
                } else {
                  _collapsedAisles.add(aisle);
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: PantryColors.surfaceElevated,
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(PantryTheme.radiusMd),
                  bottom: collapsed
                      ? const Radius.circular(PantryTheme.radiusMd)
                      : Radius.zero,
                ),
                border: collapsed
                    ? null
                    : const Border(bottom: PantryColors.hairlineBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    collapsed ? Icons.chevron_right : Icons.keyboard_arrow_down,
                    size: 18,
                    color: PantryColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    aisle.toUpperCase(),
                    style: PantryTypography.badge(
                      color: PantryColors.cyan,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TelemetryBadge(
                    label: '${aisleItems.length}',
                    foreground: PantryColors.textSecondary,
                    background: PantryColors.canvas,
                    borderColor: PantryColors.border,
                  ),
                ],
              ),
            ),
          ),
          if (!collapsed)
            for (var i = 0; i < aisleItems.length; i++)
              _GroceryItemRow(
                item: aisleItems[i],
                isLast: i == aisleItems.length - 1,
                onToggle: () {
                  final id = aisleItems[i].id;
                  if (id != null) widget.controller.toggleGroceryChecked(id);
                },
                onDelete: () {
                  final id = aisleItems[i].id;
                  if (id != null) widget.controller.deleteGroceryItem(id);
                },
              ),
        ],
      ),
    );
  }

  Widget _buildCompletedSection(List<GroceryItem> checked) {
    return Container(
      decoration: BoxDecoration(
        color: PantryColors.surface.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
        border: Border.fromBorderSide(PantryColors.hairlineBorder),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () =>
                setState(() => _completedCollapsed = !_completedCollapsed),
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(PantryTheme.radiusMd),
              bottom: _completedCollapsed
                  ? const Radius.circular(PantryTheme.radiusMd)
                  : Radius.zero,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: PantryColors.canvas,
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(PantryTheme.radiusMd),
                  bottom: _completedCollapsed
                      ? const Radius.circular(PantryTheme.radiusMd)
                      : Radius.zero,
                ),
                border: _completedCollapsed
                    ? null
                    : const Border(bottom: PantryColors.hairlineBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    _completedCollapsed
                        ? Icons.chevron_right
                        : Icons.keyboard_arrow_down,
                    size: 18,
                    color: PantryColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'COMPLETED',
                    style: PantryTypography.badge(
                      color: PantryColors.emerald,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TelemetryBadge(
                    label: '${checked.length}',
                    foreground: PantryColors.emerald,
                    background: PantryColors.emeraldContainer,
                  ),
                ],
              ),
            ),
          ),
          if (!_completedCollapsed)
            for (var i = 0; i < checked.length; i++)
              _GroceryItemRow(
                item: checked[i],
                isLast: i == checked.length - 1,
                onToggle: () {
                  final id = checked[i].id;
                  if (id != null) widget.controller.toggleGroceryChecked(id);
                },
                onDelete: () {
                  final id = checked[i].id;
                  if (id != null) widget.controller.deleteGroceryItem(id);
                },
              ),
        ],
      ),
    );
  }
}

class _GroceryItemRow extends StatelessWidget {
  const _GroceryItemRow({
    required this.item,
    required this.isLast,
    required this.onToggle,
    required this.onDelete,
  });

  final GroceryItem item;
  final bool isLast;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final qtyText = PantryConstants.formatQtyWithUnit(item.quantity, item.unit);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: PantryColors.hairlineBorder),
      ),
      child: Row(
        children: [
          Checkbox(
            value: item.isChecked,
            onChanged: (_) => onToggle(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 14,
                    color: item.isChecked
                        ? PantryColors.textMuted
                        : PantryColors.textPrimary,
                    decoration: item.isChecked
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: PantryColors.textMuted,
                  ),
                ),
                if (item.sourceRecipeId != null)
                  Text(
                    'FROM RECIPE',
                    style: PantryTypography.badge(
                      fontSize: 9.5,
                      color: PantryColors.cyan.withValues(alpha: 0.8),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: PantryColors.canvas,
              borderRadius: BorderRadius.circular(5),
              border: Border.fromBorderSide(PantryColors.hairlineBorder),
            ),
            child: Text(
              qtyText,
              style: PantryTypography.mono(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: item.isChecked
                    ? PantryColors.textMuted
                    : PantryColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TelemetryIconButton(
            icon: Icons.close,
            tooltip: 'Remove item',
            size: 28,
            color: PantryColors.textMuted,
            backgroundColor: Colors.transparent,
            borderColor: Colors.transparent,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
