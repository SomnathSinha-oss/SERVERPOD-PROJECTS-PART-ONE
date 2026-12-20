// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study_pod_client/study_pod_client.dart';

import '../controllers/study_controller.dart';
import '../theme/study_theme.dart';
import '../utils/csv_downloader.dart';
import '../utils/formatters.dart';
import '../widgets/doubt_feed_view.dart';
import '../widgets/latex_cheat_sheet_view.dart';
import '../widgets/reputation_board_view.dart';

/// Responsive, keyboard-driven Flutter Web workspace shell for StudyPod.
class StudyShell extends StatefulWidget {
  const StudyShell({
    super.key,
    required this.controller,
    this.onSignOut,
  });

  final StudyController controller;
  final VoidCallback? onSignOut;

  @override
  State<StudyShell> createState() => _StudyShellState();
}

class _StudyShellState extends State<StudyShell> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  StudyNavTab _activeTab = StudyNavTab.feed;
  String? _selectedSubject; // null => All Subjects
  bool _resolvedOnly = false;
  DoubtSortOrder _sortOrder = DoubtSortOrder.newest;
  UuidValue? _selectedQuestionId;
  bool _isAskModalOpen = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleGlobalKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKeyEvent);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  bool _isTypingInTextField() {
    final primaryContext = FocusManager.instance.primaryFocus?.context;
    if (primaryContext == null) return false;
    if (primaryContext.widget is EditableText) return true;
    return primaryContext.findAncestorStateOfType<EditableTextState>() != null;
  }

  bool _handleGlobalKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;

    final keyboard = HardwareKeyboard.instance;
    final ctrlOrMeta = keyboard.isControlPressed || keyboard.isMetaPressed;
    final key = event.logicalKey;

    // Ctrl+K / Cmd+K -> focus search bar
    if (ctrlOrMeta && key == LogicalKeyboardKey.keyK) {
      if (Navigator.of(context).canPop()) return false;
      _focusSearch();
      return true;
    }

    // Ctrl+N / Cmd+N -> open Ask Doubt modal
    if (ctrlOrMeta && key == LogicalKeyboardKey.keyN) {
      if (!_isAskModalOpen) {
        _openAskDoubtModal();
        return true;
      }
      return false;
    }

    // Esc -> let open dialogs pop first, otherwise return to Doubt Feed
    if (key == LogicalKeyboardKey.escape) {
      if (Navigator.of(context).canPop()) return false;
      if (_searchFocusNode.hasFocus) {
        _searchFocusNode.unfocus();
        return true;
      }
      if (_selectedQuestionId != null || _activeTab != StudyNavTab.feed) {
        setState(() {
          _selectedQuestionId = null;
          _activeTab = StudyNavTab.feed;
        });
        return true;
      }
      return false;
    }

    // Plain 'A' (only when NOT typing in an EditableText and no modal open)
    if (!ctrlOrMeta &&
        !keyboard.isAltPressed &&
        key == LogicalKeyboardKey.keyA &&
        !_isTypingInTextField() &&
        !_isAskModalOpen &&
        !Navigator.of(context).canPop()) {
      _openAskDoubtModal();
      return true;
    }

    return false;
  }

  void _focusSearch() {
    if (_activeTab == StudyNavTab.reputation ||
        _activeTab == StudyNavTab.cheatsheet) {
      setState(() {
        _activeTab = StudyNavTab.feed;
        _selectedQuestionId = null;
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _searchFocusNode.requestFocus();
      _searchController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _searchController.text.length,
      );
    });
  }

  Future<void> _openAskDoubtModal() async {
    if (_isAskModalOpen) return;
    _isAskModalOpen = true;
    try {
      final created = await showAskDoubtDialog(
        context: context,
        controller: widget.controller,
        initialSubject: _selectedSubject,
      );
      if (created != null && mounted) {
        setState(() {
          _activeTab = StudyNavTab.feed;
          _selectedQuestionId = created.id;
        });
      }
    } finally {
      _isAskModalOpen = false;
    }
  }

  List<DoubtQuestion> _filteredQuestions(StudyController controller) {
    final query = _searchController.text.trim().toLowerCase();

    final list = controller.questions.where((q) {
      if (_activeTab == StudyNavTab.unanswered && q.isResolved) return false;
      if (_resolvedOnly && !q.isResolved) return false;
      if (_selectedSubject != null && q.subjectTag != _selectedSubject) {
        return false;
      }
      if (query.isNotEmpty) {
        final author = controller.memberById(q.authorId);
        final haystack = [
          q.title,
          q.bodyMarkdown,
          q.subjectTag,
          q.tags,
          author?.displayName ?? '',
          author?.handle ?? '',
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sortOrder) {
      case DoubtSortOrder.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case DoubtSortOrder.mostVoted:
        list.sort((a, b) {
          final cmp = b.voteScore.compareTo(a.voteScore);
          return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
        });
      case DoubtSortOrder.unresolvedFirst:
        list.sort((a, b) {
          if (a.isResolved != b.isResolved) return a.isResolved ? 1 : -1;
          final cmp = b.voteScore.compareTo(a.voteScore);
          return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
        });
    }

    return list;
  }

  bool get _hasActiveFilters =>
      _selectedSubject != null ||
      _resolvedOnly ||
      _searchController.text.trim().isNotEmpty;

  void _resetFilters() {
    setState(() {
      _selectedSubject = null;
      _resolvedOnly = false;
      _searchController.clear();
    });
  }

  Future<void> _exportCsv(List<DoubtQuestion> filtered) async {
    final csv = widget.controller.exportDoubtsCsv(filtered);
    final downloaded = await downloadCsvFile(
      filename: 'studypod_doubts_archive.csv',
      csvContent: csv,
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    final message = downloaded
        ? 'Downloaded studypod_doubts_archive.csv (${filtered.length} doubts, UTF-8 BOM).'
        : 'Exported ${filtered.length} doubts as UTF-8 BOM CSV (copied to clipboard).';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'Preview',
          textColor: StudyColors.cyan,
          onPressed: () => _showCsvPreviewDialog(csv, filtered.length),
        ),
      ),
    );
  }

  Future<void> _showCsvPreviewDialog(String csv, int count) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('CSV Export ($count doubts)'),
        content: SizedBox(
          width: 680,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(
              csv,
              style: StudyTypography.monoCode(
                color: StudyColors.textPrimary,
                fontSize: 12,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _selectTab(StudyNavTab tab) {
    setState(() {
      _activeTab = tab;
      _selectedQuestionId = null;
    });
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  void _openQuestion(DoubtQuestion q) {
    setState(() {
      _selectedQuestionId = q.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final filtered = _filteredQuestions(controller);
        final selectedQuestion = _selectedQuestionId != null
            ? controller.questionById(_selectedQuestionId!)
            : null;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 960;

            final sidebar = _StudySidebar(
              controller: controller,
              activeTab: _activeTab,
              selectedSubject: _selectedSubject,
              resolvedOnly: _resolvedOnly,
              onSelectTab: _selectTab,
              onSelectAllSubjects: () {
                setState(() {
                  _selectedSubject = null;
                  _resolvedOnly = false;
                  _activeTab = _activeTab == StudyNavTab.unanswered
                      ? StudyNavTab.unanswered
                      : StudyNavTab.feed;
                  _selectedQuestionId = null;
                });
                if (!isDesktop &&
                    (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
                  Navigator.of(context).pop();
                }
              },
              onToggleResolvedOnly: () {
                setState(() {
                  _resolvedOnly = !_resolvedOnly;
                  if (_resolvedOnly && _activeTab == StudyNavTab.unanswered) {
                    _activeTab = StudyNavTab.feed;
                  }
                  _selectedQuestionId = null;
                });
                if (!isDesktop &&
                    (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
                  Navigator.of(context).pop();
                }
              },
              onToggleSubject: (subject) {
                setState(() {
                  _selectedSubject = _selectedSubject == subject
                      ? null
                      : subject;
                  if (_activeTab == StudyNavTab.reputation ||
                      _activeTab == StudyNavTab.cheatsheet) {
                    _activeTab = StudyNavTab.feed;
                  }
                  _selectedQuestionId = null;
                });
                if (!isDesktop &&
                    (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
                  Navigator.of(context).pop();
                }
              },
              onAskDoubt: () {
                if (!isDesktop &&
                    (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
                  Navigator.of(context).pop();
                }
                _openAskDoubtModal();
              },
              onSignOut: widget.onSignOut,
            );

            final mainContent = switch (selectedQuestion != null) {
              true => DoubtDetailView(
                controller: controller,
                question: selectedQuestion!,
                onBack: () => setState(() => _selectedQuestionId = null),
              ),
              false => switch (_activeTab) {
                StudyNavTab.feed => DoubtFeedView(
                  controller: controller,
                  questions: filtered,
                  heading:
                      _selectedSubject ??
                      (_resolvedOnly ? 'Resolved Doubts' : 'Doubt Feed'),
                  hasActiveFilters: _hasActiveFilters,
                  onResetFilters: _resetFilters,
                  onOpenQuestion: _openQuestion,
                  onAskDoubt: _openAskDoubtModal,
                ),
                StudyNavTab.unanswered => DoubtFeedView(
                  controller: controller,
                  questions: filtered,
                  heading: 'Unanswered Doubts',
                  hasActiveFilters: _hasActiveFilters,
                  onResetFilters: _resetFilters,
                  onOpenQuestion: _openQuestion,
                  onAskDoubt: _openAskDoubtModal,
                ),
                StudyNavTab.reputation => ReputationBoardView(
                  controller: controller,
                  onOpenQuestion: (q) => setState(() {
                    _activeTab = StudyNavTab.feed;
                    _selectedQuestionId = q.id;
                  }),
                ),
                StudyNavTab.cheatsheet => const LatexCheatSheetView(),
              },
            };

            return Scaffold(
              key: _scaffoldKey,
              backgroundColor: StudyColors.canvas,
              drawer: isDesktop
                  ? null
                  : Drawer(
                      width: 280,
                      backgroundColor: StudyColors.surface,
                      shape: const RoundedRectangleBorder(),
                      child: SafeArea(child: sidebar),
                    ),
              body: SafeArea(
                child: Row(
                  children: [
                    if (isDesktop)
                      SizedBox(
                        width: 272,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: StudyColors.surface,
                            border: Border(
                              right: BorderSide(
                                color: StudyColors.border,
                                width: 1,
                              ),
                            ),
                          ),
                          child: sidebar,
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _TopToolbar(
                            showMenuButton: !isDesktop,
                            onMenuTap: () =>
                                _scaffoldKey.currentState?.openDrawer(),
                            searchController: _searchController,
                            searchFocusNode: _searchFocusNode,
                            onSearchChanged: (_) => setState(() {
                              if (_selectedQuestionId != null) {
                                _selectedQuestionId = null;
                              }
                            }),
                            sortOrder: _sortOrder,
                            onSortChanged: (order) =>
                                setState(() => _sortOrder = order),
                            onExportCsv: () => _exportCsv(filtered),
                          ),
                          Expanded(child: mainContent),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _StudySidebar extends StatelessWidget {
  const _StudySidebar({
    required this.controller,
    required this.activeTab,
    required this.selectedSubject,
    required this.resolvedOnly,
    required this.onSelectTab,
    required this.onSelectAllSubjects,
    required this.onToggleResolvedOnly,
    required this.onToggleSubject,
    required this.onAskDoubt,
    this.onSignOut,
  });

  final StudyController controller;
  final StudyNavTab activeTab;
  final String? selectedSubject;
  final bool resolvedOnly;
  final ValueChanged<StudyNavTab> onSelectTab;
  final VoidCallback onSelectAllSubjects;
  final VoidCallback onToggleResolvedOnly;
  final ValueChanged<String> onToggleSubject;
  final VoidCallback onAskDoubt;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final activeMember = controller.activeMember;
    final members = controller.members;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Brand & Sync status pill
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: StudyDecorations.pill(
                      backgroundColor: StudyColors.cyanTint,
                      borderColor: StudyColors.cyanBorder,
                      radius: StudyRadii.sm,
                    ),
                    child: Text(
                      'Σ',
                      style: StudyTypography.voteCount(
                        color: StudyColors.cyan,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'StudyPod',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontSize: 16, letterSpacing: -0.2),
                        ),
                        Text(
                          'LOCAL-FIRST Q&A',
                          style: StudyTypography.badge(
                            color: StudyColors.textMuted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _SyncStatusPill(
                state: controller.syncState,
                lastSyncedAt: controller.lastSyncedAt,
                onTap: controller.triggerSync,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Active Member Switcher + Ask Doubt CTA
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ACTIVE PEER',
                style: StudyTypography.badge(
                  color: StudyColors.textMuted,
                  fontSize: 9.5,
                ),
              ),
              const SizedBox(height: 6),
              if (members.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: StudyDecorations.panel(
                    color: StudyColors.canvas,
                    borderColor: StudyColors.border,
                    radius: StudyRadii.sm,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<UuidValue>(
                      value: activeMember?.id,
                      isExpanded: true,
                      dropdownColor: StudyColors.surfaceElevated,
                      icon: const Icon(
                        Icons.unfold_more_rounded,
                        size: 16,
                        color: StudyColors.textMuted,
                      ),
                      items: [
                        for (final m in members)
                          DropdownMenuItem(
                            value: m.id,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    m.displayName,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: StudyColors.textPrimary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${m.reputationPoints}',
                                  style: StudyTypography.reputation(
                                    color: StudyColors.amber,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (id) {
                        if (id != null) controller.setActiveMember(id);
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: onAskDoubt,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_rounded, size: 17),
                    const SizedBox(width: 6),
                    const Text('Ask Doubt'),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x330B0E14),
                        borderRadius: BorderRadius.circular(StudyRadii.xs),
                      ),
                      child: Text(
                        'A',
                        style: StudyTypography.badge(
                          color: StudyColors.textInverse,
                          fontSize: 9.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Scrollable nav tabs & subject filters
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'WORKSPACE',
                    style: StudyTypography.badge(
                      color: StudyColors.textMuted,
                      fontSize: 9.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _SidebarNavTile(
                  icon: Icons.dynamic_feed_rounded,
                  label: 'Doubt Feed',
                  selected: activeTab == StudyNavTab.feed,
                  onTap: () => onSelectTab(StudyNavTab.feed),
                ),
                _SidebarNavTile(
                  icon: Icons.help_outline_rounded,
                  label: 'Unanswered',
                  selected: activeTab == StudyNavTab.unanswered,
                  badgeCount: controller.unansweredCount,
                  badgeColor: controller.unansweredCount > 0
                      ? StudyColors.crimson
                      : StudyColors.emerald,
                  onTap: () => onSelectTab(StudyNavTab.unanswered),
                ),
                _SidebarNavTile(
                  icon: Icons.leaderboard_rounded,
                  label: 'Reputation Board',
                  selected: activeTab == StudyNavTab.reputation,
                  onTap: () => onSelectTab(StudyNavTab.reputation),
                ),
                _SidebarNavTile(
                  icon: Icons.functions_rounded,
                  label: 'LaTeX Cheat Sheet',
                  selected: activeTab == StudyNavTab.cheatsheet,
                  onTap: () => onSelectTab(StudyNavTab.cheatsheet),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'SUBJECT FILTERS',
                    style: StudyTypography.badge(
                      color: StudyColors.textMuted,
                      fontSize: 9.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _FilterChipTile(
                  label: 'All Subjects',
                  icon: Icons.apps_rounded,
                  selected: selectedSubject == null && !resolvedOnly,
                  accent: StudyColors.cyan,
                  onTap: onSelectAllSubjects,
                ),
                _FilterChipTile(
                  label: 'Resolved Only',
                  icon: Icons.verified_rounded,
                  selected: resolvedOnly,
                  accent: StudyColors.emerald,
                  onTap: onToggleResolvedOnly,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final subject in studyFilterSubjects)
                      _SubjectFilterPill(
                        label: subject,
                        selected: selectedSubject == subject,
                        onTap: () => onToggleSubject(subject),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        // Keyboard shortcut footer
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: StudyColors.border, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _MiniShortcut(keys: 'A / ^N', label: 'Ask'),
                  _MiniShortcut(keys: '^K', label: 'Search'),
                  _MiniShortcut(keys: 'Esc', label: 'Back'),
                ],
              ),
              if (onSignOut != null) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onSignOut,
                  style: TextButton.styleFrom(
                    foregroundColor: StudyColors.textSecondary,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 15),
                  label: const Text('Sign Out'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  const _SyncStatusPill({
    required this.state,
    required this.lastSyncedAt,
    required this.onTap,
  });

  final StudySyncState state;
  final DateTime? lastSyncedAt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg, border) = switch (state) {
      StudySyncState.synced => (
        'SYNCED',
        StudyColors.emerald,
        StudyColors.emeraldTint,
        StudyColors.emeraldBorder,
      ),
      StudySyncState.syncing => (
        'SYNCING',
        StudyColors.amber,
        StudyColors.amberTint,
        StudyColors.amberBorder,
      ),
      StudySyncState.offline => (
        'OFFLINE',
        StudyColors.crimson,
        StudyColors.crimsonTint,
        StudyColors.crimsonBorder,
      ),
    };

    return Tooltip(
      message: 'Click to trigger CRDT sync',
      child: InkWell(
        onTap: onTap,
        borderRadius: StudyRadii.smAll,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: StudyDecorations.pill(
            backgroundColor: bg,
            borderColor: border,
            radius: StudyRadii.sm,
          ),
          child: Row(
            children: [
              if (state == StudySyncState.syncing)
                SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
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
                  ),
                ),
              const SizedBox(width: 8),
              Text(label, style: StudyTypography.badge(color: color)),
              const Spacer(),
              if (lastSyncedAt != null && state == StudySyncState.synced)
                Text(
                  formatRelativeTime(lastSyncedAt!),
                  style: StudyTypography.meta(
                    color: StudyColors.emerald,
                    fontSize: 10.5,
                  ),
                )
              else
                Icon(Icons.sync_rounded, size: 13, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
    this.badgeColor = StudyColors.cyan,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? StudyColors.cyan : StudyColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: InkWell(
        onTap: onTap,
        borderRadius: StudyRadii.smAll,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? StudyColors.cyanTint : Colors.transparent,
            borderRadius: StudyRadii.smAll,
            border: Border.all(
              color: selected ? StudyColors.cyanBorder : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? StudyColors.textPrimary
                        : StudyColors.textSecondary,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (badgeCount != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: StudyDecorations.pill(
                    backgroundColor: badgeColor.withValues(alpha: 0.14),
                    borderColor: badgeColor.withValues(alpha: 0.45),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: StudyTypography.answerCount(
                      color: badgeColor,
                      fontSize: 10.5,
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

class _FilterChipTile extends StatelessWidget {
  const _FilterChipTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: InkWell(
        onTap: onTap,
        borderRadius: StudyRadii.smAll,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: StudyRadii.smAll,
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.45)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? accent : StudyColors.textMuted,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? accent : StudyColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectFilterPill extends StatelessWidget {
  const _SubjectFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(StudyRadii.xs),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? StudyColors.cyanTint : StudyColors.surfaceElevated,
          borderRadius: BorderRadius.circular(StudyRadii.xs),
          border: Border.all(
            color: selected ? StudyColors.cyanBorder : StudyColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: StudyTypography.badge(
            color: selected ? StudyColors.cyan : StudyColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _MiniShortcut extends StatelessWidget {
  const _MiniShortcut({required this.keys, required this.label});

  final String keys;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          decoration: StudyDecorations.pill(
            backgroundColor: StudyColors.surfaceElevated,
            borderColor: StudyColors.border,
          ),
          child: Text(
            keys,
            style: StudyTypography.badge(
              color: StudyColors.textSecondary,
              fontSize: 9,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: StudyTypography.meta(
            color: StudyColors.textMuted,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _TopToolbar extends StatelessWidget {
  const _TopToolbar({
    required this.showMenuButton,
    required this.onMenuTap,
    required this.searchController,
    required this.searchFocusNode,
    required this.onSearchChanged,
    required this.sortOrder,
    required this.onSortChanged,
    required this.onExportCsv,
  });

  final bool showMenuButton;
  final VoidCallback onMenuTap;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onSearchChanged;
  final DoubtSortOrder sortOrder;
  final ValueChanged<DoubtSortOrder> onSortChanged;
  final VoidCallback onExportCsv;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: StudyColors.surface,
        border: Border(
          bottom: BorderSide(color: StudyColors.border, width: 1),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 680;
          return Row(
            children: [
              if (showMenuButton) ...[
                IconButton(
                  onPressed: onMenuTap,
                  icon: const Icon(Icons.menu_rounded),
                  tooltip: 'Open workspace menu',
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: TextField(
                  controller: searchController,
                  focusNode: searchFocusNode,
                  onChanged: onSearchChanged,
                  style: const TextStyle(
                    color: StudyColors.textPrimary,
                    fontSize: 13.5,
                  ),
                  decoration: InputDecoration(
                    hintText: compact
                        ? 'Search doubts...'
                        : 'Search doubts by title, body, tags, or @handle...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: StudyColors.textMuted,
                    ),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: searchController,
                      builder: (context, val, _) {
                        if (val.text.isNotEmpty) {
                          return IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded, size: 16),
                            onPressed: () {
                              searchController.clear();
                              onSearchChanged('');
                            },
                          );
                        }
                        if (compact) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Center(
                            widthFactor: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: StudyDecorations.pill(
                                backgroundColor: StudyColors.surfaceElevated,
                                borderColor: StudyColors.border,
                              ),
                              child: Text(
                                'Ctrl+K',
                                style: StudyTypography.badge(
                                  color: StudyColors.textMuted,
                                  fontSize: 9.5,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Sort selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: StudyDecorations.panel(
                  color: StudyColors.canvas,
                  borderColor: StudyColors.border,
                  radius: StudyRadii.sm,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<DoubtSortOrder>(
                    value: sortOrder,
                    dropdownColor: StudyColors.surfaceElevated,
                    icon: const Icon(
                      Icons.sort_rounded,
                      size: 16,
                      color: StudyColors.textSecondary,
                    ),
                    style: StudyTypography.meta(
                      color: StudyColors.textPrimary,
                      fontSize: 12,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: DoubtSortOrder.newest,
                        child: Text('Newest'),
                      ),
                      DropdownMenuItem(
                        value: DoubtSortOrder.mostVoted,
                        child: Text('Most Voted'),
                      ),
                      DropdownMenuItem(
                        value: DoubtSortOrder.unresolvedFirst,
                        child: Text('Unresolved First'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) onSortChanged(val);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Export CSV button
              compact
                  ? IconButton(
                      onPressed: onExportCsv,
                      tooltip: 'Export CSV',
                      icon: const Icon(
                        Icons.download_rounded,
                        color: StudyColors.cyan,
                      ),
                    )
                  : OutlinedButton.icon(
                      onPressed: onExportCsv,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: StudyColors.cyan,
                        side: const BorderSide(color: StudyColors.cyanBorder),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                      ),
                      icon: const Icon(Icons.download_rounded, size: 15),
                      label: const Text('Export CSV'),
                    ),
            ],
          );
        },
      ),
    );
  }
}
