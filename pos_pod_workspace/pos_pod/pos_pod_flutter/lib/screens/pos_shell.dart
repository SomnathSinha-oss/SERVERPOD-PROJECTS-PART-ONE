import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos_pod_client/pos_pod_client.dart';

import '../controllers/pos_controller.dart';
import '../theme/pos_theme.dart';
import '../widgets/inventory_view.dart';
import '../widgets/pos_badges.dart';
import '../widgets/pos_modals.dart';
import '../widgets/pos_terminal_view.dart';
import '../widgets/sales_summary_view.dart';

class _FocusScannerIntent extends Intent {
  const _FocusScannerIntent();
}

class _CheckoutIntent extends Intent {
  const _CheckoutIntent();
}

/// Main responsive, keyboard-driven Flutter Web workspace shell for PosPod.
///
/// Shortcuts:
/// - `F2` or `Ctrl+B` (or `Cmd+B`): Focus Barcode / SKU Quick-Scan input.
/// - `Ctrl+Enter` (or `Cmd+Enter`): Complete active POS checkout (+ PDF).
/// - `Esc`: Close any active modal dialog (or unfocus the scanner field).
class PosShell extends StatefulWidget {
  const PosShell({
    super.key,
    required this.controller,
    this.initialTab = PosNavTab.terminal,
    this.onSignOut,
  });

  final PosController controller;
  final PosNavTab initialTab;
  final VoidCallback? onSignOut;

  @override
  State<PosShell> createState() => _PosShellState();
}

class _PosShellState extends State<PosShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scannerFocusNode = FocusNode();
  final _scannerCtrl = TextEditingController();

  late PosNavTab _activeTab;
  bool _scannerFocused = false;
  ScanResult? _lastScanFeedback;
  Timer? _feedbackTimer;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _scannerFocusNode.addListener(_onScannerFocusChanged);
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _scannerFocusNode.removeListener(_onScannerFocusChanged);
    _scannerFocusNode.dispose();
    _scannerCtrl.dispose();
    super.dispose();
  }

  void _onScannerFocusChanged() {
    if (mounted) {
      setState(() => _scannerFocused = _scannerFocusNode.hasFocus);
    }
  }

  void _focusScanner() {
    _scannerFocusNode.requestFocus();
    _scannerCtrl.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _scannerCtrl.text.length,
    );
  }

  void _handleEscape() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.maybePop();
      return;
    }
    if (_scannerFocusNode.hasFocus) {
      _scannerFocusNode.unfocus();
    }
  }

  void _showScanFeedback(ScanResult result) {
    _feedbackTimer?.cancel();
    setState(() => _lastScanFeedback = result);
    _feedbackTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _lastScanFeedback = null);
    });
  }

  void _handleBarcodeSubmit(String raw) {
    final code = raw.trim();
    if (code.isEmpty) return;

    final result = widget.controller.scanAndAdd(code);
    _showScanFeedback(result);
    _scannerCtrl.clear();

    if (result.success && _activeTab != PosNavTab.terminal) {
      setState(() => _activeTab = PosNavTab.terminal);
    }
    _scannerFocusNode.requestFocus();
  }

  Future<void> _handleCheckout({required bool generatePdf}) async {
    if (widget.controller.cartItems.isEmpty ||
        widget.controller.isCheckingOut) {
      return;
    }
    try {
      final invoice = await widget.controller.completeSale(
        generatePdf: generatePdf,
      );
      if (!mounted || invoice == null) return;
      _showToast(
        message: generatePdf
            ? 'Invoice ${invoice.invoiceNumber} saved • PDF downloaded'
            : 'Invoice ${invoice.invoiceNumber} saved',
        accent: PosColors.emerald,
      );
    } catch (e) {
      if (!mounted) return;
      _showToast(message: 'Checkout failed: $e', accent: PosColors.crimson);
    }
  }

  Future<void> _openSkuModal({ProductSku? existingSku}) async {
    final draft = await showSkuFormDialog(context, existingSku: existingSku);
    if (draft == null || !mounted) return;
    try {
      await widget.controller.saveSku(draft);
      if (!mounted) return;
      _showToast(
        message: draft.isEditing
            ? 'Updated ${draft.skuCode}'
            : 'Added ${draft.skuCode} to catalog',
        accent: PosColors.emerald,
      );
    } catch (e) {
      if (!mounted) return;
      _showToast(message: 'Could not save SKU: $e', accent: PosColors.crimson);
    }
  }

  Future<void> _openRestockModal(ProductSku sku) async {
    final req = await showRestockDialog(context, sku: sku);
    if (req == null || !mounted) return;
    try {
      await widget.controller.recordStockAdjustment(req);
      if (!mounted) return;
      final sign = req.delta >= 0 ? '+' : '';
      _showToast(
        message: 'Logged ${req.reason} ($sign${req.delta}) for ${sku.skuCode}',
        accent: PosColors.emerald,
      );
    } catch (e) {
      if (!mounted) return;
      _showToast(
        message: 'Stock adjustment failed: $e',
        accent: PosColors.crimson,
      );
    }
  }

  Future<void> _handleDownloadPdf(SaleInvoice invoice) async {
    try {
      await widget.controller.downloadInvoicePdf(invoice);
      if (!mounted) return;
      _showToast(
        message: 'Generated PDF for ${invoice.invoiceNumber}',
        accent: PosColors.cyan,
      );
    } catch (e) {
      if (!mounted) return;
      _showToast(
        message: 'PDF generation failed: $e',
        accent: PosColors.crimson,
      );
    }
  }

  Future<void> _handleExportCsv() async {
    try {
      await widget.controller.exportCsv();
      if (!mounted) return;
      _showToast(message: 'Exported CSV snapshot', accent: PosColors.cyan);
    } catch (e) {
      if (!mounted) return;
      _showToast(message: 'CSV export failed: $e', accent: PosColors.crimson);
    }
  }

  void _showToast({required String message, required Color accent}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: PosSpacing.sm),
              Expanded(child: Text(message)),
            ],
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _selectTab(PosNavTab tab) {
    setState(() => _activeTab = tab);
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.f2): _FocusScannerIntent(),
        SingleActivator(LogicalKeyboardKey.keyB, control: true):
            _FocusScannerIntent(),
        SingleActivator(LogicalKeyboardKey.keyB, meta: true):
            _FocusScannerIntent(),
        SingleActivator(LogicalKeyboardKey.enter, control: true):
            _CheckoutIntent(),
        SingleActivator(LogicalKeyboardKey.enter, meta: true):
            _CheckoutIntent(),
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _FocusScannerIntent: CallbackAction<_FocusScannerIntent>(
            onInvoke: (_) {
              _focusScanner();
              return null;
            },
          ),
          _CheckoutIntent: CallbackAction<_CheckoutIntent>(
            onInvoke: (_) {
              if (widget.controller.cartItems.isNotEmpty) {
                unawaited(_handleCheckout(generatePdf: true));
              }
              return null;
            },
          ),
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              _handleEscape();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final showSidebar = constraints.maxWidth >= 1024;
                  final sidebar = _PosSidebar(
                    controller: widget.controller,
                    activeTab: _activeTab,
                    onSelectTab: _selectTab,
                    onNewSku: () => _openSkuModal(),
                    onSignOut: widget.onSignOut,
                  );

                  return Scaffold(
                    key: _scaffoldKey,
                    drawer: showSidebar ? null : Drawer(child: sidebar),
                    body: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showSidebar) ...[
                          SizedBox(width: 248, child: sidebar),
                          Container(width: 1, color: PosColors.border),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _TopCommandBar(
                                showMenuButton: !showSidebar,
                                onOpenDrawer: () =>
                                    _scaffoldKey.currentState?.openDrawer(),
                                scannerController: _scannerCtrl,
                                scannerFocusNode: _scannerFocusNode,
                                scannerFocused: _scannerFocused,
                                lastScanFeedback: _lastScanFeedback,
                                onSubmitBarcode: _handleBarcodeSubmit,
                                summary: widget.controller.dailySummary,
                                onExportCsv: _handleExportCsv,
                              ),
                              Container(height: 1, color: PosColors.border),
                              Expanded(child: _buildActiveView()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildActiveView() {
    return switch (_activeTab) {
      PosNavTab.terminal => PosTerminalView(
        controller: widget.controller,
        onCheckout: _handleCheckout,
        onScanFeedback: _showScanFeedback,
      ),
      PosNavTab.inventory => InventoryView(
        controller: widget.controller,
        onRestock: _openRestockModal,
        onEditSku: (sku) => _openSkuModal(existingSku: sku),
        onNewSku: () => _openSkuModal(),
      ),
      PosNavTab.sales => SalesSummaryView(
        controller: widget.controller,
        mode: SalesSummaryMode.invoices,
        onDownloadPdf: _handleDownloadPdf,
      ),
      PosNavTab.dailySummary => SalesSummaryView(
        controller: widget.controller,
        mode: SalesSummaryMode.dailySummary,
        onDownloadPdf: _handleDownloadPdf,
      ),
    };
  }
}

class _PosSidebar extends StatelessWidget {
  const _PosSidebar({
    required this.controller,
    required this.activeTab,
    required this.onSelectTab,
    required this.onNewSku,
    this.onSignOut,
  });

  final PosController controller;
  final PosNavTab activeTab;
  final ValueChanged<PosNavTab> onSelectTab;
  final VoidCallback onNewSku;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final lowStockCount = controller.lowStockCount;

    return Container(
      color: PosColors.surfaceCharcoal,
      padding: const EdgeInsets.all(PosSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand Header
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: PosColors.emerald,
                  borderRadius: PosRadii.borderSm,
                ),
                child: const Icon(
                  Icons.point_of_sale,
                  size: 20,
                  color: PosColors.textOnAccent,
                ),
              ),
              const SizedBox(width: PosSpacing.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'POSPOD',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        color: PosColors.textPrimary,
                      ),
                    ),
                    Text(
                      'LOCAL-FIRST RETAIL',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.9,
                        color: PosColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: PosSpacing.lg),

          // Live Sync Status Pill
          SyncStatusPill(
            status: controller.syncStatus,
            detail: controller.syncStatusDetail,
            onTap: () => unawaited(controller.triggerSync()),
          ),
          const SizedBox(height: PosSpacing.md),

          // Prominent + New SKU CTA
          FilledButton.icon(
            onPressed: onNewSku,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('+ New SKU'),
          ),
          const SizedBox(height: PosSpacing.xl),

          // Navigation Section Label
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: PosSpacing.sm),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
                color: PosColors.textMuted,
              ),
            ),
          ),

          _SidebarNavItem(
            label: 'POS Terminal',
            icon: Icons.point_of_sale_outlined,
            selected: activeTab == PosNavTab.terminal,
            onTap: () => onSelectTab(PosNavTab.terminal),
          ),
          const SizedBox(height: 4),
          _SidebarNavItem(
            label: 'Inventory & Alerts',
            icon: Icons.inventory_2_outlined,
            selected: activeTab == PosNavTab.inventory,
            badgeCount: lowStockCount,
            badgeColor: PosColors.crimson,
            onTap: () => onSelectTab(PosNavTab.inventory),
          ),
          const SizedBox(height: 4),
          _SidebarNavItem(
            label: 'Sales & Invoices',
            icon: Icons.receipt_long_outlined,
            selected: activeTab == PosNavTab.sales,
            onTap: () => onSelectTab(PosNavTab.sales),
          ),
          const SizedBox(height: 4),
          _SidebarNavItem(
            label: 'Daily Summary',
            icon: Icons.insights_outlined,
            selected: activeTab == PosNavTab.dailySummary,
            onTap: () => onSelectTab(PosNavTab.dailySummary),
          ),

          const Spacer(),
          const Divider(),
          const SizedBox(height: PosSpacing.md),

          // Keyboard Shortcut Legend
          const _ShortcutLegendRow(keys: 'F2 / Ctrl+B', action: 'Focus scan'),
          const SizedBox(height: 6),
          const _ShortcutLegendRow(keys: 'Ctrl+Enter', action: 'Checkout PDF'),
          const SizedBox(height: 6),
          const _ShortcutLegendRow(keys: 'Esc', action: 'Close modal'),

          if (onSignOut != null) ...[
            const SizedBox(height: PosSpacing.md),
            OutlinedButton.icon(
              onPressed: onSignOut,
              style: OutlinedButton.styleFrom(
                foregroundColor: PosColors.textSecondary,
              ),
              icon: const Icon(Icons.logout, size: 15),
              label: const Text('Sign Out', style: TextStyle(fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
    this.badgeColor = PosColors.crimson,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: PosRadii.borderSm,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: PosSpacing.md,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected ? PosColors.emeraldTint : Colors.transparent,
          borderRadius: PosRadii.borderSm,
          border: Border.all(
            color: selected ? PosColors.emeraldBorder : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? PosColors.emerald : PosColors.textSecondary,
            ),
            const SizedBox(width: PosSpacing.md),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? PosColors.textPrimary
                      : PosColors.textSecondary,
                ),
              ),
            ),
            if (badgeCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: PosRadii.borderPill,
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: PosTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: PosColors.textOnDanger,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutLegendRow extends StatelessWidget {
  const _ShortcutLegendRow({required this.keys, required this.action});

  final String keys;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        KeyHintChip(keys),
        const SizedBox(width: PosSpacing.sm),
        Expanded(
          child: Text(
            action,
            style: const TextStyle(fontSize: 11, color: PosColors.textMuted),
          ),
        ),
      ],
    );
  }
}

class _TopCommandBar extends StatelessWidget {
  const _TopCommandBar({
    required this.showMenuButton,
    required this.onOpenDrawer,
    required this.scannerController,
    required this.scannerFocusNode,
    required this.scannerFocused,
    required this.lastScanFeedback,
    required this.onSubmitBarcode,
    required this.summary,
    required this.onExportCsv,
  });

  final bool showMenuButton;
  final VoidCallback onOpenDrawer;
  final TextEditingController scannerController;
  final FocusNode scannerFocusNode;
  final bool scannerFocused;
  final ScanResult? lastScanFeedback;
  final ValueChanged<String> onSubmitBarcode;
  final DailySummarySnapshot summary;
  final VoidCallback onExportCsv;

  @override
  Widget build(BuildContext context) {
    final feedback = lastScanFeedback;

    return Container(
      color: PosColors.surfaceCharcoal,
      padding: const EdgeInsets.symmetric(
        horizontal: PosSpacing.lg,
        vertical: PosSpacing.sm + 2,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;

          final scannerInput = AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            decoration: PosDecorations.scannerField(isFocused: scannerFocused),
            padding: const EdgeInsets.symmetric(horizontal: PosSpacing.md),
            child: Row(
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  size: 18,
                  color: scannerFocused
                      ? PosColors.cyan
                      : PosColors.textSecondary,
                ),
                const SizedBox(width: PosSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: scannerController,
                    focusNode: scannerFocusNode,
                    style: PosTypography.mono(
                      fontSize: 13,
                      color: PosColors.textPrimary,
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: onSubmitBarcode,
                    decoration: const InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: 'Scan barcode or type SKU code + Enter...',
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                if (!compact) ...[
                  const KeyHintChip('F2'),
                  const SizedBox(width: 4),
                  const KeyHintChip('Ctrl+B'),
                ],
              ],
            ),
          );

          final feedbackBanner = feedback == null
              ? null
              : Container(
                  margin: const EdgeInsets.only(top: PosSpacing.xs + 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: PosSpacing.md,
                    vertical: 5,
                  ),
                  decoration: PosDecorations.statusPill(
                    feedback.success ? PosColors.emerald : PosColors.crimson,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        feedback.success
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        size: 14,
                        color: feedback.success
                            ? PosColors.emerald
                            : PosColors.crimson,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          feedback.message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: feedback.success
                                ? PosColors.emerald
                                : PosColors.crimson,
                          ),
                        ),
                      ),
                    ],
                  ),
                );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (showMenuButton) ...[
                    IconButton(
                      tooltip: 'Open navigation',
                      onPressed: onOpenDrawer,
                      icon: const Icon(Icons.menu),
                    ),
                    const SizedBox(width: PosSpacing.sm),
                  ],
                  Expanded(child: scannerInput),
                  const SizedBox(width: PosSpacing.md),
                  if (!compact) ...[
                    RevenuePill(
                      revenue: summary.grossRevenue,
                      billsCount: summary.billsCount,
                    ),
                    const SizedBox(width: PosSpacing.sm),
                  ],
                  OutlinedButton.icon(
                    onPressed: onExportCsv,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PosColors.cyan,
                      side: BorderSide(color: PosColors.cyanBorder),
                      minimumSize: const Size(0, 38),
                    ),
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: Text(compact ? 'CSV' : 'Export CSV'),
                  ),
                ],
              ),
              if (compact) ...[
                const SizedBox(height: PosSpacing.xs + 2),
                Align(
                  alignment: Alignment.centerLeft,
                  child: RevenuePill(
                    revenue: summary.grossRevenue,
                    billsCount: summary.billsCount,
                  ),
                ),
              ],
              ?feedbackBanner,
            ],
          );
        },
      ),
    );
  }
}
