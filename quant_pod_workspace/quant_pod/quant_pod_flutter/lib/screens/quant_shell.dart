// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quant_pod_client/quant_pod_client.dart';

import '../controllers/quant_pod_controller.dart';
import '../services/web_file_helper.dart';
import '../theme/quant_theme.dart';
import '../widgets/backtest_studio_view.dart';
import '../widgets/datasets_view.dart';
import '../widgets/strategies_compare_view.dart';

/// Main responsive QuantPod terminal workspace shell.
class QuantShell extends StatefulWidget {
  const QuantShell({
    super.key,
    required this.controller,
    this.authContentBuilder,
  });

  final QuantPodController controller;

  /// Optional builder for the Email OTP sign-in widget shown when the user
  /// clicks the Sync Status Pill while unauthenticated.
  final Widget Function(
    BuildContext context,
    VoidCallback onAuthenticated,
    ValueChanged<Object> onError,
  )?
  authContentBuilder;

  @override
  State<QuantShell> createState() => _QuantShellState();
}

class _QuantShellState extends State<QuantShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FocusNode _shortcutFocusNode = FocusNode(debugLabel: 'QuantShellRoot');
  bool _modalOpen = false;

  @override
  void dispose() {
    _shortcutFocusNode.dispose();
    super.dispose();
  }

  bool _isTypingInTextField() {
    final primary = FocusManager.instance.primaryFocus;
    final ctx = primary?.context;
    if (ctx == null) return false;
    if (ctx.widget is EditableText) return true;
    return ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.escape && _modalOpen) {
      Navigator.of(context, rootNavigator: true).maybePop();
      return KeyEventResult.handled;
    }

    final ctrlOrMeta =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;

    if (ctrlOrMeta && event.logicalKey == LogicalKeyboardKey.keyU) {
      if (!_modalOpen) {
        _openUploadCsvModal();
      }
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.keyR &&
        !ctrlOrMeta &&
        !HardwareKeyboard.instance.isAltPressed) {
      if (!_modalOpen && !_isTypingInTextField()) {
        _runActiveBacktest();
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  Future<void> _openUploadCsvModal() async {
    if (_modalOpen) return;
    _modalOpen = true;
    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (context) => UploadCsvDialog(controller: widget.controller),
      );
      if (saved == true && mounted) {
        _showTerminalToast(
          'Dataset imported into local offline workspace.',
          accent: QuantColors.emerald,
        );
      }
    } finally {
      _modalOpen = false;
      if (mounted) _shortcutFocusNode.requestFocus();
    }
  }

  Future<void> _handleSyncPillTap() async {
    if (!widget.controller.isAuthenticated &&
        widget.authContentBuilder != null) {
      await _openAuthModal();
      return;
    }
    await widget.controller.retrySync();
  }

  Future<void> _openAuthModal() async {
    if (_modalOpen || widget.authContentBuilder == null) return;
    _modalOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: QuantColors.charcoal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.verified_user_rounded,
                          color: QuantColors.cyan,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'QuantPod CRDT Cloud Sync Sign-In',
                            style: QuantTypography.panelTitle,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close (Esc)',
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Local dev OTP verification codes print directly to the Serverpod console.',
                      style: QuantTypography.sans(
                        fontSize: 12,
                        color: QuantColors.textSecondary,
                      ),
                    ),
                    const Divider(height: 18),
                    widget.authContentBuilder!(
                      dialogContext,
                      () {
                        Navigator.of(dialogContext).pop();
                        if (mounted) {
                          _showTerminalToast(
                            'Authenticated • Syncing CRDT vault...',
                            accent: QuantColors.emerald,
                          );
                        }
                      },
                      (error) {
                        if (mounted) {
                          _showTerminalToast(
                            'Authentication error: $error',
                            accent: QuantColors.crimson,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } finally {
      _modalOpen = false;
      if (mounted) _shortcutFocusNode.requestFocus();
    }
  }

  Future<void> _openStrategyModal({StrategyRule? existing}) async {
    if (_modalOpen) return;
    _modalOpen = true;
    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (context) => StrategyEditorDialog(
          controller: widget.controller,
          existing: existing,
        ),
      );
      if (saved == true && mounted) {
        _showTerminalToast(
          existing == null
              ? 'Strategy rule created.'
              : 'Strategy rule updated.',
          accent: QuantColors.cyan,
        );
      }
    } finally {
      _modalOpen = false;
      if (mounted) _shortcutFocusNode.requestFocus();
    }
  }

  Future<void> _runActiveBacktest() async {
    if (widget.controller.isRunningBacktest) return;
    final run = await widget.controller.runBacktest();
    if (run != null && mounted) {
      _showTerminalToast(
        '${run.runCode} completed: ${run.totalReturnPct >= 0 ? '+' : ''}${run.totalReturnPct.toStringAsFixed(2)}% across ${run.totalTrades} trades.',
        accent: run.totalReturnPct >= 0
            ? QuantColors.emerald
            : QuantColors.crimson,
      );
    }
  }

  Future<void> _exportTradesCsv() async {
    final run = widget.controller.activeRun;
    final trades = widget.controller.activeTrades;
    if (run == null || trades.isEmpty) {
      _showTerminalToast(
        'No trades in the active run to export.',
        accent: QuantColors.amber,
      );
      return;
    }

    final csv = widget.controller.buildTradesCsvExport();
    final filename = '${run.runCode.toLowerCase()}_trades.csv';
    final downloaded = await downloadCsvFile(
      fileName: filename,
      content: csv,
    );
    if (mounted) {
      _showTerminalToast(
        downloaded
            ? 'Exported $filename (${trades.length} rows).'
            : 'Prepared $filename (${trades.length} rows).',
        accent: QuantColors.emerald,
      );
    }
  }

  void _showTerminalToast(String message, {required Color accent}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: QuantTypography.mono(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Focus(
          focusNode: _shortcutFocusNode,
          autofocus: true,
          onKeyEvent: _handleKeyEvent,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 960;
              return Scaffold(
                key: _scaffoldKey,
                backgroundColor: QuantColors.obsidian,
                drawer: isWide
                    ? null
                    : Drawer(
                        width: 276,
                        backgroundColor: QuantColors.charcoal,
                        child: SafeArea(
                          child: _SidebarPanel(
                            controller: widget.controller,
                            onSyncPillTap: () {
                              Navigator.of(context).pop();
                              _handleSyncPillTap();
                            },
                            onUploadCsv: () {
                              Navigator.of(context).pop();
                              _openUploadCsvModal();
                            },
                            onNewStrategy: () {
                              Navigator.of(context).pop();
                              _openStrategyModal();
                            },
                            onSelectTab: (tab) {
                              widget.controller.selectTab(tab);
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      ),
                body: Row(
                  children: <Widget>[
                    if (isWide)
                      SizedBox(
                        width: 272,
                        child: _SidebarPanel(
                          controller: widget.controller,
                          onSyncPillTap: _handleSyncPillTap,
                          onUploadCsv: _openUploadCsvModal,
                          onNewStrategy: () => _openStrategyModal(),
                          onSelectTab: widget.controller.selectTab,
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _TopCommandBar(
                            controller: widget.controller,
                            showMenuButton: !isWide,
                            onOpenDrawer: () =>
                                _scaffoldKey.currentState?.openDrawer(),
                            onRunBacktest: _runActiveBacktest,
                            onExportCsv: _exportTradesCsv,
                          ),
                          Expanded(
                            child: _buildActiveTabBody(),
                          ),
                          _TerminalStatusFooter(
                            controller: widget.controller,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildActiveTabBody() {
    switch (widget.controller.activeTab) {
      case QuantWorkspaceTab.studio:
        return BacktestStudioView(controller: widget.controller);
      case QuantWorkspaceTab.datasets:
        return DatasetsView(
          controller: widget.controller,
          onOpenUploadDialog: _openUploadCsvModal,
        );
      case QuantWorkspaceTab.strategies:
        return StrategiesView(
          controller: widget.controller,
          onOpenNewStrategyDialog: () => _openStrategyModal(),
          onEditStrategyDialog: (rule) => _openStrategyModal(existing: rule),
        );
      case QuantWorkspaceTab.compare:
        return RunCompareView(controller: widget.controller);
    }
  }
}

class _SidebarPanel extends StatelessWidget {
  const _SidebarPanel({
    required this.controller,
    required this.onSyncPillTap,
    required this.onUploadCsv,
    required this.onNewStrategy,
    required this.onSelectTab,
  });

  final QuantPodController controller;
  final VoidCallback onSyncPillTap;
  final VoidCallback onUploadCsv;
  final VoidCallback onNewStrategy;
  final ValueChanged<QuantWorkspaceTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final datasets = controller.datasets;
    final selectedDatasetId = controller.selectedDataset?.id;

    return Container(
      decoration: const BoxDecoration(
        color: QuantColors.charcoal,
        border: Border(
          right: BorderSide(color: QuantColors.border, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 28,
                      height: 28,
                      decoration: QuantDecorations.pill(
                        backgroundColor: QuantColors.emeraldDim,
                        borderColor: QuantColors.emeraldBorder,
                        radius: 6,
                      ),
                      child: const Icon(
                        Icons.show_chart_rounded,
                        color: QuantColors.emerald,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'QUANTPOD',
                            style: QuantTypography.mono(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            'LOCAL CRDT BACKTESTER',
                            style: QuantTypography.mono(
                              fontSize: 9.5,
                              color: QuantColors.textMuted,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SyncStatusPill(
                  status: controller.syncStatus,
                  isAuthenticated: controller.isAuthenticated,
                  onTap: onSyncPillTap,
                  onSignOut: controller.isAuthenticated
                      ? controller.signOut
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onUploadCsv,
                        style: FilledButton.styleFrom(
                          backgroundColor: QuantColors.cyan,
                          foregroundColor: QuantColors.obsidian,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          textStyle: QuantTypography.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: QuantColors.obsidian,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        icon: const Icon(Icons.upload_file_rounded, size: 15),
                        label: const Text('+ Upload CSV'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onNewStrategy,
                    icon: const Icon(Icons.add_rounded, size: 15),
                    label: const Text('+ New Strategy'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _NavTile(
                  icon: Icons.candlestick_chart_rounded,
                  label: 'Backtest Studio',
                  selected: controller.activeTab == QuantWorkspaceTab.studio,
                  onTap: () => onSelectTab(QuantWorkspaceTab.studio),
                ),
                _NavTile(
                  icon: Icons.table_chart_rounded,
                  label: 'Datasets',
                  badgeCount: datasets.length,
                  selected: controller.activeTab == QuantWorkspaceTab.datasets,
                  onTap: () => onSelectTab(QuantWorkspaceTab.datasets),
                ),
                _NavTile(
                  icon: Icons.tune_rounded,
                  label: 'Strategies',
                  selected:
                      controller.activeTab == QuantWorkspaceTab.strategies,
                  onTap: () => onSelectTab(QuantWorkspaceTab.strategies),
                ),
                _NavTile(
                  icon: Icons.compare_arrows_rounded,
                  label: 'Run History & Compare',
                  badgeCount: controller.runs.length,
                  selected: controller.activeTab == QuantWorkspaceTab.compare,
                  onTap: () => onSelectTab(QuantWorkspaceTab.compare),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('QUICK DATASETS', style: QuantTypography.tableHeader),
                Text(
                  '${datasets.length}',
                  style: QuantTypography.mono(
                    fontSize: 11,
                    color: QuantColors.cyan,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 12),
              itemCount: datasets.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final item = datasets[index];
                final isSelected = item.id == selectedDatasetId;
                return InkWell(
                  onTap: () => controller.selectDataset(item),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: QuantDecorations.panel(
                      color: isSelected
                          ? QuantColors.slate
                          : QuantColors.obsidian,
                      borderColor: isSelected
                          ? QuantColors.cyan
                          : QuantColors.border,
                      radius: 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.symbol,
                                style: QuantTypography.mono(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? QuantColors.cyan
                                      : QuantColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${item.rowCount} bars',
                              style: QuantTypography.mono(
                                fontSize: 10,
                                color: QuantColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.dateRangeStart} .. ${item.dateRangeEnd}',
                          style: QuantTypography.mono(
                            fontSize: 10,
                            color: QuantColors.textMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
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
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  const _SyncStatusPill({
    required this.status,
    required this.isAuthenticated,
    required this.onTap,
    this.onSignOut,
  });

  final SyncConnectionStatus status;
  final bool isAuthenticated;
  final VoidCallback onTap;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color fg, String label) = switch (status) {
      SyncConnectionStatus.synced => (
        QuantColors.emeraldDim,
        QuantColors.emeraldBorder,
        QuantColors.emerald,
        'Synced • Click to refresh',
      ),
      SyncConnectionStatus.syncing => (
        QuantColors.amberDim,
        QuantColors.amberBorder,
        QuantColors.amber,
        'Syncing CRDT...',
      ),
      SyncConnectionStatus.offline => (
        QuantColors.amberDim,
        QuantColors.amberBorder,
        QuantColors.amber,
        isAuthenticated
            ? 'Offline • Click to retry sync'
            : 'Offline • Sign in to sync',
      ),
    };

    return Row(
      children: <Widget>[
        Expanded(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: QuantDecorations.pill(
                backgroundColor: bg,
                borderColor: border,
                radius: 20,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: fg,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: QuantTypography.mono(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    isAuthenticated ? Icons.sync_rounded : Icons.login_rounded,
                    size: 14,
                    color: fg,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onSignOut != null) ...<Widget>[
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Sign out',
            onPressed: onSignOut,
            constraints: const BoxConstraints.tightFor(width: 28, height: 28),
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.logout_rounded,
              size: 15,
              color: QuantColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: QuantDecorations.panel(
            color: selected ? QuantColors.cyanDim : Colors.transparent,
            borderColor: selected ? QuantColors.cyanBorder : Colors.transparent,
            radius: 6,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: selected ? QuantColors.cyan : QuantColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: QuantTypography.sans(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? QuantColors.textPrimary
                        : QuantColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badgeCount != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: QuantDecorations.pill(
                    backgroundColor: QuantColors.slate,
                    borderColor: QuantColors.border,
                    radius: 10,
                  ),
                  child: Text(
                    '$badgeCount',
                    style: QuantTypography.mono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? QuantColors.cyan
                          : QuantColors.textSecondary,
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

class _TopCommandBar extends StatelessWidget {
  const _TopCommandBar({
    required this.controller,
    required this.showMenuButton,
    required this.onOpenDrawer,
    required this.onRunBacktest,
    required this.onExportCsv,
  });

  final QuantPodController controller;
  final bool showMenuButton;
  final VoidCallback onOpenDrawer;
  final VoidCallback onRunBacktest;
  final VoidCallback onExportCsv;

  @override
  Widget build(BuildContext context) {
    final datasets = controller.datasets;
    final strategies = controller.strategies;
    final selectedDataset = controller.selectedDataset;
    final selectedStrategy = controller.selectedStrategy;

    return Container(
      decoration: const BoxDecoration(
        color: QuantColors.charcoal,
        border: Border(
          bottom: BorderSide(color: QuantColors.border, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          return Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (showMenuButton) ...<Widget>[
                    IconButton(
                      onPressed: onOpenDrawer,
                      icon: const Icon(Icons.menu_rounded, size: 20),
                      tooltip: 'Open Navigation',
                    ),
                    const SizedBox(width: 4),
                  ],
                  SizedBox(
                    width: compact ? 160 : 220,
                    child: DropdownButtonFormField<UuidValue>(
                      initialValue: selectedDataset?.id,
                      isExpanded: true,
                      dropdownColor: QuantColors.slate,
                      style: QuantTypography.mono(fontSize: 12),
                      decoration: const InputDecoration(
                        labelText: 'Active Dataset',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      items: datasets
                          .where((d) => d.id != null)
                          .map(
                            (d) => DropdownMenuItem<UuidValue>(
                              value: d.id!,
                              child: Text(
                                '${d.symbol} (${d.rowCount})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (id) {
                        if (id == null) return;
                        final match = datasets.firstWhere((d) => d.id == id);
                        controller.selectDataset(match);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: compact ? 170 : 240,
                    child: DropdownButtonFormField<UuidValue>(
                      initialValue: selectedStrategy?.id,
                      isExpanded: true,
                      dropdownColor: QuantColors.slate,
                      style: QuantTypography.sans(fontSize: 12),
                      decoration: const InputDecoration(
                        labelText: 'Active Strategy',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      items: strategies
                          .where((s) => s.id != null)
                          .map(
                            (s) => DropdownMenuItem<UuidValue>(
                              value: s.id!,
                              child: Text(
                                s.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (id) {
                        if (id == null) return;
                        final match = strategies.firstWhere((s) => s.id == id);
                        controller.selectStrategy(match);
                      },
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: onExportCsv,
                    icon: const Icon(Icons.download_rounded, size: 15),
                    label: const Text('Export Trade Log CSV'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: controller.isRunningBacktest
                        ? null
                        : onRunBacktest,
                    style: FilledButton.styleFrom(
                      backgroundColor: QuantColors.emerald,
                      foregroundColor: QuantColors.obsidian,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      textStyle: QuantTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: QuantColors.obsidian,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 17),
                    label: Text(
                      controller.isRunningBacktest
                          ? 'Running...'
                          : 'Run Backtest [R]',
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TerminalStatusFooter extends StatelessWidget {
  const _TerminalStatusFooter({required this.controller});

  final QuantPodController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: QuantColors.charcoal,
        border: Border(
          top: BorderSide(color: QuantColors.border, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              controller.statusMessage ?? 'QuantPod Ready',
              style: QuantTypography.mono(
                fontSize: 11,
                color: QuantColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              'Shortcuts: [R] Run Backtest   [Ctrl+U] Upload CSV   [Esc] Close Modal',
              textAlign: TextAlign.right,
              style: QuantTypography.mono(
                fontSize: 10.5,
                color: QuantColors.textMuted,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
