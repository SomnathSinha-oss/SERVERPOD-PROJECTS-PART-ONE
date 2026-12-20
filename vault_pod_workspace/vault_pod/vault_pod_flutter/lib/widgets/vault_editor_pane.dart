// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/vault_controller.dart';
import '../models/vault_models.dart';
import '../services/markdown_exporter.dart';
import '../theme/vault_theme.dart';
import 'sync_status_pill.dart';
import 'vault_markdown_view.dart';

/// Center workspace pane hosting the note header (editable title, pin, tags,
/// delete, view-mode toggle), monospace Markdown editor, and live preview.
class VaultEditorPane extends StatefulWidget {
  const VaultEditorPane({
    super.key,
    required this.controller,
    required this.titleFocusNode,
    required this.showSidebarToggle,
    required this.showInspectorToggle,
    required this.onToggleSidebar,
    required this.onToggleInspector,
    required this.onOpenQuickSwitcher,
  });

  final VaultController controller;
  final FocusNode titleFocusNode;
  final bool showSidebarToggle;
  final bool showInspectorToggle;
  final VoidCallback onToggleSidebar;
  final VoidCallback onToggleInspector;
  final VoidCallback onOpenQuickSwitcher;

  @override
  State<VaultEditorPane> createState() => _VaultEditorPaneState();
}

class _VaultEditorPaneState extends State<VaultEditorPane> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final FocusNode _editorFocusNode = FocusNode();
  String? _syncedNoteId;

  @override
  void initState() {
    super.initState();
    _syncControllersFromActiveNote(force: true);
  }

  @override
  void didUpdateWidget(covariant VaultEditorPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllersFromActiveNote();
  }

  void _syncControllersFromActiveNote({bool force = false}) {
    final note = widget.controller.activeNote;
    if (note == null) {
      if (_syncedNoteId != null || force) {
        _syncedNoteId = null;
        _titleController.text = '';
        _contentController.text = '';
      }
      return;
    }

    final switchedNote = _syncedNoteId != note.id;
    if (force || switchedNote) {
      _syncedNoteId = note.id;
      _titleController.value = TextEditingValue(
        text: note.title,
        selection: TextSelection.collapsed(offset: note.title.length),
      );
      _contentController.value = TextEditingValue(
        text: note.content,
        selection: TextSelection.collapsed(offset: note.content.length),
      );
      return;
    }

    // Keep editor synchronized when external updates happen (e.g. toggling a
    // checklist item in Preview mode) without clobbering active cursor state.
    if (_contentController.text != note.content) {
      final offset = _contentController.selection.extentOffset.clamp(
        0,
        note.content.length,
      );
      _contentController.value = TextEditingValue(
        text: note.content,
        selection: TextSelection.collapsed(offset: offset),
      );
    }
    if (_titleController.text != note.title) {
      final offset = _titleController.selection.extentOffset.clamp(
        0,
        note.title.length,
      );
      _titleController.value = TextEditingValue(
        text: note.title,
        selection: TextSelection.collapsed(offset: offset),
      );
    }
  }

  void _insertSnippet(String prefix, [String suffix = '']) {
    final note = widget.controller.activeNote;
    if (note == null) return;
    final value = _contentController.value;
    final text = value.text;
    final start = value.selection.isValid
        ? value.selection.start.clamp(0, text.length)
        : text.length;
    final end = value.selection.isValid
        ? value.selection.end.clamp(0, text.length)
        : text.length;

    final selected = text.substring(start, end);
    final replacement = '$prefix$selected$suffix';
    final nextText = text.replaceRange(start, end, replacement);
    final nextCursor = selected.isEmpty
        ? start + prefix.length
        : start + replacement.length;

    _contentController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextCursor),
    );
    widget.controller.updateActiveNoteContent(nextText);
    _editorFocusNode.requestFocus();
  }

  Future<void> _confirmDelete(VaultNote note) async {
    final v = context.vault;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text(
          '"${note.title.trim().isEmpty ? 'Untitled Note' : note.title}" will be removed from your vault.',
          style: Theme.of(dialogContext).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: v.syncError,
              foregroundColor: const Color(0xFF2B0A0C),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.controller.deleteNote(note.id);
    }
  }

  void _exportNote(VaultNote note) {
    final fileName = sanitizeMarkdownFileName(note.title);
    final exported = exportMarkdownFile(
      title: note.title,
      content: note.content,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          exported
              ? 'Exported $fileName'
              : 'Markdown export is available in the web app.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openTagPicker(VaultNote note) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _TagAssignmentDialog(
        controller: widget.controller,
        note: note,
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _editorFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncControllersFromActiveNote();
    final v = context.vault;
    final c = widget.controller;
    final note = c.activeNote;

    if (note == null) {
      return Container(
        color: v.canvas,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.note_add_outlined, size: 40, color: v.textMuted),
              const SizedBox(height: 12),
              Text(
                'No note selected',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Create a note or press Ctrl+K to jump anywhere.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => c.createNote(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New Note'),
              ),
            ],
          ),
        ),
      );
    }

    final noteTags = c.tagsForNote(note);

    return Container(
      color: v.canvas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header toolbar
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: v.surface,
              border: Border(bottom: BorderSide(color: v.border, width: 1)),
            ),
            child: Row(
              children: [
                if (widget.showSidebarToggle) ...[
                  Tooltip(
                    message: 'Show Vault Explorer (Ctrl+\\)',
                    child: IconButton(
                      icon: const Icon(Icons.view_sidebar_outlined, size: 18),
                      visualDensity: VisualDensity.compact,
                      onPressed: widget.onToggleSidebar,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                // Editable Title
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    focusNode: widget.titleFocusNode,
                    onChanged: c.updateActiveNoteTitle,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: v.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Note title…',
                      filled: false,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: VaultRadii.smAll,
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: VaultRadii.smAll,
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: VaultRadii.smAll,
                        borderSide: BorderSide(
                          color: v.borderStrong,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // View Mode Toggle (Edit | Split | Preview)
                _ViewModeToggle(
                  mode: c.viewMode,
                  onChanged: c.setViewMode,
                ),
                const SizedBox(width: 6),

                // Quick Switcher icon
                Tooltip(
                  message: 'Quick Switcher (Ctrl+K)',
                  child: IconButton(
                    icon: const Icon(Icons.search_rounded, size: 18),
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.onOpenQuickSwitcher,
                  ),
                ),

                // Export Markdown (.md)
                Tooltip(
                  message: 'Export as .md',
                  child: IconButton(
                    icon: const Icon(Icons.download_outlined, size: 18),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _exportNote(note),
                  ),
                ),

                // Pin Toggle
                Tooltip(
                  message: note.isPinned ? 'Unpin note' : 'Pin note',
                  child: IconButton(
                    icon: Icon(
                      note.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 18,
                      color: note.isPinned ? v.pin : v.textSecondary,
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => c.togglePin(note.id),
                  ),
                ),

                // Delete Button
                Tooltip(
                  message: 'Delete note',
                  child: IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: v.textSecondary,
                    ),
                    hoverColor: v.syncErrorBg,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _confirmDelete(note),
                  ),
                ),

                if (widget.showInspectorToggle) ...[
                  const SizedBox(width: 2),
                  Tooltip(
                    message: 'Toggle Context Inspector (Ctrl+Shift+I)',
                    child: IconButton(
                      icon: const Icon(Icons.hub_outlined, size: 18),
                      visualDensity: VisualDensity.compact,
                      onPressed: widget.onToggleInspector,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Tag assignment bar + subtle Markdown formatting strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              color: v.canvas,
              border: Border(bottom: BorderSide(color: v.border, width: 1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Icon(
                          Icons.label_outline_rounded,
                          size: 14,
                          color: v.textMuted,
                        ),
                        const SizedBox(width: 8),
                        for (final tag in noteTags) ...[
                          VaultTagChip(
                            tag: tag,
                            compact: true,
                            onRemove: () => c.toggleTagOnNote(note.id, tag.id),
                          ),
                          const SizedBox(width: 5),
                        ],
                        InkWell(
                          onTap: () => _openTagPicker(note),
                          borderRadius: VaultRadii.pillAll,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: v.surface,
                              borderRadius: VaultRadii.pillAll,
                              border: Border.all(color: v.border, width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  size: 12,
                                  color: v.textSecondary,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Add tag',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        fontSize: 11,
                                        color: v.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (c.viewMode != EditorViewMode.preview) ...[
                  const SizedBox(width: 12),
                  _MarkdownQuickToolbar(onInsert: _insertSnippet),
                ],
              ],
            ),
          ),

          // Main Content Area (Edit | Split | Preview)
          Expanded(
            child: switch (c.viewMode) {
              EditorViewMode.edit => _buildEditor(v, c),
              EditorViewMode.preview => _buildPreview(note, c),
              EditorViewMode.split => LayoutBuilder(
                builder: (context, constraints) {
                  final total = constraints.maxWidth;
                  final leftWidth = (total * c.splitRatio).clamp(
                    220.0,
                    (total - 220.0).clamp(220.0, total),
                  );
                  return Row(
                    children: [
                      SizedBox(
                        width: leftWidth,
                        child: _buildEditor(v, c),
                      ),
                      _SplitDivider(
                        onDragDelta: (dx) {
                          if (total <= 0) return;
                          c.setSplitRatio(c.splitRatio + dx / total);
                        },
                      ),
                      Expanded(child: _buildPreview(note, c)),
                    ],
                  );
                },
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEditor(VaultThemeExtension v, VaultController c) {
    return Container(
      color: v.canvas,
      child: TextField(
        controller: _contentController,
        focusNode: _editorFocusNode,
        onChanged: c.updateActiveNoteContent,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: v.editorStyle,
        cursorColor: v.accent,
        decoration: InputDecoration(
          hintText:
              'Write in Markdown…\n\nLink another note with [[Note Title]]',
          hintStyle: v.editorStyle.copyWith(color: v.textMuted),
          filled: false,
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 64),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildPreview(VaultNote note, VaultController c) {
    return Container(
      color: context.vault.canvas,
      child: VaultMarkdownView(
        content: note.content,
        isNoteResolved: (title) => c.findNoteByTitle(title) != null,
        onWikilinkTap: c.openOrCreateWikilink,
        onToggleCheckbox: (index, newValue) {
          final updated = toggleMarkdownCheckboxAt(
            note.content,
            index,
            newValue,
          );
          c.updateActiveNoteContent(updated);
        },
      ),
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({
    required this.mode,
    required this.onChanged,
  });

  final EditorViewMode mode;
  final ValueChanged<EditorViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: v.surfaceWell,
        borderRadius: VaultRadii.smAll,
        border: Border.all(color: v.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeChip(
            label: 'Edit',
            active: mode == EditorViewMode.edit,
            onTap: () => onChanged(EditorViewMode.edit),
          ),
          _ModeChip(
            label: 'Split',
            active: mode == EditorViewMode.split,
            onTap: () => onChanged(EditorViewMode.split),
          ),
          _ModeChip(
            label: 'Preview',
            active: mode == EditorViewMode.preview,
            onTap: () => onChanged(EditorViewMode.preview),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? v.surfaceElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: active ? Border.all(color: v.borderStrong, width: 1) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? v.textPrimary : v.textMuted,
          ),
        ),
      ),
    );
  }
}

class _MarkdownQuickToolbar extends StatelessWidget {
  const _MarkdownQuickToolbar({required this.onInsert});

  final void Function(String prefix, [String suffix]) onInsert;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ToolButton(
          tooltip: 'Heading',
          icon: Icons.title_rounded,
          onTap: () => onInsert('## '),
        ),
        _ToolButton(
          tooltip: 'Bold',
          icon: Icons.format_bold_rounded,
          onTap: () => onInsert('**', '**'),
        ),
        _ToolButton(
          tooltip: 'Checklist',
          icon: Icons.check_box_outlined,
          onTap: () => onInsert('- [ ] '),
        ),
        _ToolButton(
          tooltip: 'Code block',
          icon: Icons.code_rounded,
          onTap: () => onInsert('```dart\n', '\n```'),
        ),
        _ToolButton(
          tooltip: 'Insert [[wikilink]]',
          icon: Icons.link_rounded,
          color: v.wikilink,
          onTap: () => onInsert('[[', ']]'),
        ),
      ],
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.color,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(
            icon,
            size: 15,
            color: color ?? context.vault.textMuted,
          ),
        ),
      ),
    );
  }
}

class _SplitDivider extends StatelessWidget {
  const _SplitDivider({required this.onDragDelta});

  final ValueChanged<double> onDragDelta;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => onDragDelta(details.delta.dx),
        child: SizedBox(
          width: 7,
          child: Center(
            child: Container(
              width: 1,
              color: v.border,
            ),
          ),
        ),
      ),
    );
  }
}

class _TagAssignmentDialog extends StatefulWidget {
  const _TagAssignmentDialog({
    required this.controller,
    required this.note,
  });

  final VaultController controller;
  final VaultNote note;

  @override
  State<_TagAssignmentDialog> createState() => _TagAssignmentDialogState();
}

class _TagAssignmentDialogState extends State<_TagAssignmentDialog> {
  final TextEditingController _newTagController = TextEditingController();

  void _createTag() {
    final raw = _newTagController.text.trim();
    if (raw.isEmpty) return;
    widget.controller.createAndAttachTag(widget.note.id, raw);
    _newTagController.clear();
    setState(() {});
  }

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    final c = widget.controller;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final current = c.notes.firstWhere(
          (n) => n.id == widget.note.id,
          orElse: () => widget.note,
        );
        return AlertDialog(
          title: const Text('Manage tags'),
          content: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newTagController,
                        autofocus: true,
                        onSubmitted: (_) => _createTag(),
                        decoration: const InputDecoration(
                          hintText: 'Create tag (e.g. architecture)…',
                          prefixText: '# ',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _createTag,
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'AVAILABLE TAGS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: v.textMuted,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                if (c.tags.isEmpty)
                  Text(
                    'No tags yet. Type a name above and press Add.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: v.textMuted,
                    ),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tag in c.tags)
                        VaultTagChip(
                          tag: tag,
                          selected: current.tagIds.contains(tag.id),
                          onTap: () => c.toggleTagOnNote(current.id, tag.id),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }
}
