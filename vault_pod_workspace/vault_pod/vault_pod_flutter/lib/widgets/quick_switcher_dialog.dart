// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/vault_controller.dart';
import '../models/vault_models.dart';
import '../theme/vault_theme.dart';
import 'sync_status_pill.dart';

/// Shows the `Ctrl+K` / `Cmd+K` Quick Switcher modal to jump between notes,
/// run workspace commands, or create a brand-new note instantly.
Future<void> showQuickSwitcherDialog(
  BuildContext context, {
  required VaultController controller,
  required VoidCallback onNewNote,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (dialogContext) => QuickSwitcherDialog(
      controller: controller,
      onNewNote: onNewNote,
    ),
  );
}

enum _QuickItemKind { note, createNote, action }

class _QuickItem {
  const _QuickItem({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onExecute,
    this.note,
    this.shortcut,
  });

  final _QuickItemKind kind;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onExecute;
  final VaultNote? note;
  final String? shortcut;
}

class QuickSwitcherDialog extends StatefulWidget {
  const QuickSwitcherDialog({
    super.key,
    required this.controller,
    required this.onNewNote,
  });

  final VaultController controller;
  final VoidCallback onNewNote;

  @override
  State<QuickSwitcherDialog> createState() => _QuickSwitcherDialogState();
}

class _QuickSwitcherDialogState extends State<QuickSwitcherDialog> {
  final TextEditingController _queryController = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  int _selectedIndex = 0;

  List<_QuickItem> _buildItems() {
    final c = widget.controller;
    final query = _queryController.text.trim();
    final lower = query.toLowerCase();

    final matchingNotes = c.notes.where((note) {
      if (lower.isEmpty) return true;
      final tagNames = c.tagsForNote(note).map((t) => t.name.toLowerCase());
      return note.title.toLowerCase().contains(lower) ||
          note.content.toLowerCase().contains(lower) ||
          tagNames.any((t) => t.contains(lower));
    }).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final items = <_QuickItem>[];

    for (final note in matchingNotes) {
      items.add(
        _QuickItem(
          kind: _QuickItemKind.note,
          title: note.title.trim().isEmpty ? 'Untitled Note' : note.title,
          subtitle: note.snippet,
          icon: note.isPinned
              ? Icons.push_pin_rounded
              : Icons.description_outlined,
          note: note,
          onExecute: () {
            Navigator.of(context).pop();
            c.selectNote(note.id);
          },
        ),
      );
    }

    final exactMatch =
        query.isNotEmpty &&
        c.notes.any(
          (n) =>
              VaultTextUtils.normalizeTitle(n.title) ==
              VaultTextUtils.normalizeTitle(query),
        );

    if (query.isNotEmpty && !exactMatch) {
      items.add(
        _QuickItem(
          kind: _QuickItemKind.createNote,
          title: 'Create "$query"',
          subtitle: 'Create and open a new note in your vault',
          icon: Icons.add_circle_outline_rounded,
          onExecute: () {
            Navigator.of(context).pop();
            c.createNote(title: query);
          },
        ),
      );
    }

    if (query.isEmpty) {
      items.addAll([
        _QuickItem(
          kind: _QuickItemKind.action,
          title: 'Create New Note',
          subtitle: 'Start a blank Markdown note',
          icon: Icons.note_add_outlined,
          shortcut: 'Ctrl+N',
          onExecute: () {
            Navigator.of(context).pop();
            widget.onNewNote();
          },
        ),
        _QuickItem(
          kind: _QuickItemKind.action,
          title: 'Toggle Split / Preview Mode',
          subtitle: 'Switch between live split editor and reading preview',
          icon: Icons.vertical_split_outlined,
          shortcut: 'Ctrl+Shift+P',
          onExecute: () {
            Navigator.of(context).pop();
            c.toggleSplitPreview();
          },
        ),
        _QuickItem(
          kind: _QuickItemKind.action,
          title: c.isSidebarOpen
              ? 'Collapse Vault Explorer'
              : 'Show Vault Explorer',
          subtitle: 'Toggle the left sidebar rail',
          icon: Icons.view_sidebar_outlined,
          shortcut: 'Ctrl+\\',
          onExecute: () {
            Navigator.of(context).pop();
            c.toggleSidebar();
          },
        ),
        _QuickItem(
          kind: _QuickItemKind.action,
          title: c.isInspectorOpen
              ? 'Collapse Context Inspector'
              : 'Show Context Inspector',
          subtitle: 'Toggle backlinks and outgoing links rail',
          icon: Icons.hub_outlined,
          shortcut: 'Ctrl+Shift+I',
          onExecute: () {
            Navigator.of(context).pop();
            c.toggleInspector();
          },
        ),
      ]);
    }

    return items;
  }

  void _moveSelection(int delta, int count) {
    if (count == 0) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta + count) % count;
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final items = _buildItems();
    if (_selectedIndex >= items.length) {
      _selectedIndex = items.isEmpty ? 0 : items.length - 1;
    }

    return Dialog(
      alignment: const Alignment(0, -0.45),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: v.surface,
      shape: RoundedRectangleBorder(
        borderRadius: VaultRadii.lgAll,
        side: BorderSide(color: v.borderStrong, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 460),
        child: Focus(
          onKeyEvent: (_, event) {
            if (event is! KeyDownEvent) return KeyEventResult.ignored;
            if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
              _moveSelection(1, items.length);
              return KeyEventResult.handled;
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
              _moveSelection(-1, items.length);
              return KeyEventResult.handled;
            }
            if (event.logicalKey == LogicalKeyboardKey.enter) {
              if (items.isNotEmpty) {
                items[_selectedIndex].onExecute();
              }
              return KeyEventResult.handled;
            }
            if (event.logicalKey == LogicalKeyboardKey.escape) {
              Navigator.of(context).pop();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search input
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, size: 19, color: v.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _queryController,
                        focusNode: _inputFocus,
                        autofocus: true,
                        onChanged: (_) => setState(() => _selectedIndex = 0),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 14.5,
                          color: v.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Jump to note or type a title to create…',
                          hintStyle: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: v.textMuted),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: v.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: v.borderStrong, width: 1),
                      ),
                      child: Text(
                        'ESC',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: v.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: v.border, height: 1),

              // Results
              Flexible(
                child: items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No matching notes.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(8),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final active = index == _selectedIndex;
                          final isCreate =
                              item.kind == _QuickItemKind.createNote;
                          final noteTags = item.note != null
                              ? widget.controller.tagsForNote(item.note!)
                              : const <VaultTag>[];

                          return MouseRegion(
                            onEnter: (_) =>
                                setState(() => _selectedIndex = index),
                            child: InkWell(
                              onTap: item.onExecute,
                              borderRadius: VaultRadii.mdAll,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? v.surfaceSelected
                                      : Colors.transparent,
                                  borderRadius: VaultRadii.mdAll,
                                  border: Border.all(
                                    color: active
                                        ? v.borderStrong
                                        : Colors.transparent,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      item.icon,
                                      size: 16,
                                      color: isCreate
                                          ? v.syncOnline
                                          : (item.note?.isPinned == true
                                                ? v.pin
                                                : (active
                                                      ? v.accent
                                                      : v.textMuted)),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  color: isCreate
                                                      ? v.syncOnline
                                                      : v.textPrimary,
                                                  fontSize: 13.2,
                                                ),
                                          ),
                                          const SizedBox(height: 1),
                                          Text(
                                            item.subtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  fontSize: 11.4,
                                                  color: v.textMuted,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (noteTags.isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      VaultTagChip(
                                        tag: noteTags.first,
                                        compact: true,
                                      ),
                                    ],
                                    if (item.shortcut != null) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: v.surfaceWell,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: v.border,
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          item.shortcut!,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: v.textMuted,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Footer key hints
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: v.surfaceWell,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(VaultRadii.lg - 1),
                  ),
                  border: Border(top: BorderSide(color: v.border, width: 1)),
                ),
                child: Row(
                  children: [
                    Text(
                      '↑↓ Navigate',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: v.textMuted,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      '↵ Open / Create',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: v.textMuted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'VaultPod Quick Switcher',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: v.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
