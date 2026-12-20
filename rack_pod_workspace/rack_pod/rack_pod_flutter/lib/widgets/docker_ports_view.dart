// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/rack_controller.dart';
import '../models/rack_models.dart';
import '../theme/rack_theme.dart';
import 'rack_common.dart';
import 'rack_modals.dart';

/// Global Docker Port Matrix with host-node filtering and port collision alerts.
class DockerPortsView extends StatefulWidget {
  const DockerPortsView({super.key, required this.controller});

  final RackController controller;

  @override
  State<DockerPortsView> createState() => _DockerPortsViewState();
}

class _DockerPortsViewState extends State<DockerPortsView> {
  String? _nodeFilter;
  bool _collisionsOnly = false;
  bool _groupByNode = false;

  @override
  Widget build(BuildContext context) {
    final collisions = widget.controller.portCollisions;
    final collidingIds = widget.controller.collidingServiceIds;

    var services = widget.controller.filteredDockerServices;
    if (_nodeFilter != null) {
      services = services.where((s) => s.nodeId == _nodeFilter).toList();
    }
    if (_collisionsOnly) {
      services = services.where((s) => collidingIds.contains(s.id)).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(context),
        if (collisions.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildCollisionBanner(collisions),
        ],
        const SizedBox(height: 14),
        Expanded(
          child: services.isEmpty
              ? EmptyStatePanel(
                  icon: Icons.hub_outlined,
                  title: 'No Docker port bindings match',
                  subtitle:
                      'Try clearing your node/collision filter or add a new port mapping.',
                  action: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _nodeFilter = null;
                        _collisionsOnly = false;
                      });
                    },
                    child: const Text('Reset View Filters'),
                  ),
                )
              : _groupByNode
              ? _buildGroupedList(services, collidingIds)
              : _buildMatrixTable(services, collidingIds),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final nodes = widget.controller.nodes;
    final hasValidNodeFilter =
        _nodeFilter != null && nodes.any((n) => n.id == _nodeFilter);
    final effectiveFilter = hasValidNodeFilter ? _nodeFilter : null;

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Docker Port Matrix',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: RackColors.textPrimary,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Global host-to-container port bindings with automated collision detection',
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
                initialValue: effectiveFilter,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Filter by Node',
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Host Nodes'),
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
            FilterChip(
              label: const Text('Collisions Only'),
              selected: _collisionsOnly,
              selectedColor: RackColors.neonCrimson.withValues(alpha: 0.22),
              checkmarkColor: RackColors.neonCrimson,
              side: BorderSide(
                color: _collisionsOnly
                    ? RackColors.neonCrimson
                    : RackColors.borderStrong,
              ),
              labelStyle: TextStyle(
                fontSize: 12,
                color: _collisionsOnly
                    ? RackColors.neonCrimson
                    : RackColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (v) => setState(() => _collisionsOnly = v),
            ),
            FilterChip(
              label: const Text('Group by Host'),
              selected: _groupByNode,
              selectedColor: RackColors.accentCyan.withValues(alpha: 0.18),
              checkmarkColor: RackColors.accentCyan,
              side: BorderSide(
                color: _groupByNode
                    ? RackColors.accentCyan
                    : RackColors.borderStrong,
              ),
              labelStyle: TextStyle(
                fontSize: 12,
                color: _groupByNode
                    ? RackColors.accentCyan
                    : RackColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (v) => setState(() => _groupByNode = v),
            ),
            ElevatedButton.icon(
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (_) => AddDockerServiceDialog(
                    controller: widget.controller,
                    initialNodeId: effectiveFilter,
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('+ Add Port Mapping'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCollisionBanner(List<PortCollision> collisions) {
    final summary = collisions
        .map((c) {
          final host =
              widget.controller.nodeById(c.nodeId)?.hostname ?? c.nodeId;
          final names = c.services.map((s) => s.serviceName).join(' & ');
          return '$host:${c.hostPort}/${c.protocol.label} ($names)';
        })
        .join('  •  ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: RackColors.neonCrimson.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: RackColors.neonCrimson, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: RackColors.neonCrimson.withValues(alpha: 0.16),
            blurRadius: 14,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: RackColors.neonCrimson,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PORT COLLISION DETECTED (${collisions.length} conflict${collisions.length == 1 ? '' : 's'})',
                  style: const TextStyle(
                    color: RackColors.neonCrimson,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  summary,
                  style: RackTheme.mono(
                    fontSize: 12,
                    color: const Color(0xFFFFD6DD),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: RackColors.neonCrimson,
              side: const BorderSide(color: RackColors.neonCrimson),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            onPressed: () => setState(() => _collisionsOnly = !_collisionsOnly),
            child: Text(_collisionsOnly ? 'Show All' : 'Isolate Conflicts'),
          ),
        ],
      ),
    );
  }

  Widget _buildMatrixTable(
    List<DockerService> services,
    Set<String> collidingIds,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth < 960
            ? 960.0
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
              width: tableWidth,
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
                        _ColHeader('HOST NODE', flex: 3),
                        _ColHeader('SERVICE', flex: 3),
                        _ColHeader('IMAGE', flex: 4),
                        _ColHeader('PORT BINDING', flex: 3),
                        _ColHeader('STATUS', flex: 2),
                        _ColHeader('COMPOSE PATH', flex: 4),
                        _ColHeader('', flex: 1),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      itemCount: services.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, idx) => _ServiceRow(
                        controller: widget.controller,
                        service: services[idx],
                        isColliding: collidingIds.contains(services[idx].id),
                      ),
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

  Widget _buildGroupedList(
    List<DockerService> services,
    Set<String> collidingIds,
  ) {
    final grouped = <String, List<DockerService>>{};
    for (final svc in services) {
      grouped.putIfAbsent(svc.nodeId, () => []).add(svc);
    }

    return ListView.separated(
      itemCount: grouped.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final nodeId = grouped.keys.elementAt(index);
        final node = widget.controller.nodeById(nodeId);
        final items = grouped[nodeId]!;
        return Container(
          decoration: BoxDecoration(
            color: RackColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: RackColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: node == null
                    ? null
                    : () => widget.controller.selectNode(node.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  color: RackColors.surfaceElevated,
                  child: Row(
                    children: [
                      if (node != null) ...[
                        NodeTypeBadge(type: node.nodeType, size: 26),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        node?.hostname ?? nodeId,
                        style: RackTheme.mono(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (node != null)
                        Text(
                          '${node.ipAddress} • ${node.assetCode}',
                          style: RackTheme.mono(
                            fontSize: 11.5,
                            color: RackColors.textMuted,
                          ),
                        ),
                      const Spacer(),
                      Text(
                        '${items.length} binding${items.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: RackColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _ServiceRow(
                  controller: widget.controller,
                  service: items[i],
                  isColliding: collidingIds.contains(items[i].id),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.controller,
    required this.service,
    required this.isColliding,
  });

  final RackController controller;
  final DockerService service;
  final bool isColliding;

  @override
  Widget build(BuildContext context) {
    final host = controller.nodeById(service.nodeId);
    return Container(
      color: isColliding
          ? RackColors.neonCrimson.withValues(alpha: 0.11)
          : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: InkWell(
              onTap: host == null ? null : () => controller.selectNode(host.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    host?.hostname ?? service.nodeId,
                    overflow: TextOverflow.ellipsis,
                    style: RackTheme.mono(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: RackColors.accentCyan,
                    ),
                  ),
                  if (host != null)
                    Text(
                      '${host.assetCode} • ${host.ipAddress}',
                      overflow: TextOverflow.ellipsis,
                      style: RackTheme.mono(
                        fontSize: 11,
                        color: RackColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    service.serviceName,
                    overflow: TextOverflow.ellipsis,
                    style: RackTheme.mono(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isColliding) ...[
                  const SizedBox(width: 6),
                  const StatusPill(
                    label: 'COLLISION',
                    color: RackColors.neonCrimson,
                    compact: true,
                    showDot: false,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              service.containerImage,
              overflow: TextOverflow.ellipsis,
              style: RackTheme.mono(
                fontSize: 12,
                color: RackColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '${service.hostPort} -> ${service.containerPort} (${service.protocol.label})',
              overflow: TextOverflow.ellipsis,
              style: RackTheme.mono(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isColliding
                    ? RackColors.neonCrimson
                    : RackColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusPill(
                label: service.status.label,
                color: serviceStatusColor(service.status),
                compact: true,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              service.composePath ?? '—',
              overflow: TextOverflow.ellipsis,
              style: RackTheme.mono(
                fontSize: 11.5,
                color: RackColors.textMuted,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Remove mapping',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 17,
                  color: RackColors.textMuted,
                ),
                onPressed: () => controller.deleteDockerService(service.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColHeader extends StatelessWidget {
  const _ColHeader(this.label, {required this.flex});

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
