// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/rack_controller.dart';
import '../models/rack_models.dart';
import '../services/rack_engine.dart';
import '../theme/rack_theme.dart';
import 'rack_common.dart';

/// Modal dialog for registering a new [LabNode] in the inventory.
class AddNodeDialog extends StatefulWidget {
  const AddNodeDialog({super.key, required this.controller});

  final RackController controller;

  @override
  State<AddNodeDialog> createState() => _AddNodeDialogState();
}

class _AddNodeDialogState extends State<AddNodeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _assetCodeCtrl;
  final _hostnameCtrl = TextEditingController();
  final _ipCtrl = TextEditingController();
  final _macCtrl = TextEditingController();
  late final TextEditingController _subnetCtrl;
  final _osCtrl = TextEditingController(text: 'Ubuntu 24.04 LTS');
  final _cpuCtrl = TextEditingController(text: '8 vCPU');
  final _ramCtrl = TextEditingController(text: '32');
  final _storageCtrl = TextEditingController(text: '500');
  final _powerCtrl = TextEditingController(text: '45');
  final _notesCtrl = TextEditingController();

  NodeType _nodeType = NodeType.bareMetal;
  NodeStatus _status = NodeStatus.online;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final nextNum = widget.controller.nodes.length + 1;
    _assetCodeCtrl = TextEditingController(
      text: 'NODE-${nextNum.toString().padLeft(2, '0')}',
    );
    final defaultSubnet = widget.controller.availableSubnets.first;
    _subnetCtrl = TextEditingController(text: defaultSubnet);
    final suggested = widget.controller.suggestNextFreeIp(defaultSubnet);
    if (suggested != null) {
      _ipCtrl.text = suggested;
    }
  }

  @override
  void dispose() {
    _assetCodeCtrl.dispose();
    _hostnameCtrl.dispose();
    _ipCtrl.dispose();
    _macCtrl.dispose();
    _subnetCtrl.dispose();
    _osCtrl.dispose();
    _cpuCtrl.dispose();
    _storageCtrl.dispose();
    _powerCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await widget.controller.addNode(
      assetCode: _assetCodeCtrl.text,
      hostname: _hostnameCtrl.text,
      nodeType: _nodeType,
      ipAddress: _ipCtrl.text,
      macAddress: _macCtrl.text,
      subnetCidr: _subnetCtrl.text,
      osName: _osCtrl.text,
      cpuSpecs: _cpuCtrl.text,
      ramGb: int.parse(_ramCtrl.text.trim()),
      storageGb: int.parse(_storageCtrl.text.trim()),
      powerWatts: int.parse(_powerCtrl.text.trim()),
      status: _status,
      notes: _notesCtrl.text,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModalHeader(
                icon: Icons.add_box_outlined,
                title: 'Add Lab Node',
                subtitle: 'Register bare-metal, VM, SBC, NAS, or router asset',
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _assetCodeCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Asset Code',
                                  hintText: 'NODE-07',
                                ),
                                style: RackTheme.mono(),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _hostnameCtrl,
                                autofocus: true,
                                decoration: const InputDecoration(
                                  labelText: 'Hostname',
                                  hintText: 'k3s-worker-01',
                                ),
                                style: RackTheme.mono(),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<NodeType>(
                                initialValue: _nodeType,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Node Type',
                                ),
                                items: NodeType.values
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _nodeType = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<NodeStatus>(
                                initialValue: _status,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Initial Status',
                                ),
                                items: NodeStatus.values
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _status = v);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _subnetCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Subnet CIDR',
                                  hintText: '192.168.1.0/24',
                                ),
                                style: RackTheme.mono(),
                                validator: (v) =>
                                    (v == null || !v.contains('/'))
                                    ? 'Valid CIDR required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _ipCtrl,
                                decoration: InputDecoration(
                                  labelText: 'IPv4 Address',
                                  hintText: '192.168.1.40',
                                  suffixIcon: IconButton(
                                    tooltip: 'Suggest next free IP',
                                    icon: const Icon(
                                      Icons.auto_fix_high_rounded,
                                      size: 16,
                                    ),
                                    onPressed: () {
                                      final free = widget.controller
                                          .suggestNextFreeIp(_subnetCtrl.text);
                                      if (free != null) {
                                        setState(() => _ipCtrl.text = free);
                                      }
                                    },
                                  ),
                                ),
                                style: RackTheme.mono(),
                                validator: (v) {
                                  if (v == null || !RackEngine.isValidIpv4(v)) {
                                    return 'Valid IPv4 required';
                                  }
                                  if (_subnetCtrl.text.contains('/') &&
                                      !RackEngine.isIpInCidr(
                                        v,
                                        _subnetCtrl.text,
                                      )) {
                                    return 'IP outside subnet';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _macCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'MAC Address (Optional)',
                                  hintText: 'AA:BB:CC:DD:EE:FF',
                                ),
                                style: RackTheme.mono(),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _osCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Operating System',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _cpuCtrl,
                          decoration: const InputDecoration(
                            labelText: 'CPU Specs',
                            hintText: 'AMD Ryzen 7 5700G (8C/16T)',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _ramCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'RAM (GB)',
                                ),
                                style: RackTheme.mono(),
                                validator: _positiveIntValidator,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _storageCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Storage (GB)',
                                ),
                                style: RackTheme.mono(),
                                validator: _positiveIntValidator,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _powerCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Power (W)',
                                ),
                                style: RackTheme.mono(),
                                validator: _nonNegativeIntValidator,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Notes (Optional)',
                            hintText: 'Rack slot, NIC layout, purpose...',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _submitting ? null : _submit,
                    icon: const Icon(Icons.check_rounded, size: 17),
                    label: const Text('Create Node'),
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

/// Modal dialog for adding a [DockerService] port mapping to a host node.
class AddDockerServiceDialog extends StatefulWidget {
  const AddDockerServiceDialog({
    super.key,
    required this.controller,
    this.initialNodeId,
  });

  final RackController controller;
  final String? initialNodeId;

  @override
  State<AddDockerServiceDialog> createState() => _AddDockerServiceDialogState();
}

class _AddDockerServiceDialogState extends State<AddDockerServiceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _serviceCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  final _hostPortCtrl = TextEditingController();
  final _containerPortCtrl = TextEditingController();
  final _composeCtrl = TextEditingController();

  late String? _nodeId;
  PortProtocol _protocol = PortProtocol.tcp;
  ServiceStatus _status = ServiceStatus.running;

  @override
  void initState() {
    super.initState();
    _nodeId =
        widget.initialNodeId ??
        (widget.controller.nodes.isNotEmpty
            ? widget.controller.nodes.first.id
            : null);
  }

  @override
  void dispose() {
    _serviceCtrl.dispose();
    _imageCtrl.dispose();
    _hostPortCtrl.dispose();
    _containerPortCtrl.dispose();
    _composeCtrl.dispose();
    super.dispose();
  }

  bool get _willCollide {
    final nodeId = _nodeId;
    final port = int.tryParse(_hostPortCtrl.text.trim());
    if (nodeId == null || port == null) return false;
    return widget.controller.dockerServices.any(
      (s) =>
          s.nodeId == nodeId && s.hostPort == port && s.protocol == _protocol,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _nodeId == null) return;
    await widget.controller.addDockerService(
      nodeId: _nodeId!,
      serviceName: _serviceCtrl.text,
      containerImage: _imageCtrl.text,
      hostPort: int.parse(_hostPortCtrl.text.trim()),
      containerPort: int.parse(_containerPortCtrl.text.trim()),
      protocol: _protocol,
      status: _status,
      composePath: _composeCtrl.text,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final nodes = widget.controller.nodes;
    final collides = _willCollide;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModalHeader(
                icon: Icons.hub_outlined,
                title: 'Add Docker Port Mapping',
                subtitle: 'Bind a container port to a host node',
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _nodeId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Host Node',
                          ),
                          items: nodes
                              .map(
                                (n) => DropdownMenuItem(
                                  value: n.id,
                                  child: Text('${n.hostname} (${n.assetCode})'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _nodeId = v),
                          validator: (v) => v == null ? 'Select a node' : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _serviceCtrl,
                                autofocus: true,
                                decoration: const InputDecoration(
                                  labelText: 'Service Name',
                                  hintText: 'uptime-kuma',
                                ),
                                style: RackTheme.mono(),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<ServiceStatus>(
                                initialValue: _status,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Status',
                                ),
                                items: ServiceStatus.values
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _status = v);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _imageCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Container Image',
                            hintText: 'louislam/uptime-kuma:1',
                          ),
                          style: RackTheme.mono(),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _hostPortCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Host Port',
                                  hintText: '3001',
                                ),
                                style: RackTheme.mono(),
                                onChanged: (_) => setState(() {}),
                                validator: _portValidator,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _containerPortCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Container Port',
                                  hintText: '3001',
                                ),
                                style: RackTheme.mono(),
                                validator: _portValidator,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<PortProtocol>(
                                initialValue: _protocol,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Protocol',
                                ),
                                items: PortProtocol.values
                                    .map(
                                      (p) => DropdownMenuItem(
                                        value: p,
                                        child: Text(p.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _protocol = v);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        if (collides) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: RackColors.neonCrimson.withValues(
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: RackColors.neonCrimson),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: RackColors.neonCrimson,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Port collision detected: this host port & protocol is already bound on the selected node.',
                                    style: TextStyle(
                                      color: RackColors.neonCrimson,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _composeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Compose Path (Optional)',
                            hintText: '/opt/stacks/monitoring/compose.yaml',
                          ),
                          style: RackTheme.mono(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: nodes.isEmpty ? null : _submit,
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('Add Mapping'),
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

/// Modal dialog for reserving an IPv4 address in a subnet.
class ReserveIpDialog extends StatefulWidget {
  const ReserveIpDialog({
    super.key,
    required this.controller,
    required this.initialSubnet,
    this.initialIp,
  });

  final RackController controller;
  final String initialSubnet;
  final String? initialIp;

  @override
  State<ReserveIpDialog> createState() => _ReserveIpDialogState();
}

class _ReserveIpDialogState extends State<ReserveIpDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _subnetCtrl;
  late final TextEditingController _ipCtrl;
  final _labelCtrl = TextEditingController();

  IpAllocationType _type = IpAllocationType.staticIp;
  String? _nodeId;

  @override
  void initState() {
    super.initState();
    _subnetCtrl = TextEditingController(text: widget.initialSubnet);
    _ipCtrl = TextEditingController(
      text:
          widget.initialIp ??
          widget.controller.suggestNextFreeIp(widget.initialSubnet) ??
          '',
    );
  }

  @override
  void dispose() {
    _subnetCtrl.dispose();
    _ipCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.controller.reserveIp(
      subnetCidr: _subnetCtrl.text,
      ipAddress: _ipCtrl.text,
      nodeId: _nodeId,
      allocationType: _type,
      label: _labelCtrl.text,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModalHeader(
                icon: Icons.lan_outlined,
                title: 'Reserve IP Address',
                subtitle: 'Allocate static, VIP, gateway, or DHCP reservation',
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _subnetCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Subnet CIDR',
                          ),
                          style: RackTheme.mono(),
                          validator: (v) => (v == null || !v.contains('/'))
                              ? 'Valid CIDR required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ipCtrl,
                          decoration: InputDecoration(
                            labelText: 'IPv4 Address',
                            suffixIcon: IconButton(
                              tooltip: 'Suggest next free IP',
                              icon: const Icon(
                                Icons.auto_fix_high_rounded,
                                size: 16,
                              ),
                              onPressed: () {
                                final free = widget.controller
                                    .suggestNextFreeIp(_subnetCtrl.text);
                                if (free != null) {
                                  setState(() => _ipCtrl.text = free);
                                }
                              },
                            ),
                          ),
                          style: RackTheme.mono(),
                          validator: (v) {
                            if (v == null || !RackEngine.isValidIpv4(v)) {
                              return 'Valid IPv4 required';
                            }
                            if (_subnetCtrl.text.contains('/') &&
                                !RackEngine.isIpInCidr(
                                  v,
                                  _subnetCtrl.text,
                                )) {
                              return 'IP outside subnet';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<IpAllocationType>(
                          initialValue: _type,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Allocation Type',
                          ),
                          items: IpAllocationType.values
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(t.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _type = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          initialValue: _nodeId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Assign to Node (Optional)',
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Unassigned / Virtual'),
                            ),
                            ...widget.controller.nodes.map(
                              (n) => DropdownMenuItem<String?>(
                                value: n.id,
                                child: Text('${n.hostname} (${n.assetCode})'),
                              ),
                            ),
                          ],
                          onChanged: (v) => setState(() => _nodeId = v),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _labelCtrl,
                          autofocus: true,
                          decoration: const InputDecoration(
                            labelText: 'Label / Purpose',
                            hintText: 'Metallb LoadBalancer VIP',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                    label: const Text('Reserve IP'),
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

/// Modal dialog for recording a [MaintenanceLog] entry.
class AddMaintenanceLogDialog extends StatefulWidget {
  const AddMaintenanceLogDialog({
    super.key,
    required this.controller,
    this.initialNodeId,
  });

  final RackController controller;
  final String? initialNodeId;

  @override
  State<AddMaintenanceLogDialog> createState() =>
      _AddMaintenanceLogDialogState();
}

class _AddMaintenanceLogDialogState extends State<AddMaintenanceLogDialog> {
  final _formKey = GlobalKey<FormState>();
  final _downtimeCtrl = TextEditingController(text: '0');
  final _actorCtrl = TextEditingController(text: 'somnath');
  final _detailsCtrl = TextEditingController();

  late String? _nodeId;
  MaintenanceLogType _logType = MaintenanceLogType.osUpgrade;

  @override
  void initState() {
    super.initState();
    _nodeId =
        widget.initialNodeId ??
        (widget.controller.nodes.isNotEmpty
            ? widget.controller.nodes.first.id
            : null);
  }

  @override
  void dispose() {
    _downtimeCtrl.dispose();
    _actorCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _nodeId == null) return;
    await widget.controller.addMaintenanceLog(
      nodeId: _nodeId!,
      logType: _logType,
      downtimeMinutes: int.parse(_downtimeCtrl.text.trim()),
      actor: _actorCtrl.text,
      details: _detailsCtrl.text,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final nodes = widget.controller.nodes;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModalHeader(
                icon: Icons.history_edu_rounded,
                title: 'Log Maintenance Event',
                subtitle: 'Record upgrades, swaps, backups, or incidents',
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _nodeId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Target Node',
                          ),
                          items: nodes
                              .map(
                                (n) => DropdownMenuItem(
                                  value: n.id,
                                  child: Text('${n.hostname} (${n.assetCode})'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _nodeId = v),
                          validator: (v) => v == null ? 'Select a node' : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child:
                                  DropdownButtonFormField<MaintenanceLogType>(
                                    initialValue: _logType,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Event Type',
                                    ),
                                    items: MaintenanceLogType.values
                                        .map(
                                          (t) => DropdownMenuItem(
                                            value: t,
                                            child: Text(t.label),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _logType = v);
                                      }
                                    },
                                  ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _downtimeCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Downtime (min)',
                                ),
                                style: RackTheme.mono(),
                                validator: _nonNegativeIntValidator,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _actorCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Actor / Operator',
                          ),
                          style: RackTheme.mono(),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _detailsCtrl,
                          autofocus: true,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Details',
                            hintText:
                                'Replaced NVMe boot drive, ran SMART extended test...',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: nodes.isEmpty ? null : _submit,
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: const Text('Save Log'),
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

String? _positiveIntValidator(String? v) {
  final n = int.tryParse(v?.trim() ?? '');
  if (n == null || n <= 0) return '> 0';
  return null;
}

String? _nonNegativeIntValidator(String? v) {
  final n = int.tryParse(v?.trim() ?? '');
  if (n == null || n < 0) return '>= 0';
  return null;
}

String? _portValidator(String? v) {
  final n = int.tryParse(v?.trim() ?? '');
  if (n == null || n < 1 || n > 65535) return '1-65535';
  return null;
}
