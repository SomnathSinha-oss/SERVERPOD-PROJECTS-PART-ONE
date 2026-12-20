import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/rack_controller.dart';
import '../models/rack_models.dart';
import '../theme/rack_theme.dart';
import 'rack_common.dart';

enum _OverviewMode { cards, table }

/// Rack Overview view displaying lab nodes as responsive cards or a dense table.
class RackOverviewView extends StatefulWidget {
  const RackOverviewView({super.key, required this.controller});

  final RackController controller;

  @override
  State<RackOverviewView> createState() => _RackOverviewViewState();
}

class _RackOverviewViewState extends State<RackOverviewView> {
  _OverviewMode _mode = _OverviewMode.cards;

  @override
  Widget build(BuildContext context) {
    final nodes = widget.controller.filteredNodes;
    final collisions = widget.controller.portCollisions;
    final collidingNodeIds = {for (final c in collisions) c.nodeId};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeaderBar(nodes.length),
        const SizedBox(height: 14),
        Expanded(
          child: nodes.isEmpty
              ? EmptyStatePanel(
                  icon: Icons.dns_outlined,
                  title: 'No matching nodes',
                  subtitle:
                      'Adjust your search query or status filter, or register a new node.',
                  action: OutlinedButton(
                    onPressed: () {
                      widget.controller.setSearchQuery('');
                      widget.controller.setStatusFilter(null);
                    },
                    child: const Text('Clear Filters'),
                  ),
                )
              : _mode == _OverviewMode.cards
              ? _buildCardsGrid(nodes, collidingNodeIds)
              : _buildDenseTable(nodes, collidingNodeIds),
        ),
      ],
    );
  }

  Widget _buildHeaderBar(int count) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Rack Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: RackColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$count node${count == 1 ? '' : 's'} visible • Click any node to open the Inspector Drawer',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: RackColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: RackColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: RackColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModeToggleChip(
                icon: Icons.grid_view_rounded,
                label: 'Cards',
                selected: _mode == _OverviewMode.cards,
                onTap: () => setState(() => _mode = _OverviewMode.cards),
              ),
              const SizedBox(width: 2),
              _ModeToggleChip(
                icon: Icons.table_rows_rounded,
                label: 'Table',
                selected: _mode == _OverviewMode.table,
                onTap: () => setState(() => _mode = _OverviewMode.table),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCardsGrid(List<LabNode> nodes, Set<String> collidingNodeIds) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1120
            ? 3
            : width >= 660
            ? 2
            : 1;
        const spacing = 14.0;
        final cardWidth = math.max(
          120.0,
          (width - spacing * (columns - 1)) / columns,
        );

        return SingleChildScrollView(
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final node in nodes)
                SizedBox(
                  width: cardWidth,
                  child: _NodeCard(
                    node: node,
                    activeContainers: widget.controller
                        .activeContainerCountForNode(node.id),
                    hasCollision: collidingNodeIds.contains(node.id),
                    selected: widget.controller.selectedNodeId == node.id,
                    onTap: () => widget.controller.selectNode(node.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDenseTable(List<LabNode> nodes, Set<String> collidingNodeIds) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minTableWidth = constraints.maxWidth < 920
            ? 920.0
            : constraints.maxWidth;
        return Container(
          decoration: BoxDecoration(
            color: RackColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: RackColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: minTableWidth,
              height: constraints.maxHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    color: RackColors.surfaceElevated,
                    child: const Row(
                      children: [
                        _HeaderCell('ASSET', flex: 2),
                        _HeaderCell('HOSTNAME / TYPE', flex: 4),
                        _HeaderCell('IP ADDRESS', flex: 3),
                        _HeaderCell('OS', flex: 3),
                        _HeaderCell('HARDWARE SPECS', flex: 5),
                        _HeaderCell('DOCKER', flex: 2),
                        _HeaderCell('STATUS', flex: 2),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      itemCount: nodes.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final node = nodes[index];
                        final selected =
                            widget.controller.selectedNodeId == node.id;
                        final activeContainers = widget.controller
                            .activeContainerCountForNode(node.id);
                        final hasCollision = collidingNodeIds.contains(node.id);
                        return InkWell(
                          onTap: () => widget.controller.selectNode(node.id),
                          child: Container(
                            color: selected
                                ? RackColors.accentCyan.withValues(alpha: 0.09)
                                : Colors.transparent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    node.assetCode,
                                    style: RackTheme.mono(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: RackColors.accentCyan,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 4,
                                  child: Row(
                                    children: [
                                      NodeTypeBadge(
                                        type: node.nodeType,
                                        size: 28,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              node.hostname,
                                              overflow: TextOverflow.ellipsis,
                                              style: RackTheme.mono(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              node.nodeType.label,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: RackColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    node.ipAddress,
                                    style: RackTheme.mono(fontSize: 12.5),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    node.osName,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: RackColors.textSecondary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 5,
                                  child: Text(
                                    '${node.cpuSpecs} • ${node.ramGb} GB • ${formatStorageCapacity(node.storageGb)} • ${node.powerWatts} W',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: RackColors.textSecondary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '$activeContainers active',
                                          overflow: TextOverflow.ellipsis,
                                          style: RackTheme.mono(
                                            fontSize: 12,
                                            color: RackColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (hasCollision) ...[
                                        const SizedBox(width: 4),
                                        const Tooltip(
                                          message: 'Docker port collision',
                                          child: Icon(
                                            Icons.warning_amber_rounded,
                                            size: 15,
                                            color: RackColors.neonCrimson,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: StatusPill(
                                      label: node.status.label,
                                      color: nodeStatusColor(node.status),
                                      compact: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NodeCard extends StatelessWidget {
  const _NodeCard({
    required this.node,
    required this.activeContainers,
    required this.hasCollision,
    required this.selected,
    required this.onTap,
  });

  final LabNode node;
  final int activeContainers;
  final bool hasCollision;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = nodeStatusColor(node.status);
    return Material(
      color: selected ? RackColors.surfaceElevated : RackColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: RackColors.surfaceHover.withValues(alpha: 0.55),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? RackColors.accentCyan
                  : hasCollision
                  ? RackColors.neonCrimson.withValues(alpha: 0.65)
                  : RackColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  NodeTypeBadge(type: node.nodeType, size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              node.assetCode,
                              style: RackTheme.mono(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: RackColors.accentCyan,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '• ${node.nodeType.label}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: RackColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          node.hostname,
                          overflow: TextOverflow.ellipsis,
                          style: RackTheme.mono(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    label: node.status.label,
                    color: statusColor,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.lan_outlined,
                    size: 14,
                    color: RackColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    node.ipAddress,
                    style: RackTheme.mono(
                      fontSize: 12.5,
                      color: RackColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      node.osName,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: RackColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: RackColors.canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: RackColors.border),
                ),
                child: Text(
                  '${node.cpuSpecs} • ${node.ramGb} GB RAM • '
                  '${formatStorageCapacity(node.storageGb)} • ${node.powerWatts} W',
                  overflow: TextOverflow.ellipsis,
                  style: RackTheme.mono(
                    fontSize: 11.5,
                    color: RackColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.widgets_outlined,
                    size: 14,
                    color: RackColors.accentCyan,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '$activeContainers active container${activeContainers == 1 ? '' : 's'}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: RackColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (hasCollision)
                    const StatusPill(
                      label: 'Port Collision',
                      color: RackColors.neonCrimson,
                      compact: true,
                    )
                  else
                    Text(
                      node.subnetCidr,
                      style: RackTheme.mono(
                        fontSize: 11,
                        color: RackColors.textMuted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeToggleChip extends StatelessWidget {
  const _ModeToggleChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? RackColors.surfaceElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? RackColors.accentCyan : RackColors.textMuted,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? RackColors.textPrimary
                    : RackColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.label, {required this.flex});

  final String label;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: RackColors.textMuted,
        ),
      ),
    );
  }
}
