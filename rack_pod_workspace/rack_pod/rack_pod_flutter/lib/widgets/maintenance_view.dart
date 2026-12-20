// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/rack_controller.dart';
import '../models/rack_models.dart';
import '../theme/rack_theme.dart';
import 'rack_common.dart';
import 'rack_modals.dart';

/// Chronological Maintenance Ledger filterable by node and log type.
class MaintenanceView extends StatefulWidget {
  const MaintenanceView({super.key, required this.controller});

  final RackController controller;

  @override
  State<MaintenanceView> createState() => _MaintenanceViewState();
}

class _MaintenanceViewState extends State<MaintenanceView> {
  String? _nodeFilter;
  MaintenanceLogType? _logTypeFilter;

  @override
  Widget build(BuildContext context) {
    final nodes = widget.controller.nodes;
    final effectiveNodeFilter =
        _nodeFilter != null && nodes.any((n) => n.id == _nodeFilter)
        ? _nodeFilter
        : null;

    final logs = widget.controller.filteredMaintenanceLogs(
      nodeId: effectiveNodeFilter,
      logType: _logTypeFilter,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(context, nodes, effectiveNodeFilter),
        const SizedBox(height: 12),
        _buildTypeFilterStrip(),
        const SizedBox(height: 14),
        Expanded(
          child: logs.isEmpty
              ? EmptyStatePanel(
                  icon: Icons.history_edu_outlined,
                  title: 'No maintenance entries match',
                  subtitle:
                      'Adjust filters or record a new upgrade, backup, hardware swap, or incident.',
                  action: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _nodeFilter = null;
                        _logTypeFilter = null;
                      });
                    },
                    child: const Text('Reset Ledger Filters'),
                  ),
                )
              : ListView.separated(
                  itemCount: logs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final log = logs[idx];
                    final node = widget.controller.nodeById(log.nodeId);
                    final color = logTypeColor(log.logType);
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: RackColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: log.logType == MaintenanceLogType.incident
                              ? RackColors.neonCrimson.withValues(alpha: 0.45)
                              : RackColors.border,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: color.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Icon(
                              logTypeIcon(log.logType),
                              size: 18,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusPill(
                                      label: log.logType.label,
                                      color: color,
                                      compact: true,
                                      showDot: false,
                                    ),
                                    InkWell(
                                      onTap: node == null
                                          ? null
                                          : () => widget.controller.selectNode(
                                              node.id,
                                            ),
                                      child: Text(
                                        node?.hostname ?? log.nodeId,
                                        style: RackTheme.mono(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: RackColors.accentCyan,
                                        ),
                                      ),
                                    ),
                                    if (node != null)
                                      Text(
                                        node.assetCode,
                                        style: RackTheme.mono(
                                          fontSize: 11.5,
                                          color: RackColors.textMuted,
                                        ),
                                      ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: RackColors.canvas,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: RackColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        '${log.downtimeMinutes}m downtime',
                                        style: RackTheme.mono(
                                          fontSize: 11,
                                          color: log.downtimeMinutes > 0
                                              ? RackColors.statusMaintenance
                                              : RackColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  log.details,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: RackColors.textPrimary,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.person_outline_rounded,
                                      size: 13,
                                      color: RackColors.textMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      log.actor,
                                      style: RackTheme.mono(
                                        fontSize: 11.5,
                                        color: RackColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    const Icon(
                                      Icons.schedule_rounded,
                                      size: 13,
                                      color: RackColors.textMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${formatTimestamp(log.timestamp)} (${formatRelativeTime(log.timestamp)})',
                                      style: RackTheme.mono(
                                        fontSize: 11.5,
                                        color: RackColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHeader(
    BuildContext context,
    List<LabNode> nodes,
    String? effectiveNodeFilter,
  ) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Maintenance Ledger',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: RackColors.textPrimary,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Chronological audit trail of upgrades, swaps, backups, firmware, and incidents',
              style: TextStyle(fontSize: 12.5, color: RackColors.textSecondary),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<String?>(
                initialValue: effectiveNodeFilter,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Filter by Node'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Nodes'),
                  ),
                  ...nodes.map(
                    (n) => DropdownMenuItem<String?>(
                      value: n.id,
                      child: Text(
                        n.hostname,
                        overflow: TextOverflow.ellipsis,
                        style: RackTheme.mono(fontSize: 12.5),
                      ),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _nodeFilter = v),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (_) => AddMaintenanceLogDialog(
                    controller: widget.controller,
                    initialNodeId: effectiveNodeFilter,
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('+ Log Maintenance'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeFilterStrip() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _LogTypeChip(
            label: 'All Events',
            selected: _logTypeFilter == null,
            color: RackColors.accentCyan,
            onTap: () => setState(() => _logTypeFilter = null),
          ),
          for (final type in MaintenanceLogType.values) ...[
            const SizedBox(width: 8),
            _LogTypeChip(
              label: type.label,
              selected: _logTypeFilter == type,
              color: logTypeColor(type),
              onTap: () => setState(() {
                _logTypeFilter = _logTypeFilter == type ? null : type;
              }),
            ),
          ],
        ],
      ),
    );
  }
}

class _LogTypeChip extends StatelessWidget {
  const _LogTypeChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : RackColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? color : RackColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? color : RackColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
