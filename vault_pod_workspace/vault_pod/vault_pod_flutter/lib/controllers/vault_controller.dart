import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/vault_models.dart';
import '../theme/vault_theme.dart';

/// Clean state/action contract for the VaultPod workspace UI.
///
/// Swap [InMemoryVaultController] for a Serverpod CRDT-backed implementation
/// (`OfflineSyncDatabaseSession` + `client.offlineSync`) without modifying UI
/// widgets.
abstract class VaultController extends ChangeNotifier {
  List<VaultNote> get notes;
  List<VaultTag> get tags;
  String? get activeNoteId;
  VaultNote? get activeNote;
  String get searchQuery;
  Set<String> get selectedTagIds;
  VaultSyncStatus get syncStatus;
  DateTime? get lastSyncedAt;
  bool get isAuthenticated => false;
  String? get syncErrorMessage => null;
  bool get isSidebarOpen;
  bool get isInspectorOpen;
  EditorViewMode get viewMode;
  double get splitRatio;

  /// Filtered notes sorted by `updatedAt` descending.
  List<VaultNote> get filteredNotes;

  /// Filtered pinned notes sorted by `updatedAt` descending.
  List<VaultNote> get pinnedNotes;

  /// Filtered unpinned notes sorted by `updatedAt` descending.
  List<VaultNote> get unpinnedNotes;

  /// Backlinks pointing to [activeNote].
  List<BacklinkEntry> get backlinksForActiveNote;

  /// Outgoing `[[wikilinks]]` found in [activeNote].
  List<OutgoingLink> get outgoingLinksForActiveNote;

  /// Resolves a note's tags in display order.
  List<VaultTag> tagsForNote(VaultNote note);

  /// Finds a note by exact title (case-insensitive).
  VaultNote? findNoteByTitle(String title);

  void selectNote(String noteId);
  VaultNote createNote({
    String title = 'Untitled Note',
    String content = '',
    List<String> tagIds = const [],
  });
  void updateActiveNoteTitle(String title);
  void updateActiveNoteContent(String content);
  void togglePin(String noteId);
  void deleteNote(String noteId);
  void toggleTagOnNote(String noteId, String tagId);
  VaultTag createAndAttachTag(String noteId, String name, {String? colorHex});
  void setSearchQuery(String query);
  void toggleTagFilter(String tagId);
  void clearTagFilters();
  void toggleSidebar();
  void toggleInspector();
  void setViewMode(EditorViewMode mode);
  void toggleSplitPreview();
  void setSplitRatio(double ratio);

  /// Jumps to the note titled [targetTitle], or creates it if unresolved.
  VaultNote openOrCreateWikilink(String targetTitle);

  void setSyncStatus(VaultSyncStatus status);
  void triggerManualSync();

  /// Optional hook for flushing pending debounced writes before auth change.
  Future<void> flushPendingSaves() async {}
}

/// Placeholder in-memory controller seeded with interconnected VaultPod notes
/// so every UI feature (search, tags, wikilinks, backlinks, checklists, and
/// sync badges) works out of the box.
class InMemoryVaultController extends VaultController {
  InMemoryVaultController() {
    _seed();
  }

  final List<VaultNote> _notes = [];
  final List<VaultTag> _tags = [];
  final Set<String> _selectedTagIds = {};
  Timer? _syncTimer;
  int _idCounter = 100;

  String? _activeNoteId;
  String _searchQuery = '';
  VaultSyncStatus _syncStatus = VaultSyncStatus.online;
  DateTime? _lastSyncedAt = DateTime.now();
  bool _isSidebarOpen = true;
  bool _isInspectorOpen = true;
  EditorViewMode _viewMode = EditorViewMode.split;
  double _splitRatio = 0.5;

  @override
  List<VaultNote> get notes => List.unmodifiable(_notes);

  @override
  List<VaultTag> get tags => List.unmodifiable(_tags);

  @override
  String? get activeNoteId => _activeNoteId;

  @override
  VaultNote? get activeNote {
    final id = _activeNoteId;
    if (id == null) return null;
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  @override
  String get searchQuery => _searchQuery;

  @override
  Set<String> get selectedTagIds => Set.unmodifiable(_selectedTagIds);

  @override
  VaultSyncStatus get syncStatus => _syncStatus;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  @override
  bool get isSidebarOpen => _isSidebarOpen;

  @override
  bool get isInspectorOpen => _isInspectorOpen;

  @override
  EditorViewMode get viewMode => _viewMode;

  @override
  double get splitRatio => _splitRatio;

  @override
  List<VaultNote> get filteredNotes {
    final q = _searchQuery.trim().toLowerCase();
    final result = _notes.where((note) {
      if (_selectedTagIds.isNotEmpty &&
          !_selectedTagIds.every((id) => note.tagIds.contains(id))) {
        return false;
      }
      if (q.isEmpty) return true;
      return note.title.toLowerCase().contains(q) ||
          note.content.toLowerCase().contains(q);
    }).toList();
    result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return result;
  }

  @override
  List<VaultNote> get pinnedNotes =>
      filteredNotes.where((n) => n.isPinned).toList();

  @override
  List<VaultNote> get unpinnedNotes =>
      filteredNotes.where((n) => !n.isPinned).toList();

  @override
  List<BacklinkEntry> get backlinksForActiveNote {
    final current = activeNote;
    if (current == null) return const [];
    final targetKey = VaultTextUtils.normalizeTitle(current.title);
    if (targetKey.isEmpty) return const [];

    final entries = <BacklinkEntry>[];
    for (final candidate in _notes) {
      if (candidate.id == current.id) continue;
      final targets = VaultTextUtils.extractWikilinkTargets(candidate.content);
      final matches = targets.any(
        (t) => VaultTextUtils.normalizeTitle(t) == targetKey,
      );
      if (matches) {
        final context =
            VaultTextUtils.extractBacklinkContext(
              candidate.content,
              current.title,
            ) ??
            candidate.snippet;
        entries.add(
          BacklinkEntry(sourceNote: candidate, contextLine: context),
        );
      }
    }
    entries.sort(
      (a, b) => b.sourceNote.updatedAt.compareTo(a.sourceNote.updatedAt),
    );
    return entries;
  }

  @override
  List<OutgoingLink> get outgoingLinksForActiveNote {
    final current = activeNote;
    if (current == null) return const [];
    final targets = VaultTextUtils.extractWikilinkTargets(current.content);
    return targets
        .map(
          (title) => OutgoingLink(
            targetTitle: title,
            resolvedNote: findNoteByTitle(title),
          ),
        )
        .toList();
  }

  @override
  List<VaultTag> tagsForNote(VaultNote note) {
    final tagMap = {for (final t in _tags) t.id: t};
    return note.tagIds.map((id) => tagMap[id]).whereType<VaultTag>().toList();
  }

  @override
  VaultNote? findNoteByTitle(String title) {
    final key = VaultTextUtils.normalizeTitle(title);
    if (key.isEmpty) return null;
    for (final note in _notes) {
      if (VaultTextUtils.normalizeTitle(note.title) == key) return note;
    }
    return null;
  }

  @override
  void selectNote(String noteId) {
    if (_activeNoteId == noteId) return;
    _activeNoteId = noteId;
    notifyListeners();
  }

  @override
  VaultNote createNote({
    String title = 'Untitled Note',
    String content = '',
    List<String> tagIds = const [],
  }) {
    final now = DateTime.now();
    final note = VaultNote(
      id: 'note-${_idCounter++}',
      title: title,
      content: content.isEmpty ? '# $title\n\n' : content,
      isPinned: false,
      createdAt: now,
      updatedAt: now,
      tagIds: List.of(tagIds),
    );
    _notes.insert(0, note);
    _activeNoteId = note.id;
    notifyListeners();
    return note;
  }

  @override
  void updateActiveNoteTitle(String title) {
    final current = activeNote;
    if (current == null || current.title == title) return;
    _replaceNote(
      current.copyWith(title: title, updatedAt: DateTime.now()),
    );
  }

  @override
  void updateActiveNoteContent(String content) {
    final current = activeNote;
    if (current == null || current.content == content) return;
    _replaceNote(
      current.copyWith(content: content, updatedAt: DateTime.now()),
    );
  }

  @override
  void togglePin(String noteId) {
    final idx = _notes.indexWhere((n) => n.id == noteId);
    if (idx == -1) return;
    final note = _notes[idx];
    _notes[idx] = note.copyWith(
      isPinned: !note.isPinned,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  @override
  void deleteNote(String noteId) {
    final idx = _notes.indexWhere((n) => n.id == noteId);
    if (idx == -1) return;
    _notes.removeAt(idx);
    if (_activeNoteId == noteId) {
      final remaining = filteredNotes;
      _activeNoteId = remaining.isNotEmpty
          ? remaining.first.id
          : (_notes.isNotEmpty ? _notes.first.id : null);
    }
    notifyListeners();
  }

  @override
  void toggleTagOnNote(String noteId, String tagId) {
    final idx = _notes.indexWhere((n) => n.id == noteId);
    if (idx == -1) return;
    final note = _notes[idx];
    final nextTags = List<String>.of(note.tagIds);
    if (nextTags.contains(tagId)) {
      nextTags.remove(tagId);
    } else {
      nextTags.add(tagId);
    }
    _notes[idx] = note.copyWith(tagIds: nextTags, updatedAt: DateTime.now());
    notifyListeners();
  }

  @override
  VaultTag createAndAttachTag(
    String noteId,
    String name, {
    String? colorHex,
  }) {
    final cleanName = name.trim().replaceFirst('#', '').toLowerCase();
    final existing = _tags.where((t) => t.name.toLowerCase() == cleanName);
    final VaultTag tag;
    if (existing.isNotEmpty) {
      tag = existing.first;
    } else {
      final paletteColor =
          VaultColors.tagPalette[_tags.length % VaultColors.tagPalette.length];
      final hex =
          colorHex ??
          '#${(paletteColor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
      tag = VaultTag(
        id: 'tag-${_idCounter++}',
        name: cleanName,
        colorHex: hex,
      );
      _tags.add(tag);
    }

    final idx = _notes.indexWhere((n) => n.id == noteId);
    if (idx != -1 && !_notes[idx].tagIds.contains(tag.id)) {
      final note = _notes[idx];
      _notes[idx] = note.copyWith(
        tagIds: [...note.tagIds, tag.id],
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
    return tag;
  }

  @override
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  void toggleTagFilter(String tagId) {
    if (!_selectedTagIds.add(tagId)) {
      _selectedTagIds.remove(tagId);
    }
    notifyListeners();
  }

  @override
  void clearTagFilters() {
    if (_selectedTagIds.isEmpty) return;
    _selectedTagIds.clear();
    notifyListeners();
  }

  @override
  void toggleSidebar() {
    _isSidebarOpen = !_isSidebarOpen;
    notifyListeners();
  }

  @override
  void toggleInspector() {
    _isInspectorOpen = !_isInspectorOpen;
    notifyListeners();
  }

  @override
  void setViewMode(EditorViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }

  @override
  void toggleSplitPreview() {
    _viewMode = _viewMode == EditorViewMode.preview
        ? EditorViewMode.split
        : EditorViewMode.preview;
    notifyListeners();
  }

  @override
  void setSplitRatio(double ratio) {
    final clamped = ratio.clamp(0.28, 0.72);
    if ((_splitRatio - clamped).abs() < 0.002) return;
    _splitRatio = clamped;
    notifyListeners();
  }

  @override
  VaultNote openOrCreateWikilink(String targetTitle) {
    final existing = findNoteByTitle(targetTitle);
    if (existing != null) {
      selectNote(existing.id);
      return existing;
    }
    return createNote(
      title: targetTitle.trim(),
      content:
          '# ${targetTitle.trim()}\n\nCreated from a wikilink in [[${activeNote?.title ?? 'Vault'}]].\n',
    );
  }

  @override
  void setSyncStatus(VaultSyncStatus status) {
    _syncStatus = status;
    if (status == VaultSyncStatus.online) {
      _lastSyncedAt = DateTime.now();
    }
    notifyListeners();
  }

  @override
  void triggerManualSync() {
    _syncTimer?.cancel();
    if (_syncStatus == VaultSyncStatus.offline) {
      _syncStatus = VaultSyncStatus.syncing;
      notifyListeners();
      _syncTimer = Timer(const Duration(milliseconds: 900), () {
        _syncStatus = VaultSyncStatus.online;
        _lastSyncedAt = DateTime.now();
        notifyListeners();
      });
      return;
    }
    _syncStatus = VaultSyncStatus.syncing;
    notifyListeners();
    _syncTimer = Timer(const Duration(milliseconds: 800), () {
      _syncStatus = VaultSyncStatus.online;
      _lastSyncedAt = DateTime.now();
      notifyListeners();
    });
  }

  void _replaceNote(VaultNote updated) {
    final idx = _notes.indexWhere((n) => n.id == updated.id);
    if (idx == -1) return;
    _notes[idx] = updated;
    notifyListeners();
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  void _seed() {
    final now = DateTime.now();
    _tags.addAll(const [
      VaultTag(id: 'tag-arch', name: 'architecture', colorHex: '#38BDF8'),
      VaultTag(id: 'tag-crdt', name: 'crdt', colorHex: '#A78BFA'),
      VaultTag(id: 'tag-design', name: 'design', colorHex: '#34D399'),
      VaultTag(id: 'tag-daily', name: 'daily', colorHex: '#FBBF24'),
      VaultTag(id: 'tag-research', name: 'research', colorHex: '#FB7185'),
    ]);

    _notes.addAll([
      VaultNote(
        id: 'note-welcome',
        title: 'Welcome to VaultPod',
        isPinned: true,
        tagIds: const ['tag-arch', 'tag-design'],
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(minutes: 4)),
        content: '''# Welcome to VaultPod

Your **local-first** personal knowledge base powered by Serverpod 4.2 CRDT sync and SQLite.

> Write offline without friction. Every column merges automatically across devices using hybrid logical clocks.

## Core Architecture
- Explore the data model in [[CRDT Sync Architecture]]
- Review the visual tokens inside [[Design System Tokens]]
- Plan upcoming work with [[Q1 Build Checklist]]
- Sneak peek at [[Graph View Roadmap]] *(unresolved — create it in one click from the Inspector!)*

## Keyboard Shortcuts
| Shortcut | Action |
| --- | --- |
| `Ctrl+K` / `Cmd+K` | Quick Switcher |
| `Ctrl+N` / `Cmd+N` | New Note |
| `Ctrl+Shift+P` | Toggle Split / Preview |
| `Ctrl+\\` | Toggle Vault Explorer |

## Try Interactive Checklists
- [x] Enable `serverpod_offline_sync` module
- [x] Generate PostgreSQL + SQLite dual migrations
- [x] Craft dark-mode Obsidian/Slate theme
- [ ] Wire `OfflineSyncDatabaseSession` in Step 3
''',
      ),
      VaultNote(
        id: 'note-crdt',
        title: 'CRDT Sync Architecture',
        isPinned: true,
        tagIds: const ['tag-arch', 'tag-crdt'],
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(minutes: 28)),
        content: '''# CRDT Sync Architecture

VaultPod stores all user-authored knowledge inside `database: sync` models replicated between PostgreSQL and client SQLite.

## Synced Tables
1. `notes` — title, content, pin state, timestamps
2. `tags` — per-space unique `(spaceId, name)`
3. `note_tags` — join table with UUIDv5 deterministic IDs
4. `note_links` — directed wikilink graph edges

```dart
// Always update only the columns that changed so concurrent edits merge cleanly.
await Note.db.updateRow(
  session,
  note.copyWith(title: newTitle, updatedAt: DateTime.now().toUtc()),
  columns: (t) => [t.title, t.updatedAt],
);
```

## Related Notes
- Overview: [[Welcome to VaultPod]]
- Conflict handling notes: [[UUIDv5 Join Rows]]
- UI bindings: [[Q1 Build Checklist]]
''',
      ),
      VaultNote(
        id: 'note-uuid',
        title: 'UUIDv5 Join Rows',
        isPinned: false,
        tagIds: const ['tag-crdt', 'tag-research'],
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        content: '''# UUIDv5 Join Rows

In Serverpod 4.2 CRDT schemas, unique indexes cannot consist solely of `spaceId` and non-nullable foreign keys because no column can be renamed on conflict.

Instead, derive deterministic primary keys from the parent IDs:

```dart
UuidValue noteTagId(UuidValue noteId, UuidValue tagId) =>
    const Uuid().v5obj(noteId.uuid, 'tag:\${tagId.uuid}');
```

This guarantees that two offline devices tagging the same note converge on a single row automatically.

Back to [[CRDT Sync Architecture]].
''',
      ),
      VaultNote(
        id: 'note-tokens',
        title: 'Design System Tokens',
        isPinned: false,
        tagIds: const ['tag-design'],
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 5)),
        content: '''# Design System Tokens

VaultPod uses a high-contrast dark obsidian palette tailored for Flutter Web clarity.

- **Canvas**: `#0B0E14`
- **Elevated Surface**: `#131722`
- **Recessed Well**: `#080A0F`
- **1px Border**: `#22293A`
- **Wikilink Accent**: `#38BDF8`
- **Tag Accent**: `#A78BFA`
- **Online Sync**: `#34D399`

## Typography
- UI & Reading: **Inter**
- Editor & Code: **JetBrains Mono**

Referenced from [[Welcome to VaultPod]] and [[Keyboard First UX]].
''',
      ),
      VaultNote(
        id: 'note-checklist',
        title: 'Q1 Build Checklist',
        isPinned: false,
        tagIds: const ['tag-daily', 'tag-arch'],
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 9)),
        content: '''# Q1 Build Checklist

Track milestones across backend sync and Flutter Web polish.

- [x] Monorepo setup & Serverpod 4.2.0 upgrade
- [x] 4 synced `.spy.yaml` models + dual migrations
- [x] 3-pane responsive shell with live Markdown preview
- [ ] Real-time `watch()` stream integration
- [ ] Shared workspace invitations
- [ ] Ship [[Graph View Roadmap]]

See also [[CRDT Sync Architecture]] and [[Keyboard First UX]].
''',
      ),
      VaultNote(
        id: 'note-ux',
        title: 'Keyboard First UX',
        isPinned: false,
        tagIds: const ['tag-design', 'tag-daily'],
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
        content: '''# Keyboard First UX

Speed matters in a personal knowledge base. Common flows should never force a hand off the keyboard.

- Quick Switcher (`Ctrl+K`) jumps between notes or creates a missing one on `Enter`
- `Ctrl+N` spawns a new note immediately and focuses the title
- `Ctrl+Shift+P` cycles between Split and Preview modes
- `Ctrl+\\` collapses the sidebar for deep focus writing

Paired with [[Design System Tokens]].
''',
      ),
    ]);

    _activeNoteId = _notes.first.id;
  }
}
