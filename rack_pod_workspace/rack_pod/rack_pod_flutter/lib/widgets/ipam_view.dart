// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/rack_controller.dart';
import '../models/rack_models.dart';
import '../theme/rack_theme.dart';
import 'rack_common.dart';
import 'rack_modals.dart';

/// IPAM Subnet Map with utilization telemetry, next-free IP suggestion,
/// visual address strip, and allocation table.
class IpamView extends StatefulWidget {
  const IpamView({super.key, required this.controller});

  final RackController controller;

  @override
  State<IpamView> createState() => _IpamViewState();
}

class _IpamViewState extends State<IpamView> {
  String? _selectedSubnet;
  String? _suggestedIp;

  String get _activeSubnet {
    final subnets = widget.controller.availableSubnets;
    if (_selectedSubnet != null && subnets.contains(_selectedSubnet)) {
      return _selectedSubnet!;
    }
    return subnets.first;
  }

  void _openReserveModal({String? prefillIp}) {
    showDialog<bool>(
      context: context,
      builder: (_) => ReserveIpDialog(
        controller: widget.controller,
        initialSubnet: _activeSubnet,
        initialIp: prefillIp,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subnets = widget.controller.availableSubnets;
    final activeSubnet = _activeSubnet;
    final allocations = widget.controller.allocationsForSubnet(activeSubnet);
    final totalUsed = widget.controller.ipAllocations
        .where((a) => a.subnetCidr == activeSubnet)
        .length;
    final usable = widget.controller.usableHostCount(activeSubnet);
    final utilization = widget.controller.subnetUtilization(activeSubnet);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(subnets, activeSubnet),
        const SizedBox(height: 14),
        _buildUtilizationCard(activeSubnet, totalUsed, usable, utilization),
        if (_suggestedIp != null) ...[
          const SizedBox(height: 10),
          _buildSuggestedBanner(_suggestedIp!),
        ],
        const SizedBox(height: 14),
        _buildVisualSubnetStrip(activeSubnet, allocations),
        const SizedBox(height: 14),
        Expanded(
          child: allocations.isEmpty
              ? EmptyStatePanel(
                  icon: Icons.lan_outlined,
                  title: 'No IP allocations in $activeSubnet',
                  subtitle:
                      'Reserve a static IP, gateway, DHCP reservation, or VIP.',
                  action: ElevatedButton.icon(
                    onPressed: () => _openReserveModal(),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('+ Reserve IP'),
                  ),
                )
              : _buildAllocationTable(allocations),
        ),
      ],
    );
  }

  Widget _buildHeader(List<String> subnets, String activeSubnet) {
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
              'IPAM Subnet Map',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: RackColors.textPrimary,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Manage CIDR blocks, static leases, gateways, and VIP allocations',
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
              child: DropdownButtonFormField<String>(
                initialValue: activeSubnet,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Active Subnet'),
                items: subnets
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s, style: RackTheme.mono(fontSize: 12.5)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _selectedSubnet = v;
                      _suggestedIp = null;
                    });
                  }
                },
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                final nextIp = widget.controller.suggestNextFreeIp(
                  activeSubnet,
                );
                setState(() => _suggestedIp = nextIp);
                if (nextIp == null && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('No free IPs available in $activeSubnet'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
              label: const Text('Suggest Next Free IP'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openReserveModal(prefillIp: _suggestedIp),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('+ Reserve IP'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUtilizationCard(
    String subnet,
    int used,
    int usable,
    double utilization,
  ) {
    final pct = (utilization * 100).toStringAsFixed(1);
    final free = (usable - used).clamp(0, usable);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RackColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: RackColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                subnet,
                style: RackTheme.mono(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: RackColors.accentCyan,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$used / $usable usable hosts allocated ($free free)',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: RackColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '$pct%',
                style: RackTheme.mono(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: RackColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: utilization,
              minHeight: 8,
              backgroundColor: RackColors.canvas,
              valueColor: AlwaysStoppedAnimation<Color>(
                utilization > 0.85
                    ? RackColors.neonCrimson
                    : utilization > 0.6
                    ? RackColors.statusMaintenance
                    : RackColors.accentCyan,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedBanner(String ip) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: RackColors.accentCyan.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: RackColors.accentCyan.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.bolt_rounded,
            color: RackColors.accentCyan,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Next available IP in $_activeSubnet: $ip',
              style: RackTheme.mono(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: RackColors.accentCyan,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => _openReserveModal(prefillIp: ip),
            child: Text('Reserve $ip'),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualSubnetStrip(
    String subnet,
    List<IpAllocation> allocations,
  ) {
    final prefixParts = subnet.split('.');
    final prefix = prefixParts.length >= 3
        ? '${prefixParts[0]}.${prefixParts[1]}.${prefixParts[2]}'
        : null;
    final byOctet = <int, IpAllocation>{};
    for (final alloc in allocations) {
      final last = int.tryParse(alloc.ipAddress.split('.').last);
      if (last != null) byOctet[last] = alloc;
    }

    // Show a bounded visual strip for host octets .1 through .64 (plus any higher allocated octets)
    final visibleOctets = <int>{
      for (var i = 1; i <= 32; i++) i,
      ...byOctet.keys,
    }.toList()..sort();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RackColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: RackColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'VISUAL ADDRESS MAP',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: RackColors.textMuted,
                ),
              ),
              const Spacer(),
              _LegendDot(
                'Gateway',
                allocationTypeColor(IpAllocationType.gateway),
              ),
              const SizedBox(width: 10),
              _LegendDot(
                'Static',
                allocationTypeColor(IpAllocationType.staticIp),
              ),
              const SizedBox(width: 10),
              _LegendDot(
                'DHCP',
                allocationTypeColor(IpAllocationType.dhcpReserved),
              ),
              const SizedBox(width: 10),
              _LegendDot('VIP', allocationTypeColor(IpAllocationType.vip)),
              const SizedBox(width: 10),
              const _LegendDot('Free', RackColors.borderStrong),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final octet in visibleOctets)
                _IpSlotTile(
                  octet: octet,
                  allocation: byOctet[octet],
                  suggested: prefix != null && _suggestedIp == '$prefix.$octet',
                  onTap: () {
                    final alloc = byOctet[octet];
                    if (alloc != null && alloc.nodeId != null) {
                      widget.controller.selectNode(alloc.nodeId);
                    } else if (alloc == null && prefix != null) {
                      _openReserveModal(prefillIp: '$prefix.$octet');
                    }
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllocationTable(List<IpAllocation> allocations) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth < 760
            ? 760.0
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
                        _IpColHeader('IP ADDRESS', flex: 3),
                        _IpColHeader('TYPE', flex: 2),
                        _IpColHeader('ASSIGNED NODE / LABEL', flex: 5),
                        _IpColHeader('UPDATED', flex: 2),
                        _IpColHeader('', flex: 1),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      itemCount: allocations.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, idx) {
                        final ip = allocations[idx];
                        final node = ip.nodeId == null
                            ? null
                            : widget.controller.nodeById(ip.nodeId!);
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  ip.ipAddress,
                                  style: RackTheme.mono(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: StatusPill(
                                    label: ip.allocationType.label,
                                    color: allocationTypeColor(
                                      ip.allocationType,
                                    ),
                                    compact: true,
                                    showDot: false,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: InkWell(
                                  onTap: node == null
                                      ? null
                                      : () => widget.controller.selectNode(
                                          node.id,
                                        ),
                                  child: Row(
                                    children: [
                                      if (node != null) ...[
                                        Text(
                                          node.hostname,
                                          style: RackTheme.mono(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: RackColors.accentCyan,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Expanded(
                                        child: Text(
                                          ip.label,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: RackColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  formatRelativeTime(ip.updatedAt),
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
                                    tooltip: 'Release IP',
                                    icon: const Icon(
                                      Icons.link_off_rounded,
                                      size: 17,
                                      color: RackColors.textMuted,
                                    ),
                                    onPressed: () =>
                                        widget.controller.releaseIp(ip.id),
                                  ),
                                ),
                              ),
                            ],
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

class _IpSlotTile extends StatelessWidget {
  const _IpSlotTile({
    required this.octet,
    required this.allocation,
    required this.suggested,
    required this.onTap,
  });

  final int octet;
  final IpAllocation? allocation;
  final bool suggested;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = allocation != null
        ? allocationTypeColor(allocation!.allocationType)
        : suggested
        ? RackColors.accentCyan
        : RackColors.borderStrong;

    final tooltip = allocation != null
        ? '${allocation!.ipAddress} • ${allocation!.allocationType.label}\n${allocation!.label}'
        : '.$octet • Free (click to reserve)';

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 40,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: allocation != null || suggested
                ? color.withValues(alpha: 0.2)
                : RackColors.canvas,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: suggested
                  ? RackColors.accentCyan
                  : allocation != null
                  ? color.withValues(alpha: 0.65)
                  : RackColors.border,
              width: suggested ? 1.5 : 1,
            ),
          ),
          child: Text(
            '.$octet',
            style: RackTheme.mono(
              fontSize: 11,
              fontWeight: allocation != null || suggested
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: allocation != null || suggested
                  ? color
                  : RackColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: RackColors.textSecondary),
        ),
      ],
    );
  }
}

class _IpColHeader extends StatelessWidget {
  const _IpColHeader(this.label, {required this.flex});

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
