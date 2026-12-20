import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/rack_controller.dart';
import '../models/rack_models.dart';
import '../services/csv_exporter.dart';
import '../theme/rack_theme.dart';
import '../widgets/docker_ports_view.dart';
import '../widgets/ipam_view.dart';
import '../widgets/maintenance_view.dart';
import '../widgets/node_inspector_drawer.dart';
import '../widgets/rack_common.dart';
import '../widgets/rack_modals.dart';
import '../widgets/rack_overview_view.dart';

/// Main responsive, keyboard-driven RackPod workspace shell.
class RackShell extends StatefulWidget {
  const RackShell({
    super.key,
    required this.controller,
    this.onSignOut,
  });

  final RackController controller;
  final VoidCallback? onSignOut;

  @override
  State<RackShell> createState() => _RackShellState();
}

class _RackShellState extends State<RackShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FocusNode _rootFocusNode = FocusNode(debugLabel: 'RackShellRoot');
  final FocusNode _searchFocusNode = FocusNode(debugLabel: 'CommandSearch');
  final TextEditingController _searchController = TextEditingController();

  RackTab _activeTab = RackTab.rackOverview;
  bool _isModalOpen = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _rootFocusNode.dispose();
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (_searchController.text != widget.controller.searchQuery) {
      _searchController.text = widget.controller.searchQuery;
      _searchController.selection = TextSelection.collapsed(
        offset: _searchController.text.length,
      );
    }
    if (mounted) setState(() {});
  }

  bool _isTypingInTextField() {
    if (_searchFocusNode.hasFocus) return true;
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return false;
    if (focusContext.widget is EditableText) return true;
    return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final keyboard = HardwareKeyboard.instance;
    final isCtrlOrMeta = keyboard.isControlPressed || keyboard.isMetaPressed;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.escape) {
      if (_isModalOpen && Navigator.of(context).canPop()) {
        Navigator.of(context).maybePop();
        return KeyEventResult.handled;
      }
      if (widget.controller.selectedNode != null) {
        widget.controller.selectNode(null);
        return KeyEventResult.handled;
      }
      if (_searchFocusNode.hasFocus) {
        _searchFocusNode.unfocus();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (isCtrlOrMeta && key == LogicalKeyboardKey.keyK) {
      _searchFocusNode.requestFocus();
      _searchController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _searchController.text.length,
      );
      return KeyEventResult.handled;
    }

    if ((isCtrlOrMeta && key == LogicalKeyboardKey.keyN) ||
        (!isCtrlOrMeta &&
            !keyboard.isAltPressed &&
            key == LogicalKeyboardKey.keyN &&
            !_isTypingInTextField() &&
            !_isModalOpen)) {
      _openAddNodeModal();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  Future<void> _openAddNodeModal() async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    try {
      await showDialog<bool>(
        context: context,
        builder: (_) => AddNodeDialog(controller: widget.controller),
      );
    } finally {
      _isModalOpen = false;
    }
  }

  Future<void> _openLogMaintenanceModal() async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    try {
      await showDialog<bool>(
        context: context,
        builder: (_) => AddMaintenanceLogDialog(
          controller: widget.controller,
          initialNodeId: widget.controller.selectedNodeId,
        ),
      );
    } finally {
      _isModalOpen = false;
    }
  }

  Future<void> _exportCsv() async {
    final csv = widget.controller.exportCsv();
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final downloaded = await triggerCsvDownload(
      csv,
      'rackpod_inventory_$stamp.csv',
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    if (downloaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Downloaded rackpod_inventory_$stamp.csv (UTF-8 BOM) & copied to clipboard.',
          ),
        ),
      );
      return;
    }
    if (_isModalOpen) return;
    _isModalOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => CsvExportDialog(csvContent: csv),
      );
    } finally {
      _isModalOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _rootFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 980;
          final selectedNode = widget.controller.selectedNode;

          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: RackColors.canvas,
            drawer: isDesktop
                ? null
                : Drawer(
                    width: 276,
                    backgroundColor: RackColors.sidebar,
                    child: SafeArea(
                      child: _RackSidebar(
                        controller: widget.controller,
                        activeTab: _activeTab,
                        onSelectTab: (tab) {
                          setState(() => _activeTab = tab);
                          Navigator.of(context).pop();
                        },
                        onAddNode: () {
                          Navigator.of(context).pop();
                          _openAddNodeModal();
                        },
                        onLogMaintenance: () {
                          Navigator.of(context).pop();
                          _openLogMaintenanceModal();
                        },
                        onSignOut: widget.onSignOut,
                      ),
                    ),
                  ),
            body: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isDesktop)
                    SizedBox(
                      width: 272,
                      child: _RackSidebar(
                        controller: widget.controller,
                        activeTab: _activeTab,
                        onSelectTab: (tab) => setState(() => _activeTab = tab),
                        onAddNode: _openAddNodeModal,
                        onLogMaintenance: _openLogMaintenanceModal,
                        onSignOut: widget.onSignOut,
                      ),
                    ),
                  Expanded(
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _TopCommandBar(
                              controller: widget.controller,
                              searchFocusNode: _searchFocusNode,
                              searchController: _searchController,
                              showMenuButton: !isDesktop,
                              onOpenMenu: () =>
                                  _scaffoldKey.currentState?.openDrawer(),
                              onExportCsv: _exportCsv,
                            ),
                            const Divider(height: 1),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: _buildActiveView(),
                              ),
                            ),
                          ],
                        ),
                        if (selectedNode != null) ...[
                          Positioned.fill(
                            child: GestureDetector(
                              onTap: () => widget.controller.selectNode(null),
                              child: Container(
                                color: Colors.black.withValues(alpha: 0.45),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            bottom: 0,
                            right: 0,
                            width: math.min(
                              480,
                              (isDesktop
                                      ? constraints.maxWidth - 272
                                      : constraints.maxWidth) *
                                  0.94,
                            ),
                            child: NodeInspectorDrawer(
                              controller: widget.controller,
                              node: selectedNode,
                              onClose: () => widget.controller.selectNode(null),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveView() {
    return switch (_activeTab) {
      RackTab.rackOverview => RackOverviewView(controller: widget.controller),
      RackTab.dockerPorts => DockerPortsView(controller: widget.controller),
      RackTab.ipam => IpamView(controller: widget.controller),
      RackTab.maintenance => MaintenanceView(controller: widget.controller),
    };
  }
}

class _RackSidebar extends StatelessWidget {
  const _RackSidebar({
    required this.controller,
    required this.activeTab,
    required this.onSelectTab,
    required this.onAddNode,
    required this.onLogMaintenance,
    this.onSignOut,
  });

  final RackController controller;
  final RackTab activeTab;
  final ValueChanged<RackTab> onSelectTab;
  final VoidCallback onAddNode;
  final VoidCallback onLogMaintenance;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final collisionCount = controller.portCollisions.length;
    final telemetry = controller.telemetry;

    return Container(
      decoration: const BoxDecoration(
        color: RackColors.sidebar,
        border: Border(right: BorderSide(color: RackColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBrandHeader(),
                const SizedBox(height: 12),
                _SyncStatusPill(controller: controller),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: onAddNode,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('+ Add Node'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: onLogMaintenance,
                  icon: const Icon(Icons.history_edu_rounded, size: 17),
                  label: const Text('+ Log Maintenance'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      'WORKSPACE',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: RackColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _NavTabTile(
                    icon: Icons.dns_outlined,
                    label: RackTab.rackOverview.label,
                    selected: activeTab == RackTab.rackOverview,
                    onTap: () => onSelectTab(RackTab.rackOverview),
                  ),
                  _NavTabTile(
                    icon: Icons.hub_outlined,
                    label: RackTab.dockerPorts.label,
                    selected: activeTab == RackTab.dockerPorts,
                    badgeCount: collisionCount,
                    badgeColor: RackColors.neonCrimson,
                    onTap: () => onSelectTab(RackTab.dockerPorts),
                  ),
                  _NavTabTile(
                    icon: Icons.lan_outlined,
                    label: RackTab.ipam.label,
                    selected: activeTab == RackTab.ipam,
                    onTap: () => onSelectTab(RackTab.ipam),
                  ),
                  _NavTabTile(
                    icon: Icons.build_circle_outlined,
                    label: RackTab.maintenance.label,
                    selected: activeTab == RackTab.maintenance,
                    onTap: () => onSelectTab(RackTab.maintenance),
                  ),
                  const SizedBox(height: 18),
                  _ClusterTelemetryCard(telemetry: telemetry),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              'N Add Node  •  Ctrl+K Search  •  Esc Close',
              textAlign: TextAlign.center,
              style: RackTheme.mono(
                fontSize: 10.5,
                color: RackColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [RackColors.accentCyan, RackColors.accentBlue],
            ),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(
            Icons.storage_rounded,
            color: Color(0xFF06131A),
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RackPod',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: RackColors.textPrimary,
                ),
              ),
              Text(
                'HOME-LAB & IPAM',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: RackColors.accentCyan,
                ),
              ),
            ],
          ),
        ),
        if (onSignOut != null)
          IconButton(
            tooltip: 'Sign out',
            onPressed: onSignOut,
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
              color: RackColors.textSecondary,
            ),
          ),
      ],
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  const _SyncStatusPill({required this.controller});

  final RackController controller;

  @override
  Widget build(BuildContext context) {
    final status = controller.syncStatus;
    final color = switch (status) {
      SyncStatus.offline => RackColors.statusOffline,
      SyncStatus.syncing => RackColors.statusMaintenance,
      SyncStatus.synced => RackColors.statusOnline,
    };

    final subtitle = switch (status) {
      SyncStatus.offline => 'Tap to retry sync',
      SyncStatus.syncing => 'Replicating CRDT log...',
      SyncStatus.synced =>
        controller.lastSyncedAt == null
            ? 'Tap to sync now'
            : 'Synced ${formatRelativeTime(controller.lastSyncedAt!)} • Retry',
    };

    return Tooltip(
      message: 'Click to trigger CRDT offline-sync',
      child: InkWell(
        onTap: controller.triggerSync,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              if (status == SyncStatus.syncing)
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                )
              else
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    Text(
                      subtitle,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: RackColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.sync_rounded, size: 15, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabTile extends StatelessWidget {
  const _NavTabTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
    this.badgeColor = RackColors.neonCrimson,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? RackColors.accentCyan.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? RackColors.accentCyan.withValues(alpha: 0.45)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? RackColors.accentCyan
                    : RackColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? RackColors.textPrimary
                        : RackColors.textSecondary,
                  ),
                ),
              ),
              if (badgeCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: badgeColor),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: RackTheme.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClusterTelemetryCard extends StatelessWidget {
  const _ClusterTelemetryCard({required this.telemetry});

  final ClusterTelemetry telemetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: RackColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: RackColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 15,
                color: RackColors.accentCyan,
              ),
              SizedBox(width: 6),
              Text(
                'CLUSTER TELEMETRY',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: RackColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _TelemetryRow(
            label: 'Online Nodes',
            value: '${telemetry.onlineNodes} / ${telemetry.totalNodes}',
            valueColor: RackColors.statusOnline,
          ),
          const SizedBox(height: 7),
          _TelemetryRow(
            label: 'Total RAM',
            value: '${telemetry.totalRamGb} GB',
          ),
          const SizedBox(height: 7),
          _TelemetryRow(
            label: 'Total Storage',
            value: '${telemetry.totalStorageTb.toStringAsFixed(1)} TB',
          ),
          const SizedBox(height: 7),
          _TelemetryRow(
            label: 'Est. Power',
            value:
                '${telemetry.totalPowerWatts} W • ${telemetry.estimatedMonthlyKwh.toStringAsFixed(0)} kWh/mo',
            valueColor: RackColors.statusMaintenance,
          ),
        ],
      ),
    );
  }
}

class _TelemetryRow extends StatelessWidget {
  const _TelemetryRow({
    required this.label,
    required this.value,
    this.valueColor = RackColors.textPrimary,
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
          style: const TextStyle(fontSize: 12, color: RackColors.textSecondary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: RackTheme.mono(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _TopCommandBar extends StatelessWidget {
  const _TopCommandBar({
    required this.controller,
    required this.searchFocusNode,
    required this.searchController,
    required this.showMenuButton,
    required this.onOpenMenu,
    required this.onExportCsv,
  });

  final RackController controller;
  final FocusNode searchFocusNode;
  final TextEditingController searchController;
  final bool showMenuButton;
  final VoidCallback onOpenMenu;
  final VoidCallback onExportCsv;

  @override
  Widget build(BuildContext context) {
    final activeFilter = controller.statusFilter;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: RackColors.sidebar,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;
          final searchField = SizedBox(
            height: 38,
            child: TextField(
              focusNode: searchFocusNode,
              controller: searchController,
              onChanged: controller.setSearchQuery,
              style: RackTheme.mono(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search hostname, IP, port, OS, or image...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (controller.searchQuery.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        onPressed: () {
                          searchController.clear();
                          controller.setSearchQuery('');
                        },
                      )
                    else
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: RackColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: RackColors.borderStrong),
                        ),
                        child: Text(
                          'Ctrl+K',
                          style: RackTheme.mono(
                            fontSize: 10.5,
                            color: RackColors.textMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );

          final filterChips = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipButton(
                  label: 'All',
                  selected: activeFilter == null,
                  color: RackColors.accentCyan,
                  onTap: () => controller.setStatusFilter(null),
                ),
                const SizedBox(width: 6),
                _FilterChipButton(
                  label: 'Online',
                  selected: activeFilter == NodeStatus.online,
                  color: RackColors.statusOnline,
                  onTap: () => controller.setStatusFilter(NodeStatus.online),
                ),
                const SizedBox(width: 6),
                _FilterChipButton(
                  label: 'Maintenance',
                  selected: activeFilter == NodeStatus.maintenance,
                  color: RackColors.statusMaintenance,
                  onTap: () =>
                      controller.setStatusFilter(NodeStatus.maintenance),
                ),
                const SizedBox(width: 6),
                _FilterChipButton(
                  label: 'Offline',
                  selected: activeFilter == NodeStatus.offline,
                  color: RackColors.statusOffline,
                  onTap: () => controller.setStatusFilter(NodeStatus.offline),
                ),
              ],
            ),
          );

          final exportButton = OutlinedButton.icon(
            onPressed: onExportCsv,
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('Export CSV'),
          );

          if (isWide) {
            return Row(
              children: [
                if (showMenuButton) ...[
                  IconButton(
                    tooltip: 'Open Navigation',
                    onPressed: onOpenMenu,
                    icon: const Icon(Icons.menu_rounded),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(child: searchField),
                const SizedBox(width: 14),
                filterChips,
                const SizedBox(width: 14),
                exportButton,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (showMenuButton) ...[
                    IconButton(
                      tooltip: 'Open Navigation',
                      onPressed: onOpenMenu,
                      icon: const Icon(Icons.menu_rounded),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Expanded(child: searchField),
                  const SizedBox(width: 10),
                  exportButton,
                ],
              ),
              const SizedBox(height: 10),
              filterChips,
            ],
          );
        },
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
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
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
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
