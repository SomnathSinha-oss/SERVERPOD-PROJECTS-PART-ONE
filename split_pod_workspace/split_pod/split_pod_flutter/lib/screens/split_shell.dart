// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../controllers/split_pod_controller.dart';
import '../models/split_types.dart';
import '../services/csv_exporter.dart';
import '../theme/split_theme.dart';
import '../widgets/expense_feed_pane.dart';
import '../widgets/expense_modal.dart';
import '../widgets/group_modals.dart';
import '../widgets/left_sidebar.dart';
import '../widgets/receipt_preview_drawer.dart';
import '../widgets/right_inspector_panel.dart';

class _AddExpenseIntent extends Intent {
  const _AddExpenseIntent();
}

class _QuickSearchIntent extends Intent {
  const _QuickSearchIntent();
}

/// Responsive 3-Pane Desktop/Web Splitwise-style workspace for SplitPod.
///
/// - Desktop (>= 1160px): Left Sidebar | Center Feed (+ optional Receipt Drawer) | Right Debt Inspector
/// - Tablet (760–1159px): Left Sidebar | Center Feed (Right Inspector opens as endDrawer)
/// - Mobile (< 760px): Full-width Center Feed (Groups & Inspector open as drawers)
class SplitShell extends StatefulWidget {
  const SplitShell({
    super.key,
    required this.controller,
    this.onSignOut,
  });

  final SplitPodController controller;
  final VoidCallback? onSignOut;

  @override
  State<SplitShell> createState() => _SplitShellState();
}

class _SplitShellState extends State<SplitShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _sidebarSearchCtrl = TextEditingController();
  String _sidebarSearch = '';
  UuidValue? _previewExpenseId;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant SplitShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _sidebarSearchCtrl.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _openCreateGroup() async {
    await showCreateGroupModal(context, widget.controller);
  }

  Future<void> _openAddMember(ExpenseGroup group) async {
    await showAddMemberModal(context, widget.controller, group);
  }

  Future<void> _openExpenseModal({
    ExpenseGroup? group,
    Expense? existing,
  }) async {
    final targetGroup = group ?? widget.controller.selectedGroup;
    if (targetGroup == null) {
      await _openCreateGroup();
      return;
    }
    await showExpenseModal(
      context,
      controller: widget.controller,
      group: targetGroup,
      existingExpense: existing,
    );
  }

  Future<void> _openSettleUp({
    required ExpenseGroup group,
    SimplifiedDebt? presetDebt,
  }) async {
    await showSettleUpModal(
      context,
      controller: widget.controller,
      group: group,
      presetDebt: presetDebt,
    );
  }

  Future<void> _confirmDeleteGroup(ExpenseGroup group) async {
    final id = group.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Group?'),
        content: Text(
          'This removes "${group.name}" along with its members, expenses, splits, and settlements.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SplitColors.crimson,
              foregroundColor: SplitColors.textPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.controller.deleteGroup(id);
      if (mounted) setState(() => _previewExpenseId = null);
    }
  }

  Future<void> _confirmRemoveMember(GroupMember member) async {
    final id = member.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Member?'),
        content: Text(
          'Removing "${member.displayName}" will also cascade-remove their related expenses, splits, and settlements.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SplitColors.crimson,
              foregroundColor: SplitColors.textPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.controller.removeMember(id);
    }
  }

  void _exportGroupCsv(ExpenseGroup group) {
    final groupId = group.id;
    if (groupId == null) return;
    final members = widget.controller.membersForGroup(groupId);
    final expenses = widget.controller.expensesForGroup(groupId);
    final settlements = widget.controller.settlementsForGroup(groupId);
    final summary = widget.controller.balanceSummaryForGroup(groupId);

    final downloaded = exportGroupCsvSummary(
      group: group,
      members: members,
      expenses: expenses,
      settlements: settlements,
      summary: summary,
    );
    final filename = csvFilenameForGroup(group);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          downloaded
              ? 'Exported $filename'
              : 'CSV export prepared ($filename) — browser download requires Web.',
        ),
      ),
    );
  }

  Future<void> _openQuickSearch() async {
    final picked = await showQuickSearchModal(context, widget.controller);
    if (picked == null || !mounted) return;
    final groupId = picked.group.id;
    if (groupId != null) {
      widget.controller.selectGroup(groupId);
    }
    setState(() {
      _previewExpenseId = picked.expense?.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final group = controller.selectedGroup;
    final groupId = group?.id;
    final members = groupId == null
        ? const <GroupMember>[]
        : controller.membersForGroup(groupId);
    final membersById = <UuidValue, GroupMember>{
      for (final m in members)
        if (m.id != null) m.id!: m,
    };
    final activeMember = groupId == null
        ? null
        : controller.activeMemberForGroup(groupId);
    final feed = groupId == null
        ? const <FeedEntry>[]
        : controller.feedForGroup(groupId);
    final summary = groupId == null
        ? const GroupBalanceSummary(
            memberBalances: {},
            simplifiedDebts: [],
            totalSpentCents: 0,
            activeMemberNetCents: 0,
          )
        : controller.balanceSummaryForGroup(groupId);

    // Resolve receipt preview entry if open.
    ExpenseFeedEntry? previewEntry;
    if (_previewExpenseId != null) {
      for (final entry in feed) {
        if (entry is ExpenseFeedEntry &&
            entry.expense.id == _previewExpenseId) {
          previewEntry = entry;
          break;
        }
      }
    }

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        const SingleActivator(LogicalKeyboardKey.keyE, control: true):
            const _AddExpenseIntent(),
        const SingleActivator(LogicalKeyboardKey.keyE, meta: true):
            const _AddExpenseIntent(),
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            const _QuickSearchIntent(),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            const _QuickSearchIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _AddExpenseIntent: CallbackAction<_AddExpenseIntent>(
            onInvoke: (_) {
              _openExpenseModal();
              return null;
            },
          ),
          _QuickSearchIntent: CallbackAction<_QuickSearchIntent>(
            onInvoke: (_) {
              _openQuickSearch();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isDesktop = width >= 1160;
              final isTablet = width >= 760 && width < 1160;

              final sidebar = LeftSidebar(
                controller: controller,
                searchController: _sidebarSearchCtrl,
                searchQuery: _sidebarSearch,
                onSearchChanged: (v) => setState(() => _sidebarSearch = v),
                onCreateGroup: _openCreateGroup,
                onOpenQuickSearch: _openQuickSearch,
                onDeleteGroup: _confirmDeleteGroup,
                onSignOut: widget.onSignOut,
                onGroupSelected: (picked) {
                  final id = picked.id;
                  if (id != null) controller.selectGroup(id);
                  setState(() => _previewExpenseId = null);
                  if (!isDesktop && !isTablet) {
                    Navigator.of(context).maybePop();
                  }
                },
              );

              final inspector = group == null
                  ? const SizedBox.shrink()
                  : RightInspectorPanel(
                      group: group,
                      members: members,
                      summary: summary,
                      onSettleDebt: (debt) =>
                          _openSettleUp(group: group, presetDebt: debt),
                    );

              final center = group == null
                  ? _EmptyGroupsState(onCreateGroup: _openCreateGroup)
                  : ExpenseFeedPane(
                      group: group,
                      members: members,
                      feedEntries: feed,
                      activeMemberId: activeMember?.id,
                      selectedPreviewExpenseId: _previewExpenseId,
                      onAddMember: () => _openAddMember(group),
                      onAddExpense: () => _openExpenseModal(group: group),
                      onSettleUp: () => _openSettleUp(group: group),
                      onExportCsv: () => _exportGroupCsv(group),
                      onRemoveMember: _confirmRemoveMember,
                      onEditExpense: (expense) =>
                          _openExpenseModal(group: group, existing: expense),
                      onPreviewReceipt: (entry) {
                        setState(() {
                          _previewExpenseId =
                              _previewExpenseId == entry.expense.id
                              ? null
                              : entry.expense.id;
                        });
                      },
                      onOpenGroupsDrawer: isDesktop || isTablet
                          ? null
                          : () => _scaffoldKey.currentState?.openDrawer(),
                      onOpenInspectorDrawer: isDesktop
                          ? null
                          : () => _scaffoldKey.currentState?.openEndDrawer(),
                    );

              return Scaffold(
                key: _scaffoldKey,
                drawer: isDesktop || isTablet
                    ? null
                    : Drawer(
                        width: 300,
                        backgroundColor: SplitColors.surfaceRecessed,
                        child: SafeArea(child: sidebar),
                      ),
                endDrawer: isDesktop || group == null
                    ? null
                    : Drawer(
                        width: 356,
                        backgroundColor: SplitColors.surfaceRecessed,
                        child: SafeArea(child: inspector),
                      ),
                body: Row(
                  children: [
                    if (isDesktop || isTablet) ...[
                      SizedBox(width: 288, child: sidebar),
                      const VerticalDivider(width: 1),
                    ],
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(child: center),
                          if (previewEntry != null && group != null)
                            Positioned(
                              top: 0,
                              bottom: 0,
                              right: 0,
                              child: Material(
                                elevation: 16,
                                color: Colors.transparent,
                                child: ReceiptPreviewDrawer(
                                  expense: previewEntry.expense,
                                  splits: previewEntry.splits,
                                  membersById: membersById,
                                  currencyCode: group.currencyCode,
                                  onClose: () =>
                                      setState(() => _previewExpenseId = null),
                                  onEdit: () => _openExpenseModal(
                                    group: group,
                                    existing: previewEntry!.expense,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (isDesktop && group != null) ...[
                      const VerticalDivider(width: 1),
                      SizedBox(width: 356, child: inspector),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyGroupsState extends StatelessWidget {
  const _EmptyGroupsState({required this.onCreateGroup});

  final VoidCallback onCreateGroup;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: SplitColors.obsidian,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: SplitColors.emeraldSoft,
              borderRadius: SplitRadii.cardRadius,
              border: Border.all(color: SplitColors.emeraldBorder),
            ),
            child: const Icon(
              Icons.groups_2_rounded,
              color: SplitColors.emerald,
              size: 28,
            ),
          ),
          const SizedBox(height: SplitSpacing.md),
          Text(
            'Welcome to SplitPod',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: SplitSpacing.xs),
          Text(
            'Create your first offline-first group to log bills and simplify debts.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: SplitSpacing.md),
          ElevatedButton.icon(
            onPressed: onCreateGroup,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Create First Group'),
          ),
        ],
      ),
    );
  }
}
