import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vault_pod_client/vault_pod_client.dart';

import '../models/vault_models.dart';
import '../services/vault_sync_service.dart';
import '../services/wikilink_parser.dart';
import 'vault_controller.dart';

/// Production [VaultController] backed by [VaultSyncService] (Serverpod 4.2
/// local-first SQLite CRDT + continuous sync).
///
/// UI edits update optimistically in memory for zero-latency typing and are
/// flushed to local SQLite CRDT via a debounced auto-save timer (350 ms).
class SyncVaultController extends VaultController {
  SyncVaultController({
    required this.syncService,
    this.saveDebounce = const Duration(milliseconds: 350),
  }) {
    _snapshotSub = syncService.snapshotStream.listen(_applySnapshot);
    _syncStateSub = syncService.syncStateStream.listen(_applySyncState);
    _applySyncState(syncService.syncState);
    _applySnapshot(syncService.latestSnapshot);
  }

  final VaultSyncService syncService;
  final Duration saveDebounce;

  StreamSubscription<VaultSnapshot>? _snapshotSub;
  StreamSubscription<VaultSyncState>? _syncStateSub;

  final List<VaultNote> _notes = [];
  final List<VaultTag> _tags = [];
  final List<NoteLink> _noteLinks = [];
  final Set<String> _selectedTagIds = {};

  final Map<String, Timer> _pendingTitleTimers = {};
  final Map<String, String> _pendingTitleValues = {};
  final Map<String, Timer> _pendingContentTimers = {};
  final Map<String, String> _pendingContentValues = {};

  String? _activeNoteId;
  String _searchQuery = '';
  VaultSyncStatus _syncStatus = VaultSyncStatus.offline;
  bool _isAuthenticated = false;
  DateTime? _lastSyncedAt;
  String? _syncErrorMessage;
  bool _isSidebarOpen = true;
  bool _isInspectorOpen = true;
  EditorViewMode _viewMode = EditorViewMode.split;
  double _splitRatio = 0.5;
  bool _disposed = false;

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
  bool get isAuthenticated => _isAuthenticated;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  @override
  String? get syncErrorMessage => _syncErrorMessage;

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

    // Primary source of truth: persisted CRDT `NoteLink` graph edges.
    final sourceIds = <String>{
      for (final link in _noteLinks)
        if (link.targetNoteId.uuid == current.id) link.sourceNoteId.uuid,
    };

    // Also include live unsaved edits in memory while debouncing.
    final targetKey = WikilinkParser.normalizeTitle(current.title);
    final entries = <BacklinkEntry>[];
    for (final candidate in _notes) {
      if (candidate.id == current.id) continue;
      final isEdgeMatch = sourceIds.contains(candidate.id);
      final isLiveMatch =
          targetKey.isNotEmpty &&
          WikilinkParser.extractTargets(
            candidate.content,
          ).any((t) => WikilinkParser.normalizeTitle(t) == targetKey);
      if (isEdgeMatch || isLiveMatch) {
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
    final targets = WikilinkParser.extractTargets(current.content);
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
    final key = WikilinkParser.normalizeTitle(title);
    if (key.isEmpty) return null;
    for (final note in _notes) {
      if (WikilinkParser.normalizeTitle(note.title) == key) return note;
    }
    return null;
  }

  @override
  void selectNote(String noteId) {
    if (_activeNoteId == noteId) return;
    unawaited(flushPendingSaves());
    _activeNoteId = noteId;
    _safeNotify();
  }

  @override
  VaultNote createNote({
    String title = 'Untitled Note',
    String content = '',
    List<String> tagIds = const [],
  }) {
    final now = DateTime.now();
    final body = content.isEmpty ? '# $title\n\n' : content;
    final tempId = 'pending-${now.microsecondsSinceEpoch}';
    final placeholder = VaultNote(
      id: tempId,
      title: title,
      content: body,
      isPinned: false,
      createdAt: now,
      updatedAt: now,
      tagIds: List.of(tagIds),
    );
    _notes.insert(0, placeholder);
    _activeNoteId = tempId;
    _safeNotify();

    unawaited(_persistNewNote(tempId, title, body, tagIds));
    return placeholder;
  }

  Future<void> _persistNewNote(
    String tempId,
    String title,
    String content,
    List<String> tagIds,
  ) async {
    try {
      final parsedTags = tagIds
          .where((id) => !id.startsWith('pending-'))
          .map(UuidValue.fromString)
          .toList();
      final created = await syncService.createNote(
        title: title,
        content: content,
        tagIds: parsedTags,
      );
      if (_disposed) return;
      final realId = created.id?.uuid;
      if (realId != null && _activeNoteId == tempId) {
        _activeNoteId = realId;
      }
      _notes.removeWhere((n) => n.id == tempId);
      _safeNotify();
    } catch (e) {
      debugPrint('Failed to create note in local SQLite: $e');
    }
  }

  @override
  void updateActiveNoteTitle(String title) {
    final current = activeNote;
    if (current == null || current.title == title) return;

    final noteId = current.id;
    _replaceLocalNote(
      current.copyWith(title: title, updatedAt: DateTime.now()),
    );

    if (noteId.startsWith('pending-')) return;
    _pendingTitleValues[noteId] = title;
    _pendingTitleTimers[noteId]?.cancel();
    _pendingTitleTimers[noteId] = Timer(saveDebounce, () {
      unawaited(_flushTitle(noteId));
    });
  }

  @override
  void updateActiveNoteContent(String content) {
    final current = activeNote;
    if (current == null || current.content == content) return;

    final noteId = current.id;
    _replaceLocalNote(
      current.copyWith(content: content, updatedAt: DateTime.now()),
    );

    if (noteId.startsWith('pending-')) return;
    _pendingContentValues[noteId] = content;
    _pendingContentTimers[noteId]?.cancel();
    _pendingContentTimers[noteId] = Timer(saveDebounce, () {
      unawaited(_flushContent(noteId));
    });
  }

  @override
  void togglePin(String noteId) {
    final idx = _notes.indexWhere((n) => n.id == noteId);
    if (idx == -1) return;
    final nextPinned = !_notes[idx].isPinned;
    _notes[idx] = _notes[idx].copyWith(
      isPinned: nextPinned,
      updatedAt: DateTime.now(),
    );
    _safeNotify();

    if (noteId.startsWith('pending-')) return;
    unawaited(
      syncService.setNotePinned(UuidValue.fromString(noteId), nextPinned),
    );
  }

  @override
  void deleteNote(String noteId) {
    _pendingTitleTimers.remove(noteId)?.cancel();
    _pendingTitleValues.remove(noteId);
    _pendingContentTimers.remove(noteId)?.cancel();
    _pendingContentValues.remove(noteId);

    _notes.removeWhere((n) => n.id == noteId);
    if (_activeNoteId == noteId) {
      final remaining = filteredNotes;
      _activeNoteId = remaining.isNotEmpty
          ? remaining.first.id
          : (_notes.isNotEmpty ? _notes.first.id : null);
    }
    _safeNotify();

    if (noteId.startsWith('pending-')) return;
    unawaited(syncService.deleteNote(UuidValue.fromString(noteId)));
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
    _safeNotify();

    if (noteId.startsWith('pending-') || tagId.startsWith('pending-')) return;
    unawaited(
      syncService.toggleTag(
        UuidValue.fromString(noteId),
        UuidValue.fromString(tagId),
      ),
    );
  }

  @override
  VaultTag createAndAttachTag(
    String noteId,
    String name, {
    String? colorHex,
  }) {
    final cleanName = name.trim().replaceFirst('#', '').toLowerCase();
    final existing = _tags.where((t) => t.name.toLowerCase() == cleanName);
    if (existing.isNotEmpty) {
      final tag = existing.first;
      final noteIdx = _notes.indexWhere((n) => n.id == noteId);
      if (noteIdx != -1 && !_notes[noteIdx].tagIds.contains(tag.id)) {
        toggleTagOnNote(noteId, tag.id);
      }
      return tag;
    }

    final placeholder = VaultTag(
      id: 'pending-${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      colorHex: colorHex,
    );
    _tags.add(placeholder);
    _safeNotify();

    unawaited(_persistTagAndAttach(noteId, cleanName, colorHex));
    return placeholder;
  }

  Future<void> _persistTagAndAttach(
    String noteId,
    String name,
    String? colorHex,
  ) async {
    try {
      final tag = await syncService.ensureTag(name, colorHex: colorHex);
      final tagId = tag.id;
      if (tagId != null && !noteId.startsWith('pending-')) {
        await syncService.attachTag(UuidValue.fromString(noteId), tagId);
      }
    } catch (e) {
      debugPrint('Failed to create/attach tag: $e');
    }
  }

  @override
  VaultNote openOrCreateWikilink(String targetTitle) {
    final existing = findNoteByTitle(targetTitle);
    if (existing != null) {
      selectNote(existing.id);
      return existing;
    }

    final cleanTitle = targetTitle.trim();
    final sourceId = _activeNoteId;
    final now = DateTime.now();
    final tempId = 'pending-${now.microsecondsSinceEpoch}';
    final placeholder = VaultNote(
      id: tempId,
      title: cleanTitle,
      content:
          '# $cleanTitle\n\nLinked from [[${activeNote?.title ?? 'Vault'}]].\n',
      isPinned: false,
      createdAt: now,
      updatedAt: now,
    );

    _notes.insert(0, placeholder);
    _activeNoteId = tempId;
    _safeNotify();

    unawaited(_persistResolvedWikilink(tempId, cleanTitle, sourceId));
    return placeholder;
  }

  Future<void> _persistResolvedWikilink(
    String tempId,
    String targetTitle,
    String? sourceNoteId,
  ) async {
    try {
      await flushPendingSaves();
      final sourceUuid =
          (sourceNoteId != null && !sourceNoteId.startsWith('pending-'))
          ? UuidValue.fromString(sourceNoteId)
          : null;
      final created = await syncService.resolveOrCreateWikilink(
        targetTitle: targetTitle,
        sourceNoteId: sourceUuid,
      );
      if (_disposed) return;
      final realId = created.id?.uuid;
      if (realId != null && _activeNoteId == tempId) {
        _activeNoteId = realId;
      }
      _notes.removeWhere((n) => n.id == tempId);
      _safeNotify();
    } catch (e) {
      debugPrint('Failed to resolve/create wikilink "$targetTitle": $e');
    }
  }

  @override
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _safeNotify();
  }

  @override
  void toggleTagFilter(String tagId) {
    if (!_selectedTagIds.add(tagId)) {
      _selectedTagIds.remove(tagId);
    }
    _safeNotify();
  }

  @override
  void clearTagFilters() {
    if (_selectedTagIds.isEmpty) return;
    _selectedTagIds.clear();
    _safeNotify();
  }

  @override
  void toggleSidebar() {
    _isSidebarOpen = !_isSidebarOpen;
    _safeNotify();
  }

  @override
  void toggleInspector() {
    _isInspectorOpen = !_isInspectorOpen;
    _safeNotify();
  }

  @override
  void setViewMode(EditorViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    _safeNotify();
  }

  @override
  void toggleSplitPreview() {
    _viewMode = _viewMode == EditorViewMode.preview
        ? EditorViewMode.split
        : EditorViewMode.preview;
    _safeNotify();
  }

  @override
  void setSplitRatio(double ratio) {
    final clamped = ratio.clamp(0.28, 0.72);
    if ((_splitRatio - clamped).abs() < 0.002) return;
    _splitRatio = clamped;
    _safeNotify();
  }

  @override
  void setSyncStatus(VaultSyncStatus status) {
    _syncStatus = status;
    _safeNotify();
  }

  @override
  void triggerManualSync() {
    if (!syncService.isAuthenticated) return;
    unawaited(
      flushPendingSaves().then((_) => syncService.syncOnce()),
    );
  }

  @override
  Future<void> flushPendingSaves() async {
    final titleIds = List<String>.of(_pendingTitleValues.keys);
    final contentIds = List<String>.of(_pendingContentValues.keys);
    for (final id in titleIds) {
      await _flushTitle(id);
    }
    for (final id in contentIds) {
      await _flushContent(id);
    }
  }

  Future<void> _flushTitle(String noteId) async {
    _pendingTitleTimers.remove(noteId)?.cancel();
    final pendingTitle = _pendingTitleValues.remove(noteId);
    if (pendingTitle == null) return;
    try {
      await syncService.updateNoteTitle(
        UuidValue.fromString(noteId),
        pendingTitle,
      );
    } catch (e) {
      debugPrint('Failed to persist note title: $e');
    }
  }

  Future<void> _flushContent(String noteId) async {
    _pendingContentTimers.remove(noteId)?.cancel();
    final pendingContent = _pendingContentValues.remove(noteId);
    if (pendingContent == null) return;
    try {
      await syncService.updateNoteContent(
        UuidValue.fromString(noteId),
        pendingContent,
      );
    } catch (e) {
      debugPrint('Failed to persist note content: $e');
    }
  }

  void _applySnapshot(VaultSnapshot snapshot) {
    if (_disposed) return;

    final tagIdsByNoteId = <String, List<String>>{};
    for (final nt in snapshot.noteTags) {
      tagIdsByNoteId.putIfAbsent(nt.noteId.uuid, () => []).add(nt.tagId.uuid);
    }

    _tags
      ..clear()
      ..addAll(
        snapshot.tags.map(
          (t) => VaultTag(
            id: t.id!.uuid,
            name: t.name,
            colorHex: t.colorHex,
          ),
        ),
      );

    _noteLinks
      ..clear()
      ..addAll(snapshot.noteLinks);

    final validTagIds = _tags.map((t) => t.id).toSet();
    _selectedTagIds.removeWhere((id) => !validTagIds.contains(id));

    // Preserve any in-flight optimistic edits while debouncing.
    final nextNotes = snapshot.notes.map((n) {
      final id = n.id!.uuid;
      final effectiveTitle = _pendingTitleValues[id] ?? n.title;
      final effectiveContent = _pendingContentValues[id] ?? n.content;
      return VaultNote(
        id: id,
        title: effectiveTitle,
        content: effectiveContent,
        isPinned: n.isPinned,
        createdAt: n.createdAt.toLocal(),
        updatedAt: n.updatedAt.toLocal(),
        tagIds: tagIdsByNoteId[id] ?? const [],
      );
    }).toList();

    _notes
      ..clear()
      ..addAll(nextNotes);

    if (_activeNoteId == null ||
        (!_activeNoteId!.startsWith('pending-') &&
            !_notes.any((n) => n.id == _activeNoteId))) {
      _activeNoteId = _notes.isNotEmpty ? _notes.first.id : null;
    }

    _safeNotify();
  }

  void _applySyncState(VaultSyncState state) {
    if (_disposed) return;
    _syncStatus = state.status;
    _isAuthenticated = state.isAuthenticated;
    _lastSyncedAt = state.lastSyncedAt;
    _syncErrorMessage = state.errorMessage;
    _safeNotify();
  }

  void _replaceLocalNote(VaultNote updated) {
    final idx = _notes.indexWhere((n) => n.id == updated.id);
    if (idx == -1) return;
    _notes[idx] = updated;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final timer in _pendingTitleTimers.values) {
      timer.cancel();
    }
    for (final timer in _pendingContentTimers.values) {
      timer.cancel();
    }
    _pendingTitleTimers.clear();
    _pendingContentTimers.clear();
    _snapshotSub?.cancel();
    _syncStateSub?.cancel();
    super.dispose();
  }
}
