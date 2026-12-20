// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/rack_controller.dart';
import '../models/rack_models.dart';
import '../theme/rack_theme.dart';
import 'rack_common.dart';
import 'rack_modals.dart';

/// Slide-over drawer for inspecting and editing a selected [LabNode],
/// its bound Docker port mappings, and its recent maintenance logs.
class NodeInspectorDrawer extends StatefulWidget {
  const NodeInspectorDrawer({
    super.key,
    required this.controller,
    required this.node,
    required this.onClose,
  });

  final RackController controller;
  final LabNode node;
  final VoidCallback onClose;

  @override
  State<NodeInspectorDrawer> createState() => _NodeInspectorDrawerState();
}

class _NodeInspectorDrawerState extends State<NodeInspectorDrawer> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _hostnameCtrl;
  late TextEditingController _ipCtrl;
  late TextEditingController _macCtrl;
  late TextEditingController _subnetCtrl;
  late TextEditingController _osCtrl;
  late TextEditingController _cpuCtrl;
  late TextEditingController _ramCtrl;
  late TextEditingController _storageCtrl;
  late TextEditingController _powerCtrl;
  late TextEditingController _notesCtrl;

  late NodeStatus _status;
  late NodeType _nodeType;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _initControllers(widget.node);
  }

  @override
  void didUpdateWidget(covariant NodeInspectorDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node.id != widget.node.id) {
      _disposeControllers();
      _initControllers(widget.node);
    }
  }

  void _initControllers(LabNode n) {
    _hostnameCtrl = TextEditingController(text: n.hostname);
    _ipCtrl = TextEditingController(text: n.ipAddress);
    _macCtrl = TextEditingController(text: n.macAddress ?? '');
    _subnetCtrl = TextEditingController(text: n.subnetCidr);
    _osCtrl = TextEditingController(text: n.osName);
    _cpuCtrl = TextEditingController(text: n.cpuSpecs);
    _ramCtrl = TextEditingController(text: n.ramGb.toString());
    _storageCtrl = TextEditingController(text: n.storageGb.toString());
    _powerCtrl = TextEditingController(text: n.powerWatts.toString());
    _notesCtrl = TextEditingController(text: n.notes ?? '');
    _status = n.status;
    _nodeType = n.nodeType;
    _dirty = false;
  }

  void _disposeControllers() {
    _hostnameCtrl.dispose();
    _ipCtrl.dispose();
    _macCtrl.dispose();
    _subnetCtrl.dispose();
    _osCtrl.dispose();
    _cpuCtrl.dispose();
    _ramCtrl.dispose();
    _storageCtrl.dispose();
    _powerCtrl.dispose();
    _notesCtrl.dispose();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _saveEdits() async {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.node.copyWith(
      hostname: _hostnameCtrl.text.trim(),
      nodeType: _nodeType,
      ipAddress: _ipCtrl.text.trim(),
      macAddress: _macCtrl.text.trim().isEmpty ? null : _macCtrl.text.trim(),
      clearMacAddress: _macCtrl.text.trim().isEmpty,
      subnetCidr: _subnetCtrl.text.trim(),
      osName: _osCtrl.text.trim(),
      cpuSpecs: _cpuCtrl.text.trim(),
      ramGb: int.parse(_ramCtrl.text.trim()),
      storageGb: int.parse(_storageCtrl.text.trim()),
      powerWatts: int.parse(_powerCtrl.text.trim()),
      status: _status,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      clearNotes: _notesCtrl.text.trim().isEmpty,
    );
    await widget.controller.updateNode(updated);
    if (mounted) {
      setState(() => _dirty = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved changes to ${updated.hostname}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.controller.dockerServicesForNode(widget.node.id);
    final logs = widget.controller
        .maintenanceLogsForNode(widget.node.id)
        .take(5)
        .toList();
    final collidingIds = widget.controller.collidingServiceIds;

    return Material(
      color: RackColors.sidebar,
      elevation: 16,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: RackColors.borderStrong)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildStatusToggleSection(),
                    const SizedBox(height: 16),
                    _buildSpecsForm(),
                    const SizedBox(height: 22),
                    _buildDockerServicesSection(
                      context,
                      services,
                      collidingIds,
                    ),
                    const SizedBox(height: 22),
                    _buildMaintenanceSection(context, logs),
                  ],
                ),
              ),
            ),
            if (_dirty) ...[
              const Divider(height: 1),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                color: RackColors.surface,
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Unsaved node spec changes',
                        style: TextStyle(
                          fontSize: 12,
                          color: RackColors.statusMaintenance,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _disposeControllers();
                          _initControllers(widget.node);
                        });
                      },
                      child: const Text('Reset'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _saveEdits,
                      icon: const Icon(Icons.save_rounded, size: 16),
                      label: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
      color: RackColors.surface,
      child: Row(
        children: [
          NodeTypeBadge(type: _nodeType, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.node.assetCode,
                      style: RackTheme.mono(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: RackColors.accentCyan,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusPill(
                      label: _status.label,
                      color: nodeStatusColor(_status),
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  widget.node.hostname,
                  overflow: TextOverflow.ellipsis,
                  style: RackTheme.mono(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: RackColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Save changes',
            onPressed: _saveEdits,
            icon: Icon(
              Icons.check_circle_outline_rounded,
              color: _dirty ? RackColors.accentCyan : RackColors.textSecondary,
            ),
          ),
          IconButton(
            tooltip: 'Close Inspector (Esc)',
            onPressed: widget.onClose,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusToggleSection() {
    const toggleStatuses = [
      NodeStatus.online,
      NodeStatus.maintenance,
      NodeStatus.offline,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'OPERATIONAL STATE',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
            color: RackColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < toggleStatuses.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _StatusToggleButton(
                  status: toggleStatuses[i],
                  selected: _status == toggleStatuses[i],
                  onTap: () {
                    setState(() => _status = toggleStatuses[i]);
                    widget.controller.updateNodeStatus(
                      widget.node.id,
                      toggleStatuses[i],
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildSpecsForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'HARDWARE & NETWORK SPECS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              color: RackColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _hostnameCtrl,
                  style: RackTheme.mono(fontSize: 12.5),
                  decoration: const InputDecoration(labelText: 'Hostname'),
                  onChanged: (_) => _markDirty(),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<NodeType>(
                  initialValue: _nodeType,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: NodeType.values
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(
                            t.label,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _nodeType = v);
                      _markDirty();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _ipCtrl,
                  style: RackTheme.mono(fontSize: 12.5),
                  decoration: const InputDecoration(labelText: 'IPv4 Address'),
                  onChanged: (_) => _markDirty(),
                  validator: (v) => (v == null || parseIpv4(v) == null)
                      ? 'Invalid IPv4'
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _subnetCtrl,
                  style: RackTheme.mono(fontSize: 12.5),
                  decoration: const InputDecoration(labelText: 'Subnet CIDR'),
                  onChanged: (_) => _markDirty(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _macCtrl,
                  style: RackTheme.mono(fontSize: 12.5),
                  decoration: const InputDecoration(labelText: 'MAC Address'),
                  onChanged: (_) => _markDirty(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _osCtrl,
                  style: const TextStyle(fontSize: 12.5),
                  decoration: const InputDecoration(labelText: 'OS'),
                  onChanged: (_) => _markDirty(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _cpuCtrl,
            style: const TextStyle(fontSize: 12.5),
            decoration: const InputDecoration(labelText: 'CPU'),
            onChanged: (_) => _markDirty(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _ramCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: RackTheme.mono(fontSize: 12.5),
                  decoration: const InputDecoration(labelText: 'RAM (GB)'),
                  onChanged: (_) => _markDirty(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _storageCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: RackTheme.mono(fontSize: 12.5),
                  decoration: const InputDecoration(labelText: 'Disk (GB)'),
                  onChanged: (_) => _markDirty(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _powerCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: RackTheme.mono(fontSize: 12.5),
                  decoration: const InputDecoration(labelText: 'Watts'),
                  onChanged: (_) => _markDirty(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _notesCtrl,
            maxLines: 3,
            style: const TextStyle(fontSize: 12.5),
            decoration: const InputDecoration(
              labelText: 'Operator Notes',
              alignLabelWithHint: true,
            ),
            onChanged: (_) => _markDirty(),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _saveEdits,
              icon: const Icon(Icons.save_outlined, size: 16),
              label: const Text('Update Node Specs'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDockerServicesSection(
    BuildContext context,
    List<DockerService> services,
    Set<String> collidingIds,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'DOCKER SERVICES (${services.length})',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: RackColors.textMuted,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (_) => AddDockerServiceDialog(
                    controller: widget.controller,
                    initialNodeId: widget.node.id,
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('+ Add Port Mapping'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (services.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RackColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: RackColors.border),
            ),
            child: const Text(
              'No Docker port bindings on this host.',
              style: TextStyle(fontSize: 12.5, color: RackColors.textSecondary),
            ),
          )
        else
          for (final svc in services) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: collidingIds.contains(svc.id)
                    ? RackColors.neonCrimson.withValues(alpha: 0.10)
                    : RackColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: collidingIds.contains(svc.id)
                      ? RackColors.neonCrimson
                      : RackColors.border,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                svc.serviceName,
                                overflow: TextOverflow.ellipsis,
                                style: RackTheme.mono(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (collidingIds.contains(svc.id)) ...[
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
                        const SizedBox(height: 3),
                        Text(
                          '${svc.hostPort} -> ${svc.containerPort}/${svc.protocol.label}  •  ${svc.containerImage}',
                          overflow: TextOverflow.ellipsis,
                          style: RackTheme.mono(
                            fontSize: 11.5,
                            color: RackColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    label: svc.status.label,
                    color: serviceStatusColor(svc.status),
                    compact: true,
                  ),
                ],
              ),
            ),
          ],
      ],
    );
  }

  Widget _buildMaintenanceSection(
    BuildContext context,
    List<MaintenanceLog> logs,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'RECENT MAINTENANCE (${logs.length})',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: RackColors.textMuted,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (_) => AddMaintenanceLogDialog(
                    controller: widget.controller,
                    initialNodeId: widget.node.id,
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('Log Event'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (logs.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RackColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: RackColors.border),
            ),
            child: const Text(
              'No maintenance events recorded for this node.',
              style: TextStyle(fontSize: 12.5, color: RackColors.textSecondary),
            ),
          )
        else
          for (final log in logs)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: RackColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: RackColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusPill(
                        label: log.logType.label,
                        color: logTypeColor(log.logType),
                        compact: true,
                        showDot: false,
                      ),
                      const Spacer(),
                      Text(
                        formatRelativeTime(log.timestamp),
                        style: RackTheme.mono(
                          fontSize: 11,
                          color: RackColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    log.details,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: RackColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'by ${log.actor} • ${log.downtimeMinutes}m downtime',
                    style: RackTheme.mono(
                      fontSize: 11,
                      color: RackColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _StatusToggleButton extends StatelessWidget {
  const _StatusToggleButton({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final NodeStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = nodeStatusColor(status);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : RackColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? color : RackColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                status.label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? color : RackColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
