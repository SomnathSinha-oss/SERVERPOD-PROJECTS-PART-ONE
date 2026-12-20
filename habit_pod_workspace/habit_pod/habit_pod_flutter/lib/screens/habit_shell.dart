// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:habit_pod_client/habit_pod_client.dart';

import '../controllers/habit_controller.dart';
import '../services/csv_export_service.dart';
import '../theme/habit_theme.dart';
import '../widgets/completion_ring.dart';
import '../widgets/contribution_heatmap.dart';
import '../widgets/habit_check_in_card.dart';
import '../widgets/habit_form_modal.dart';
import '../widgets/habit_inspector_panel.dart';
import '../widgets/sync_status_pill.dart';

/// Responsive 3-pane HabitPod desktop/web workspace:
/// - Left Sidebar: Branding, Sync Status Pill, Today Ring, Search, Filters, Habits List
/// - Center Pane: 52-Week Contribution Heatmap & Today's Check-In Deck
/// - Right Inspector: Selected Habit Analytics, 8-Week Bar Chart, Freezes, Milestones, Notes
class HabitShell extends StatefulWidget {
  const HabitShell({
    super.key,
    required this.controller,
    this.onSignOut,
    this.accountLabel,
  });

  final HabitController controller;
  final Future<void> Function()? onSignOut;
  final String? accountLabel;

  @override
  State<HabitShell> createState() => _HabitShellState();
}

class _NewHabitIntent extends Intent {
  const _NewHabitIntent();
}

class _FocusSearchIntent extends Intent {
  const _FocusSearchIntent();
}

class _HabitShellState extends State<HabitShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.controller.searchQuery;
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateModal() async {
    final result = await showHabitFormModal(context);
    if (result != null) {
      await widget.controller.createHabit(result);
    }
  }

  Future<void> _openEditModal(Habit habit) async {
    final id = habit.id;
    if (id == null) return;
    final result = await showHabitFormModal(
      context,
      existing: habit,
      onDelete: () => widget.controller.deleteHabit(id),
    );
    if (result != null) {
      await widget.controller.updateHabit(id, result);
    }
  }

  void _focusSearch() {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 860 && !(_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
      _scaffoldKey.currentState?.openDrawer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchFocusNode.requestFocus();
        _searchController.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _searchController.text.length,
        );
      });
      return;
    }
    _searchFocusNode.requestFocus();
    _searchController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchController.text.length,
    );
  }

  void _clearFilters() {
    _searchController.clear();
    widget.controller.setSearchQuery('');
    widget.controller.setCategory(HabitCategories.all);
  }

  Future<void> _exportCsv() async {
    final downloaded = await CsvExportService.exportToDownload(
      widget.controller,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          downloaded
              ? 'Exported habitpod_export_${widget.controller.todayKey}.csv (UTF-8 BOM)'
              : 'CSV export is available on Flutter Web.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.keyN, control: true):
            _NewHabitIntent(),
        SingleActivator(LogicalKeyboardKey.keyN, meta: true): _NewHabitIntent(),
        SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _FocusSearchIntent(),
        SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _FocusSearchIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _NewHabitIntent: CallbackAction<_NewHabitIntent>(
            onInvoke: (_) {
              _openCreateModal();
              return null;
            },
          ),
          _FocusSearchIntent: CallbackAction<_FocusSearchIntent>(
            onInvoke: (_) {
              _focusSearch();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final width = MediaQuery.sizeOf(context).width;
              final showLeftPane = width >= 860;
              final showRightPane = width >= 1200;

              final sidebar = _LeftSidebar(
                controller: widget.controller,
                searchController: _searchController,
                searchFocusNode: _searchFocusNode,
                onNewHabit: _openCreateModal,
                onClearFilters: _clearFilters,
                onSignOut: widget.onSignOut,
                accountLabel: widget.accountLabel,
                onHabitTap: (id) {
                  widget.controller.selectHabit(id);
                  if (!showLeftPane) {
                    Navigator.of(context).maybePop();
                  }
                },
              );

              final selectedHabit = widget.controller.selectedHabit;
              final inspector = HabitInspectorPanel(
                habit: selectedHabit,
                analytics: selectedHabit != null
                    ? widget.controller.analyticsFor(selectedHabit)
                    : null,
                onEditHabit: () {
                  if (selectedHabit != null) _openEditModal(selectedHabit);
                },
              );

              final center = _CenterPane(
                controller: widget.controller,
                showMenuButton: !showLeftPane,
                showInspectorButton: !showRightPane,
                onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
                onOpenInspector: () =>
                    _scaffoldKey.currentState?.openEndDrawer(),
                onNewHabit: _openCreateModal,
                onClearFilters: _clearFilters,
                onExportCsv: _exportCsv,
                onEditHabit: _openEditModal,
              );

              return Scaffold(
                key: _scaffoldKey,
                backgroundColor: HabitPalette.background,
                drawer: showLeftPane
                    ? null
                    : Drawer(
                        width: 300,
                        backgroundColor: HabitPalette.surface,
                        child: SafeArea(child: sidebar),
                      ),
                endDrawer: showRightPane
                    ? null
                    : Drawer(
                        width: 332,
                        backgroundColor: HabitPalette.surface,
                        child: SafeArea(child: inspector),
                      ),
                body: SafeArea(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (showLeftPane) ...<Widget>[
                        SizedBox(width: 296, child: sidebar),
                        const VerticalDivider(width: 1),
                      ],
                      Expanded(child: center),
                      if (showRightPane) ...<Widget>[
                        const VerticalDivider(width: 1),
                        SizedBox(width: 328, child: inspector),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LeftSidebar extends StatelessWidget {
  const _LeftSidebar({
    required this.controller,
    required this.searchController,
    required this.searchFocusNode,
    required this.onNewHabit,
    required this.onClearFilters,
    required this.onHabitTap,
    this.onSignOut,
    this.accountLabel,
  });

  final HabitController controller;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final VoidCallback onNewHabit;
  final VoidCallback onClearFilters;
  final ValueChanged<UuidValue> onHabitTap;
  final Future<void> Function()? onSignOut;
  final String? accountLabel;

  @override
  Widget build(BuildContext context) {
    final habits = controller.filteredHabits;
    final selectedId = controller.selectedHabit?.id;

    return Container(
      color: HabitPalette.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Brand + Sync Status Pill
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: HabitPalette.heatmapLevel1,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: HabitPalette.emerald.withValues(alpha: 0.65),
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.grid_view_rounded,
                        size: 15,
                        color: HabitPalette.emerald,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'HabitPod',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SyncStatusPill(
                      status: controller.syncStatus,
                      onTap: controller.triggerSync,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: onNewHabit,
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Text('New Habit'),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: HabitPalette.background.withValues(
                            alpha: 0.28,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '⌘N',
                          style: HabitMetricsText.caption(
                            color: HabitPalette.background,
                          ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Today's completion ring
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CompletionRingCard(
              completed: controller.completedTodayCount,
              total: controller.scheduledTodayCount,
              bestStreak: controller.bestActiveStreak,
            ),
          ),
          const SizedBox(height: 12),

          // Search input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: searchController,
              focusNode: searchFocusNode,
              onChanged: controller.setSearchQuery,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 13,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Search habits…',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 16,
                  color: HabitPalette.textMuted,
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          searchController.clear();
                          controller.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close_rounded, size: 15),
                        color: HabitPalette.textMuted,
                      )
                    : Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            '⌘K',
                            style: HabitMetricsText.caption(
                              color: HabitPalette.textMuted,
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Category filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: HabitCategories.filters.map((category) {
                final selected = controller.selectedCategory == category;
                return InkWell(
                  onTap: () => controller.setCategory(category),
                  borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? HabitPalette.heatmapLevel1
                          : HabitPalette.background,
                      borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
                      border: Border.all(
                        color: selected
                            ? HabitPalette.emerald.withValues(alpha: 0.6)
                            : HabitPalette.border,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      category,
                      style:
                          HabitMetricsText.caption(
                            color: selected
                                ? HabitPalette.emerald
                                : HabitPalette.textSecondary,
                          ).copyWith(
                            fontSize: 10.5,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),

          // Selectable habit list
          Expanded(
            child: habits.isEmpty
                ? _SidebarEmptyState(
                    isArchivedView:
                        controller.selectedCategory == HabitCategories.archived,
                    hasSearchOrFilter:
                        controller.searchQuery.trim().isNotEmpty ||
                        controller.selectedCategory != HabitCategories.all,
                    onClearFilters: onClearFilters,
                    onNewHabit: onNewHabit,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: habits.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      final analytics = controller.analyticsFor(habit);
                      final isSelected = habit.id == selectedId;
                      final accent = HabitPalette.parseHex(habit.colorHex);
                      final todayEntry = controller.checkInFor(
                        habit.id!,
                        controller.today,
                      );
                      final doneToday =
                          (todayEntry?.completedCount ?? 0) >=
                          HabitDates.dailyTarget(habit);

                      return _SidebarHabitTile(
                        habit: habit,
                        accent: accent,
                        currentStreak: analytics.currentStreak,
                        isSelected: isSelected,
                        doneToday: doneToday,
                        onTap: () => onHabitTap(habit.id!),
                      );
                    },
                  ),
          ),
          if (onSignOut != null) ...<Widget>[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 15,
                    color: HabitPalette.textMuted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      accountLabel ?? 'Local SQLite Vault',
                      overflow: TextOverflow.ellipsis,
                      style: HabitMetricsText.caption(
                        color: HabitPalette.textSecondary,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onSignOut,
                    style: TextButton.styleFrom(
                      foregroundColor: HabitPalette.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 14),
                    label: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SidebarHabitTile extends StatelessWidget {
  const _SidebarHabitTile({
    required this.habit,
    required this.accent,
    required this.currentStreak,
    required this.isSelected,
    required this.doneToday,
    required this.onTap,
  });

  final Habit habit;
  final Color accent;
  final int currentStreak;
  final bool isSelected;
  final bool doneToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? HabitPalette.surfaceElevated : Colors.transparent,
      borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HabitTheme.radiusSm),
            border: Border.all(
              color: isSelected
                  ? accent.withValues(alpha: 0.55)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: doneToday ? accent : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: accent, width: 1.8),
                  boxShadow: doneToday
                      ? <BoxShadow>[
                          BoxShadow(
                            color: accent.withValues(alpha: 0.55),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      HabitDates.scheduleBadge(habit),
                      style: HabitMetricsText.caption(
                        color: HabitPalette.textMuted,
                      ).copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 13,
                    color: currentStreak > 0 ? accent : HabitPalette.textMuted,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '$currentStreak',
                    style: HabitMetricsText.caption(
                      color: currentStreak > 0
                          ? HabitPalette.textPrimary
                          : HabitPalette.textMuted,
                    ).copyWith(fontWeight: FontWeight.w700),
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

class _SidebarEmptyState extends StatelessWidget {
  const _SidebarEmptyState({
    required this.isArchivedView,
    required this.hasSearchOrFilter,
    required this.onClearFilters,
    required this.onNewHabit,
  });

  final bool isArchivedView;
  final bool hasSearchOrFilter;
  final VoidCallback onClearFilters;
  final VoidCallback onNewHabit;

  @override
  Widget build(BuildContext context) {
    final title = isArchivedView
        ? 'No archived habits.'
        : hasSearchOrFilter
        ? 'No habits match your filter.'
        : 'No habits yet.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              isArchivedView
                  ? Icons.inventory_2_outlined
                  : hasSearchOrFilter
                  ? Icons.search_off_rounded
                  : Icons.add_task_rounded,
              size: 28,
              color: HabitPalette.textMuted,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            if (isArchivedView || hasSearchOrFilter)
              OutlinedButton(
                onPressed: onClearFilters,
                child: Text(
                  isArchivedView ? 'View active habits' : 'Clear filters',
                ),
              )
            else
              FilledButton.icon(
                onPressed: onNewHabit,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('New Habit'),
              ),
          ],
        ),
      ),
    );
  }
}

class _CenterPane extends StatelessWidget {
  const _CenterPane({
    required this.controller,
    required this.showMenuButton,
    required this.showInspectorButton,
    required this.onOpenMenu,
    required this.onOpenInspector,
    required this.onNewHabit,
    required this.onClearFilters,
    required this.onExportCsv,
    required this.onEditHabit,
  });

  final HabitController controller;
  final bool showMenuButton;
  final bool showInspectorButton;
  final VoidCallback onOpenMenu;
  final VoidCallback onOpenInspector;
  final VoidCallback onNewHabit;
  final VoidCallback onClearFilters;
  final VoidCallback onExportCsv;
  final ValueChanged<Habit> onEditHabit;

  @override
  Widget build(BuildContext context) {
    final selectedHabit = controller.selectedHabit;
    final heatmapDays = controller.buildHeatmapDays(
      isolateToSelected: controller.isolateHeatmapToSelected,
    );
    final deckHabits = controller.selectedCategory == HabitCategories.archived
        ? controller.filteredHabits
        : controller.todayHabits;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Top header bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: const BoxDecoration(
            color: HabitPalette.background,
            border: Border(bottom: HabitTheme.hairlineBorder),
          ),
          child: Row(
            children: <Widget>[
              if (showMenuButton) ...<Widget>[
                IconButton(
                  tooltip: 'Habits & sync menu',
                  onPressed: onOpenMenu,
                  icon: const Icon(Icons.menu_rounded, size: 20),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      controller.selectedCategory == HabitCategories.archived
                          ? 'Archived Habits'
                          : 'Today\'s Check-In Deck',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${HabitDates.formatTooltipDate(controller.today)} • ${controller.completedTodayCount}/${controller.scheduledTodayCount} scheduled habits complete',
                      style: HabitMetricsText.caption(
                        color: HabitPalette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: 'Export habits & check-ins as UTF-8 BOM CSV',
                child: OutlinedButton.icon(
                  onPressed: onExportCsv,
                  icon: const Icon(Icons.download_rounded, size: 16),
                  label: const Text('Export CSV'),
                ),
              ),
              if (showInspectorButton) ...<Widget>[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onOpenInspector,
                  icon: const Icon(Icons.insights_rounded, size: 16),
                  label: const Text('Analytics'),
                ),
              ],
            ],
          ),
        ),

        // Scrollable workspace body
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              ContributionHeatmap(
                days: heatmapDays,
                today: controller.today,
                isolateToSelected: controller.isolateHeatmapToSelected,
                selectedHabitTitle: selectedHabit?.title,
                selectedHabitColor: selectedHabit != null
                    ? HabitPalette.parseHex(selectedHabit.colorHex)
                    : null,
                onToggleIsolate: controller.setIsolateHeatmap,
                onDayTap: (date) {
                  if (selectedHabit?.id != null) {
                    controller.toggleCheckIn(selectedHabit!.id!, date);
                  }
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Text(
                    controller.selectedCategory == HabitCategories.archived
                        ? 'Archived (${deckHabits.length})'
                        : 'Scheduled Today (${deckHabits.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Text(
                    'Click square or 7-day strip to log',
                    style: HabitMetricsText.caption(
                      color: HabitPalette.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (deckHabits.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: HabitTheme.cardDecoration(),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        controller.selectedCategory == HabitCategories.archived
                            ? Icons.inventory_2_outlined
                            : Icons.event_available_rounded,
                        size: 32,
                        color: HabitPalette.textMuted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        controller.selectedCategory == HabitCategories.archived
                            ? 'No archived habits yet.'
                            : 'No habits scheduled here yet.',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.selectedCategory == HabitCategories.archived
                            ? 'Archived habits appear here while preserving their history.'
                            : 'Create a habit with Ctrl/Cmd+N to start building streaks.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      if (controller.selectedCategory ==
                          HabitCategories.archived)
                        OutlinedButton(
                          onPressed: onClearFilters,
                          child: const Text('View active habits'),
                        )
                      else
                        FilledButton.icon(
                          onPressed: onNewHabit,
                          icon: const Icon(Icons.add_rounded, size: 17),
                          label: const Text('New Habit'),
                        ),
                    ],
                  ),
                )
              else
                for (final habit in deckHabits) ...<Widget>[
                  HabitCheckInCard(
                    habit: habit,
                    analytics: controller.analyticsFor(habit),
                    today: controller.today,
                    isSelected: habit.id == selectedHabit?.id,
                    todayCheckIn: controller.checkInFor(
                      habit.id!,
                      controller.today,
                    ),
                    checkInForDate: (date) =>
                        controller.checkInFor(habit.id!, date),
                    onSelect: () => controller.selectHabit(habit.id),
                    onToggleDay: (date) =>
                        controller.toggleCheckIn(habit.id!, date),
                    onIncrement: () => controller.incrementCheckIn(
                      habit.id!,
                      controller.today,
                    ),
                    onDecrement: () => controller.decrementCheckIn(
                      habit.id!,
                      controller.today,
                    ),
                    onToggleFreeze: () =>
                        controller.toggleFreeze(habit.id!, controller.today),
                    onSaveNote: (note) => controller.updateNote(
                      habit.id!,
                      controller.today,
                      note,
                    ),
                    onEdit: () => onEditHabit(habit),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ],
    );
  }
}
