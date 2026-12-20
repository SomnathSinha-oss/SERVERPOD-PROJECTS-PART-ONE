// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pantry_pod_client/pantry_pod_client.dart';

import '../models/pantry_controller.dart';
import '../theme/pantry_theme.dart';
import 'recipe_modals.dart';
import 'telemetry_widgets.dart';

/// Filterable Pantry Inventory with inline +/- adjusters, threshold bars, and expiry alerts.
class PantryInventoryView extends StatefulWidget {
  const PantryInventoryView({
    super.key,
    required this.controller,
    required this.items,
    required this.onNotify,
  });

  final PantryController controller;
  final List<PantryItem> items;
  final ValueChanged<String> onNotify;

  @override
  State<PantryInventoryView> createState() => _PantryInventoryViewState();
}

class _PantryInventoryViewState extends State<PantryInventoryView> {
  PantryStockFilter _statusFilter = PantryStockFilter.all;
  String? _aisleFilter;

  double _stepForUnit(String unit) => switch (unit) {
    'g' || 'ml' => 50,
    'kg' || 'l' => 0.25,
    _ => 1,
  };

  @override
  Widget build(BuildContext context) {
    final filtered = widget.items.where((item) {
      if (_aisleFilter != null && item.aisle != _aisleFilter) return false;
      return switch (_statusFilter) {
        PantryStockFilter.all => true,
        PantryStockFilter.lowStock => PantryConstants.isLowStock(item),
        PantryStockFilter.expiringSoon => PantryConstants.isExpiringSoon(item),
      };
    }).toList();

    final lowCount = widget.items.where(PantryConstants.isLowStock).length;
    final expCount = widget.items.where(PantryConstants.isExpiringSoon).length;

    return Column(
      children: [
        // Filter toolbar.
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          decoration: const BoxDecoration(
            border: Border(bottom: PantryColors.hairlineBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusChip(
                    label: 'ALL (${widget.items.length})',
                    active: _statusFilter == PantryStockFilter.all,
                    color: PantryColors.cyan,
                    container: PantryColors.cyanContainer,
                    onTap: () =>
                        setState(() => _statusFilter = PantryStockFilter.all),
                  ),
                  _StatusChip(
                    label: 'LOW STOCK ($lowCount)',
                    active: _statusFilter == PantryStockFilter.lowStock,
                    color: PantryColors.amber,
                    container: PantryColors.amberContainer,
                    onTap: () => setState(
                      () => _statusFilter = PantryStockFilter.lowStock,
                    ),
                  ),
                  _StatusChip(
                    label: 'EXPIRING SOON ($expCount)',
                    active: _statusFilter == PantryStockFilter.expiringSoon,
                    color: PantryColors.crimson,
                    container: PantryColors.crimsonContainer,
                    onTap: () => setState(
                      () => _statusFilter = PantryStockFilter.expiringSoon,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => showAddPantryItemModal(
                      context,
                      controller: widget.controller,
                    ),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Pantry Item'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _AisleFilterPill(
                      label: 'All Aisles',
                      active: _aisleFilter == null,
                      onTap: () => setState(() => _aisleFilter = null),
                    ),
                    for (final aisle in PantryConstants.aisles) ...[
                      const SizedBox(width: 6),
                      _AisleFilterPill(
                        label: aisle,
                        active: _aisleFilter == aisle,
                        onTap: () => setState(
                          () => _aisleFilter = _aisleFilter == aisle
                              ? null
                              : aisle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        // Inventory list.
        Expanded(
          child: filtered.isEmpty
              ? EmptyStatePanel(
                  icon: Icons.inventory_2_outlined,
                  title: 'No pantry items match',
                  subtitle:
                      'Clear your stock status or aisle filter, or add a new item to your pantry.',
                  actionLabel: 'Add Pantry Item',
                  onAction: () => showAddPantryItemModal(
                    context,
                    controller: widget.controller,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final step = _stepForUnit(item.unit);
                    return _PantryItemRowCard(
                      item: item,
                      step: step,
                      onDecrement: () {
                        if (item.id != null) {
                          widget.controller.adjustPantryQuantity(
                            item.id!,
                            -step,
                          );
                        }
                      },
                      onIncrement: () {
                        if (item.id != null) {
                          widget.controller.adjustPantryQuantity(
                            item.id!,
                            step,
                          );
                        }
                      },
                      onEdit: () => showAddPantryItemModal(
                        context,
                        controller: widget.controller,
                        existingItem: item,
                      ),
                      onDelete: () {
                        if (item.id != null) {
                          widget.controller.deletePantryItem(item.id!);
                          widget.onNotify('Removed ${item.name} from pantry.');
                        }
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.active,
    required this.color,
    required this.container,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color color;
  final Color container;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? container : PantryColors.surfaceElevated,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: active ? color : PantryColors.border,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: PantryTypography.badge(
              color: active ? color : PantryColors.textSecondary,
              fontSize: 10.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _AisleFilterPill extends StatelessWidget {
  const _AisleFilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? PantryColors.cyanContainer : PantryColors.surface,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: active ? PantryColors.cyan : PantryColors.border,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: PantryTypography.mono(
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? PantryColors.cyan : PantryColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PantryItemRowCard extends StatelessWidget {
  const _PantryItemRowCard({
    required this.item,
    required this.step,
    required this.onDecrement,
    required this.onIncrement,
    required this.onEdit,
    required this.onDelete,
  });

  final PantryItem item;
  final double step;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final outOfStock = item.quantity <= 0;
    final lowStock = !outOfStock && PantryConstants.isLowStock(item);
    final expired = PantryConstants.isExpired(item);
    final expiringSoon = !expired && PantryConstants.isExpiringSoon(item);

    final (statusLabel, statusColor, statusBg) = outOfStock
        ? ('OUT', PantryColors.crimson, PantryColors.crimsonContainer)
        : lowStock
        ? ('LOW', PantryColors.amber, PantryColors.amberContainer)
        : ('OK', PantryColors.emerald, PantryColors.emeraldContainer);

    final thresholdRatio = outOfStock
        ? 0.0
        : item.lowStockThreshold <= 0
        ? 1.0
        : (item.quantity / (item.lowStockThreshold * 2)).clamp(0.0, 1.0);

    return TelemetryCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onEdit,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 600;

          final identity = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TelemetryBadge(
                label: statusLabel,
                foreground: statusColor,
                background: statusBg,
                dotColor: statusColor,
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          item.aisle.toUpperCase(),
                          style: PantryTypography.badge(
                            fontSize: 9.5,
                            color: PantryColors.textMuted,
                          ),
                        ),
                        Text(
                          'min ${PantryConstants.formatQtyWithUnit(item.lowStockThreshold, item.unit)}',
                          style: PantryTypography.mono(
                            fontSize: 10.5,
                            color: lowStock || outOfStock
                                ? PantryColors.amber
                                : PantryColors.textMuted,
                          ),
                        ),
                        if (item.expiresAt != null)
                          TelemetryBadge(
                            label: PantryConstants.formatExpiryLabel(
                              item.expiresAt!,
                            ),
                            foreground: expired
                                ? PantryColors.crimson
                                : expiringSoon
                                ? PantryColors.amber
                                : PantryColors.textSecondary,
                            background: expired
                                ? PantryColors.crimsonContainer
                                : expiringSoon
                                ? PantryColors.amberContainer
                                : PantryColors.canvas,
                            borderColor: expired
                                ? PantryColors.crimson.withValues(alpha: 0.4)
                                : expiringSoon
                                ? PantryColors.amber.withValues(alpha: 0.4)
                                : PantryColors.border,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );

          final controls = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Compact threshold meter.
              SizedBox(
                width: 60,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: SizedBox(
                    height: 5,
                    child: LinearProgressIndicator(
                      value: thresholdRatio,
                      backgroundColor: PantryColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              TelemetryIconButton(
                icon: Icons.remove,
                tooltip: '-${PantryConstants.formatQty(step)} ${item.unit}',
                size: 30,
                onPressed: item.quantity <= 0 ? null : onDecrement,
              ),
              SizedBox(
                width: 92,
                child: Text(
                  PantryConstants.formatQtyWithUnit(item.quantity, item.unit),
                  textAlign: TextAlign.center,
                  style: PantryTypography.mono(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
              TelemetryIconButton(
                icon: Icons.add,
                tooltip: '+${PantryConstants.formatQty(step)} ${item.unit}',
                size: 30,
                color: PantryColors.emerald,
                borderColor: PantryColors.emerald.withValues(alpha: 0.35),
                backgroundColor: PantryColors.emeraldContainer,
                onPressed: onIncrement,
              ),
              const SizedBox(width: 8),
              TelemetryIconButton(
                icon: Icons.delete_outline,
                tooltip: 'Delete item',
                size: 30,
                color: PantryColors.textMuted,
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
                onPressed: onDelete,
              ),
            ],
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                identity,
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerRight, child: controls),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: identity),
              const SizedBox(width: 12),
              controls,
            ],
          );
        },
      ),
    );
  }
}
