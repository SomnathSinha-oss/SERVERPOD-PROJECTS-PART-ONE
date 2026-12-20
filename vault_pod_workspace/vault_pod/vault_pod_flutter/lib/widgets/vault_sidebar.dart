// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/vault_controller.dart';
import '../models/vault_models.dart';
import '../theme/vault_theme.dart';
import 'sync_status_pill.dart';

/// Collapsible left sidebar housing VaultPod branding, the live sync pill,
/// instant search, collapsible tag filters, and grouped note list.
class VaultSidebar extends StatefulWidget {
  const VaultSidebar({
    super.key,
    required this.controller,
    required this.onCollapse,
    required this.onNewNote,
    required this.onOpenQuickSwitcher,
    this.onNoteSelected,
    this.onRequestSignIn,
    this.onSignOut,
  });

  final VaultController controller;
  final VoidCallback onCollapse;
  final VoidCallback onNewNote;
  final VoidCallback onOpenQuickSwitcher;
  final VoidCallback? onNoteSelected;
  final VoidCallback? onRequestSignIn;
  final VoidCallback? onSignOut;

  @override
  State<VaultSidebar> createState() => _VaultSidebarState();
}

class _VaultSidebarState extends State<VaultSidebar> {
  final TextEditingController _searchController = TextEditingController();
  bool _tagsExpanded = true;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.controller.searchQuery;
  }

  @override
  void didUpdateWidget(covariant VaultSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_searchController.text != widget.controller.searchQuery) {
      _searchController.value = TextEditingValue(
        text: widget.controller.searchQuery,
        selection: TextSelection.collapsed(
          offset: widget.controller.searchQuery.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final c = widget.controller;
    final pinned = c.pinnedNotes;
    final unpinned = c.unpinnedNotes;

    return Container(
      width: 286,
      decoration: BoxDecoration(
        color: v.surfaceWell,
        border: Border(right: BorderSide(color: v.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Branding & Sync Pill
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 6, 10),
            child: Row(
              children: [
                _VaultLogoMark(),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    'VaultPod',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SyncStatusPill(
                  status: c.syncStatus,
                  lastSyncedAt: c.lastSyncedAt,
                  onTap: () {
                    if (!c.isAuthenticated && widget.onRequestSignIn != null) {
                      widget.onRequestSignIn!();
                    } else {
                      c.triggerManualSync();
                    }
                  },
                ),
                Tooltip(
                  message: 'Collapse sidebar (Ctrl+\\)',
                  child: IconButton(
                    icon: const Icon(
                      Icons.keyboard_double_arrow_left_rounded,
                      size: 18,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.onCollapse,
                  ),
                ),
              ],
            ),
          ),

          // Primary + New Note button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: FilledButton.icon(
                      onPressed: widget.onNewNote,
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Row(
                        children: [
                          Text('New Note'),
                          Spacer(),
                          _ShortcutBadge(label: 'Ctrl+N', onAccent: true),
                        ],
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Instant Search Input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              controller: _searchController,
              onChanged: c.setSearchQuery,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: v.textPrimary,
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText: 'Search notes…',
                fillColor: v.surface,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 16,
                  color: v.textMuted,
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 34,
                  minHeight: 34,
                ),
                suffixIcon: c.searchQuery.isNotEmpty
                    ? Tooltip(
                        message: 'Clear search',
                        child: IconButton(
                          icon: const Icon(Icons.close_rounded, size: 15),
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            _searchController.clear();
                            c.setSearchQuery('');
                          },
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: widget.onOpenQuickSwitcher,
                          borderRadius: VaultRadii.smAll,
                          child: const _ShortcutBadge(label: 'Ctrl+K'),
                        ),
                      ),
                suffixIconConstraints: const BoxConstraints(
                  minHeight: 28,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Collapsible Tags Filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                InkWell(
                  onTap: () => setState(() => _tagsExpanded = !_tagsExpanded),
                  borderRadius: VaultRadii.smAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 2,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _tagsExpanded
                              ? Icons.expand_more_rounded
                              : Icons.chevron_right_rounded,
                          size: 16,
                          color: v.textMuted,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'TAGS',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                letterSpacing: 0.9,
                                color: v.textMuted,
                              ),
                        ),
                        if (c.selectedTagIds.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: v.accentSoft,
                              borderRadius: VaultRadii.pillAll,
                            ),
                            child: Text(
                              '${c.selectedTagIds.length}',
                              style: v.badgeLabelStyle.copyWith(
                                fontSize: 10,
                                color: v.accent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                if (c.selectedTagIds.isNotEmpty)
                  TextButton(
                    onPressed: c.clearTagFilters,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Clear',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: v.accent,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_tagsExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: c.tags.isEmpty
                  ? Text(
                      'No tags yet — add one from any note.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: v.textMuted,
                      ),
                    )
                  : Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        for (final tag in c.tags)
                          VaultTagChip(
                            tag: tag,
                            compact: true,
                            selected: c.selectedTagIds.contains(tag.id),
                            onTap: () => c.toggleTagFilter(tag.id),
                          ),
                      ],
                    ),
            ),

          Divider(color: v.border, height: 1),

          // Grouped Note List
          Expanded(
            child: (pinned.isEmpty && unpinned.isEmpty)
                ? _EmptySearchState(
                    query: c.searchQuery,
                    hasTagFilters: c.selectedTagIds.isNotEmpty,
                    hasAnyNotes: c.notes.isNotEmpty,
                    onCreate: widget.onNewNote,
                    onClearFilters: () {
                      _searchController.clear();
                      c.setSearchQuery('');
                      c.clearTagFilters();
                    },
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 24),
                    children: [
                      if (pinned.isNotEmpty) ...[
                        _SectionHeader(
                          icon: Icons.push_pin_rounded,
                          iconColor: v.pin,
                          label: 'PINNED',
                          count: pinned.length,
                        ),
                        const SizedBox(height: 4),
                        for (final note in pinned)
                          _NoteListItem(
                            note: note,
                            tags: c.tagsForNote(note),
                            selected: note.id == c.activeNoteId,
                            onTap: () {
                              c.selectNote(note.id);
                              widget.onNoteSelected?.call();
                            },
                          ),
                        const SizedBox(height: 12),
                      ],
                      _SectionHeader(
                        icon: Icons.notes_rounded,
                        iconColor: v.textMuted,
                        label: 'ALL NOTES',
                        count: unpinned.length,
                      ),
                      const SizedBox(height: 4),
                      if (unpinned.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          child: Text(
                            'All matching notes are pinned above.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )
                      else
                        for (final note in unpinned)
                          _NoteListItem(
                            note: note,
                            tags: c.tagsForNote(note),
                            selected: note.id == c.activeNoteId,
                            onTap: () {
                              c.selectNote(note.id);
                              widget.onNoteSelected?.call();
                            },
                          ),
                    ],
                  ),
          ),

          // Footer note count + offline hint
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: v.border, width: 1)),
            ),
            child: Row(
              children: [
                Text(
                  '${c.notes.length} notes',
                  style: v.badgeLabelStyle.copyWith(
                    color: v.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: c.isAuthenticated && widget.onSignOut != null
                        ? InkWell(
                            onTap: widget.onSignOut,
                            borderRadius: VaultRadii.smAll,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.logout_rounded,
                                    size: 12,
                                    color: v.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Sign out',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 11,
                                            color: v.textMuted,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : widget.onRequestSignIn != null
                        ? InkWell(
                            onTap: widget.onRequestSignIn,
                            borderRadius: VaultRadii.smAll,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.cloud_upload_outlined,
                                    size: 12,
                                    color: v.accent,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Sign in to sync',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 11,
                                            color: v.accent,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : InkWell(
                            onTap: () {
                              final next =
                                  c.syncStatus == VaultSyncStatus.offline
                                  ? VaultSyncStatus.online
                                  : VaultSyncStatus.offline;
                              c.setSyncStatus(next);
                            },
                            borderRadius: VaultRadii.smAll,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Text(
                                c.syncStatus == VaultSyncStatus.offline
                                    ? 'Go online'
                                    : 'Simulate offline',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      fontSize: 11,
                                      color: v.textMuted,
                                    ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultLogoMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [v.accent, v.wikilink],
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(
        Icons.auto_stories_rounded,
        size: 14,
        color: Color(0xFF0A0F1F),
      ),
    );
  }
}

class _ShortcutBadge extends StatelessWidget {
  const _ShortcutBadge({
    required this.label,
    this.onAccent = false,
  });

  final String label;
  final bool onAccent;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: onAccent
            ? const Color(0xFF0A0F1F).withValues(alpha: 0.16)
            : v.surfaceElevated,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: onAccent
              ? const Color(0xFF0A0F1F).withValues(alpha: 0.22)
              : v.borderStrong,
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: onAccent ? const Color(0xFF0A0F1F) : v.textMuted,
          height: 1.1,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 0.9,
              color: v.textMuted,
            ),
          ),
          const Spacer(),
          Text(
            '$count',
            style: v.badgeLabelStyle.copyWith(
              fontSize: 10.5,
              color: v.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteListItem extends StatelessWidget {
  const _NoteListItem({
    required this.note,
    required this.tags,
    required this.selected,
    required this.onTap,
  });

  final VaultNote note;
  final List<VaultTag> tags;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: VaultRadii.mdAll,
          hoverColor: v.surface.withValues(alpha: 0.8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
            decoration: BoxDecoration(
              color: selected ? v.surfaceSelected : Colors.transparent,
              borderRadius: VaultRadii.mdAll,
              border: Border.all(
                color: selected ? v.borderStrong : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selected)
                  Container(
                    width: 2.5,
                    height: 36,
                    margin: const EdgeInsets.only(right: 8, top: 2),
                    decoration: BoxDecoration(
                      color: v.accent,
                      borderRadius: VaultRadii.pillAll,
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (note.isPinned) ...[
                            Icon(
                              Icons.push_pin_rounded,
                              size: 12,
                              color: v.pin,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              note.title.trim().isEmpty
                                  ? 'Untitled Note'
                                  : note.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleSmall?.copyWith(
                                color: selected
                                    ? v.textPrimary
                                    : v.textPrimary.withValues(alpha: 0.9),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            VaultTextUtils.formatRelative(note.updatedAt),
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 10.5,
                              color: v.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        note.snippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: v.textSecondary.withValues(alpha: 0.8),
                          height: 1.35,
                          fontSize: 11.8,
                        ),
                      ),
                      if (tags.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final tag in tags.take(3))
                              VaultTagChip(tag: tag, compact: true),
                            if (tags.length > 3)
                              Text(
                                '+${tags.length - 3}',
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 10.5,
                                  color: v.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({
    required this.query,
    required this.hasTagFilters,
    required this.hasAnyNotes,
    required this.onCreate,
    required this.onClearFilters,
  });

  final String query;
  final bool hasTagFilters;
  final bool hasAnyNotes;
  final VoidCallback onCreate;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final hasFilters = query.trim().isNotEmpty || hasTagFilters;
    final message = !hasAnyNotes
        ? 'Your vault is empty. Create your first note to get started.'
        : query.trim().isNotEmpty
        ? 'No notes matching "${query.trim()}".'
        : 'No notes match the active tag filters.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasAnyNotes ? Icons.search_off_rounded : Icons.note_add_outlined,
              size: 28,
              color: v.textMuted,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: v.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (hasFilters)
                  TextButton(
                    onPressed: onClearFilters,
                    child: const Text('Clear filters'),
                  ),
                OutlinedButton.icon(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add_rounded, size: 15),
                  label: const Text('New Note'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
