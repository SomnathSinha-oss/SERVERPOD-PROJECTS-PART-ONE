import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:serverpod_offline_sync_client/offline_sync.dart';
import 'package:vault_pod_client/vault_pod_client.dart';

import '../models/vault_models.dart';
import '../theme/vault_theme.dart';
import 'wikilink_parser.dart';

/// Immutable snapshot of all CRDT-synced tables in the local SQLite database.
@immutable
class VaultSnapshot {
  const VaultSnapshot({
    required this.notes,
    required this.tags,
    required this.noteTags,
    required this.noteLinks,
  });

  static const empty = VaultSnapshot(
    notes: [],
    tags: [],
    noteTags: [],
    noteLinks: [],
  );

  final List<Note> notes;
  final List<Tag> tags;
  final List<NoteTag> noteTags;
  final List<NoteLink> noteLinks;
}

/// Sync state emitted by [VaultSyncService].
@immutable
class VaultSyncState {
  const VaultSyncState({
    required this.status,
    required this.isAuthenticated,
    this.lastSyncedAt,
    this.errorMessage,
  });

  final VaultSyncStatus status;
  final bool isAuthenticated;
  final DateTime? lastSyncedAt;
  final String? errorMessage;
}

/// Local-first SQLite CRDT engine service for VaultPod.
///
/// Opens an [OfflineSyncDatabaseSession] via `client.createSyncSession(...)`,
/// exposes CRDT-safe ORM CRUD (`Note.db`, `Tag.db`, `NoteTag.db`, `NoteLink.db`),
/// keeps `NoteLink` edges reconciled on save, seeds starter notes on first run,
/// and manages `client.offlineSync.syncContinuously(...)` when authenticated.
class VaultSyncService {
  VaultSyncService({
    required this.client,
    this.isDebugMode = kDebugMode,
  });

  final Client client;
  final bool isDebugMode;

  /// Deterministic UUID used as `persistentUserId` when browsing offline
  /// before signing in, so local SQLite CRDT works cleanly without auth errors.
  static final UuidValue localDemoUserId = const Uuid().v5obj(
    Namespace.url.value,
    'vaultpod:local-demo-vault',
  );

  OfflineSyncDatabaseSession? _session;
  UuidValue? _activeUserId;
  bool _isAuthenticatedSession = false;
  bool _disposed = false;
  bool _syncDisabledForError = false;
  bool _syncOnceInFlight = false;
  Future<void> _initQueue = Future<void>.value();

  /// Upper bound on a single manual [syncOnce] exchange so the pill can never
  /// remain stuck on `Syncing` if the network or server stream stalls.
  static const Duration syncOnceTimeout = Duration(seconds: 15);

  OfflineSyncSubscription? _syncSubscription;
  Timer? _reconnectTimer;
  final List<StreamSubscription<dynamic>> _watchSubscriptions = [];

  final _snapshotController = StreamController<VaultSnapshot>.broadcast();
  final _syncStateController = StreamController<VaultSyncState>.broadcast();

  VaultSnapshot _latestSnapshot = VaultSnapshot.empty;
  VaultSyncState _syncState = const VaultSyncState(
    status: VaultSyncStatus.offline,
    isAuthenticated: false,
  );

  /// Reactive stream of the full local vault state.
  Stream<VaultSnapshot> get snapshotStream => _snapshotController.stream;

  /// Most recent cached local vault snapshot.
  VaultSnapshot get latestSnapshot => _latestSnapshot;

  /// Reactive stream of sync connection / replication status.
  Stream<VaultSyncState> get syncStateStream => _syncStateController.stream;

  /// Current sync status snapshot.
  VaultSyncState get syncState => _syncState;

  /// True when backed by an authenticated server sync session.
  bool get isAuthenticated => _isAuthenticatedSession;

  /// The active personal space owner UUID.
  UuidValue get activeUserId => _activeUserId ?? localDemoUserId;

  /// Initializes (or switches) the local SQLite CRDT session.
  ///
  /// Serialized internally so rapid auth events cannot race and leave the sync
  /// status pill stuck on `Syncing`. When [authenticatedUserId] is non-null,
  /// opens that user's local database and starts
  /// `client.offlineSync.syncContinuously(...)`. Otherwise opens the local
  /// offline demo vault without making unauthenticated server calls.
  Future<void> initialize({UuidValue? authenticatedUserId}) {
    final next = _initQueue.then(
      (_) => _initializeInternal(authenticatedUserId: authenticatedUserId),
    );
    _initQueue = next.catchError((Object _) {});
    return next;
  }

  Future<void> _initializeInternal({UuidValue? authenticatedUserId}) async {
    if (_disposed) return;

    final nextUserId = authenticatedUserId ?? localDemoUserId;
    final nextIsAuth = authenticatedUserId != null;

    if (_session != null &&
        _activeUserId == nextUserId &&
        _isAuthenticatedSession == nextIsAuth) {
      if (nextIsAuth) {
        if (_syncDisabledForError) {
          _updateSyncState(
            VaultSyncState(
              status: VaultSyncStatus.error,
              isAuthenticated: true,
              lastSyncedAt: _syncState.lastSyncedAt,
              errorMessage: _syncState.errorMessage,
            ),
          );
        } else if (_syncSubscription == null && !_syncOnceInFlight) {
          _startContinuousSync();
        } else if (!_syncOnceInFlight) {
          // Stream is already open and healthy — ensure pill reflects Synced.
          _updateSyncState(
            VaultSyncState(
              status: VaultSyncStatus.online,
              isAuthenticated: true,
              lastSyncedAt: _syncState.lastSyncedAt ?? DateTime.now(),
            ),
          );
        }
      }
      return;
    }

    await _teardownSession();

    _activeUserId = nextUserId;
    _isAuthenticatedSession = nextIsAuth;
    _syncDisabledForError = false;

    final dbFileName = nextIsAuth
        ? 'vault_pod_${nextUserId.uuid}.db'
        : 'vault_pod_local_demo.db';
    final dbPath = await _resolveDatabasePath(dbFileName);

    final session = await client.createSyncSession(
      dbPath,
      isDebugMode: isDebugMode,
      persistentUserId: nextUserId,
    );

    if (_disposed) {
      await session.close();
      return;
    }

    _session = session;
    await _seedIfEmpty(session, nextUserId);
    await _refreshSnapshot(session);
    _attachWatchers(session);

    if (nextIsAuth) {
      _startContinuousSync();
    } else {
      _updateSyncState(
        const VaultSyncState(
          status: VaultSyncStatus.offline,
          isAuthenticated: false,
        ),
      );
    }
  }

  /// Runs a single push/pull CRDT sync exchange when authenticated.
  ///
  /// Cancels any active continuous stream while running so two sync streams do
  /// not contend on the same SQLite session, applies [syncOnceTimeout], and
  /// always transitions out of `Syncing` to `Synced` (`online`), `Offline`, or
  /// `Sync error` (`error`).
  Future<void> syncOnce() async {
    final session = _session;
    if (session == null || !_isAuthenticatedSession || _disposed) {
      return;
    }
    if (_syncOnceInFlight) return;

    _syncOnceInFlight = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    // Detach any open continuous stream so syncOnce never contends with it.
    final prevSub = _syncSubscription;
    _syncSubscription = null;

    _updateSyncState(
      VaultSyncState(
        status: VaultSyncStatus.syncing,
        isAuthenticated: true,
        lastSyncedAt: _syncState.lastSyncedAt,
      ),
    );

    var shouldRestartContinuous = false;
    try {
      if (prevSub != null) {
        await prevSub.cancel();
      }
      if (_disposed || _session != session || !_isAuthenticatedSession) {
        return;
      }

      await client.offlineSync
          .syncOnce(
            session,
            onMergeSuccess: _handleMergeEvent,
          )
          .timeout(syncOnceTimeout);

      if (_disposed || _session != session) return;
      _syncDisabledForError = false;
      _updateSyncState(
        VaultSyncState(
          status: VaultSyncStatus.online,
          isAuthenticated: true,
          lastSyncedAt: DateTime.now(),
        ),
      );
      await _refreshSnapshot(session);
      shouldRestartContinuous = true;
    } on OfflineSyncTablesHashMismatchException catch (e) {
      _syncDisabledForError = true;
      _updateSyncState(
        VaultSyncState(
          status: VaultSyncStatus.error,
          isAuthenticated: true,
          lastSyncedAt: _syncState.lastSyncedAt,
          errorMessage: 'Schema mismatch with server: $e',
        ),
      );
    } on OfflineSyncIntegrityViolationException catch (e) {
      _syncDisabledForError = true;
      _updateSyncState(
        VaultSyncState(
          status: VaultSyncStatus.error,
          isAuthenticated: true,
          lastSyncedAt: _syncState.lastSyncedAt,
          errorMessage: 'Sync integrity conflict: $e',
        ),
      );
    } catch (e) {
      if (_disposed || _session != session) return;
      _updateSyncState(
        VaultSyncState(
          status: VaultSyncStatus.offline,
          isAuthenticated: true,
          lastSyncedAt: _syncState.lastSyncedAt,
          errorMessage: '$e',
        ),
      );
      _scheduleReconnect();
    } finally {
      _syncOnceInFlight = false;
      if (shouldRestartContinuous &&
          !_disposed &&
          _session == session &&
          _isAuthenticatedSession &&
          !_syncDisabledForError) {
        _startContinuousSync(markSyncing: false);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Offline-first CRDT CRUD Operations
  // ---------------------------------------------------------------------------

  /// Inserts a new [Note] into local SQLite and reconciles its wikilink edges.
  Future<Note> createNote({
    required String title,
    String content = '',
    List<UuidValue> tagIds = const [],
  }) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    final body = content.isEmpty ? '# $title\n\n' : content;

    final inserted = await Note.db.insertRow(
      session,
      Note(
        title: title,
        content: body,
        isPinned: false,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final noteId = inserted.id;
    if (noteId != null && tagIds.isNotEmpty) {
      final joins = [
        for (final tId in tagIds)
          NoteTag(
            id: WikilinkParser.noteTagId(noteId, tId),
            noteId: noteId,
            tagId: tId,
          ),
      ];
      await NoteTag.db.insert(session, joins, ignoreConflicts: true);
    }

    if (noteId != null) {
      await reconcileWikilinksForNote(noteId);
      await _reconcileIncomingLinksMatchingTitle(inserted.title);
    }

    await _refreshSnapshot(session);
    return inserted;
  }

  /// Updates only `title` and `updatedAt` (CRDT column-level merge safe) and
  /// reconciles any backlinks that may now match or unmatch the new title.
  Future<void> updateNoteTitle(UuidValue noteId, String title) async {
    final session = _requireSession();
    final existing = await Note.db.findById(session, noteId);
    if (existing == null || existing.title == title) return;

    final previousTitle = existing.title;
    final now = DateTime.now().toUtc();
    await Note.db.updateRow(
      session,
      existing.copyWith(title: title, updatedAt: now),
      columns: (t) => [t.title, t.updatedAt],
    );

    await _reconcileIncomingLinksMatchingTitle(previousTitle);
    await _reconcileIncomingLinksMatchingTitle(title);
    await _refreshSnapshot(session);
  }

  /// Updates only `content` and `updatedAt` (CRDT column-level merge safe)
  /// and reconciles outgoing `NoteLink` edges from `[[wikilinks]]`.
  Future<void> updateNoteContent(UuidValue noteId, String content) async {
    final session = _requireSession();
    final existing = await Note.db.findById(session, noteId);
    if (existing == null || existing.content == content) return;

    final now = DateTime.now().toUtc();
    await Note.db.updateRow(
      session,
      existing.copyWith(content: content, updatedAt: now),
      columns: (t) => [t.content, t.updatedAt],
    );

    await reconcileWikilinksForNote(noteId);
    await _refreshSnapshot(session);
  }

  /// Toggles only `isPinned` and `updatedAt` on a note.
  Future<void> setNotePinned(UuidValue noteId, bool isPinned) async {
    final session = _requireSession();
    final existing = await Note.db.findById(session, noteId);
    if (existing == null || existing.isPinned == isPinned) return;

    await Note.db.updateRow(
      session,
      existing.copyWith(isPinned: isPinned, updatedAt: DateTime.now().toUtc()),
      columns: (t) => [t.isPinned, t.updatedAt],
    );
    await _refreshSnapshot(session);
  }

  /// Deletes a note (tombstone propagates via `onDelete=Cascade` to `NoteTag`
  /// and `NoteLink` rows).
  Future<void> deleteNote(UuidValue noteId) async {
    final session = _requireSession();
    final existing = await Note.db.findById(session, noteId);
    if (existing == null) return;
    await Note.db.deleteRow(session, existing);
    await _refreshSnapshot(session);
  }

  /// Ensures a [Tag] with [name] exists in the user's space using a
  /// deterministic UUIDv5 primary key, returning the stored row.
  Future<Tag> ensureTag(String name, {String? colorHex}) async {
    final session = _requireSession();
    final cleanName = name.trim().replaceFirst('#', '').toLowerCase();
    final existingTags = await Tag.db.find(session);
    for (final tag in existingTags) {
      if (WikilinkParser.normalizeTitle(tag.name) == cleanName) {
        return tag;
      }
    }

    final paletteColor = VaultColors
        .tagPalette[existingTags.length % VaultColors.tagPalette.length];
    final hex =
        colorHex ??
        '#${(paletteColor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

    final deterministicId = WikilinkParser.tagId(activeUserId, cleanName);
    final candidate = Tag(
      id: deterministicId,
      name: cleanName,
      colorHex: hex,
    );

    await Tag.db.insert(session, [candidate], ignoreConflicts: true);
    final stored = await Tag.db.findById(session, deterministicId);
    await _refreshSnapshot(session);
    return stored ?? candidate;
  }

  /// Attaches [tagId] to [noteId] via a deterministic UUIDv5 `NoteTag` row.
  Future<void> attachTag(UuidValue noteId, UuidValue tagId) async {
    final session = _requireSession();
    final join = NoteTag(
      id: WikilinkParser.noteTagId(noteId, tagId),
      noteId: noteId,
      tagId: tagId,
    );
    await NoteTag.db.insert(session, [join], ignoreConflicts: true);
    await _refreshSnapshot(session);
  }

  /// Detaches [tagId] from [noteId].
  Future<void> detachTag(UuidValue noteId, UuidValue tagId) async {
    final session = _requireSession();
    await NoteTag.db.deleteWhere(
      session,
      where: (t) => t.noteId.equals(noteId) & t.tagId.equals(tagId),
      noReturn: true,
    );
    await _refreshSnapshot(session);
  }

  /// Toggles a `NoteTag` link between [noteId] and [tagId].
  Future<void> toggleTag(UuidValue noteId, UuidValue tagId) async {
    final session = _requireSession();
    final existing = await NoteTag.db.findFirstRow(
      session,
      where: (t) => t.noteId.equals(noteId) & t.tagId.equals(tagId),
    );
    if (existing != null) {
      await NoteTag.db.deleteRow(session, existing);
    } else {
      await NoteTag.db.insert(
        session,
        [
          NoteTag(
            id: WikilinkParser.noteTagId(noteId, tagId),
            noteId: noteId,
            tagId: tagId,
          ),
        ],
        ignoreConflicts: true,
      );
    }
    await _refreshSnapshot(session);
  }

  /// Reconciles `NoteLink` edges for [sourceNoteId] against the `[[wikilinks]]`
  /// parsed from that note's current Markdown content.
  Future<void> reconcileWikilinksForNote(UuidValue sourceNoteId) async {
    final session = _requireSession();
    final source = await Note.db.findById(session, sourceNoteId);
    if (source == null) return;

    final allNotes = await Note.db.find(session);
    final existingLinks = await NoteLink.db.find(
      session,
      where: (t) => t.sourceNoteId.equals(sourceNoteId),
    );

    final diff = WikilinkParser.reconcile(
      sourceNote: source,
      allNotes: allNotes,
      existingOutgoingLinks: existingLinks,
    );

    if (diff.isEmpty) return;

    if (diff.toDelete.isNotEmpty) {
      await NoteLink.db.delete(session, diff.toDelete, noReturn: true);
    }
    if (diff.toInsert.isNotEmpty) {
      await NoteLink.db.insert(
        session,
        diff.toInsert,
        ignoreConflicts: true,
        noReturn: true,
      );
    }
  }

  /// Finds the note matching [targetTitle] (case-insensitive) or creates it
  /// immediately in local SQLite, links [sourceNoteId] -> new note, and returns
  /// the resolved note.
  Future<Note> resolveOrCreateWikilink({
    required String targetTitle,
    UuidValue? sourceNoteId,
  }) async {
    final session = _requireSession();
    final cleanTitle = targetTitle.trim();
    final key = WikilinkParser.normalizeTitle(cleanTitle);

    final notes = await Note.db.find(session);
    for (final note in notes) {
      if (WikilinkParser.normalizeTitle(note.title) == key) {
        return note;
      }
    }

    String originTitle = 'Vault';
    if (sourceNoteId != null) {
      final origin = await Note.db.findById(session, sourceNoteId);
      if (origin != null && origin.title.trim().isNotEmpty) {
        originTitle = origin.title.trim();
      }
    }

    final created = await createNote(
      title: cleanTitle,
      content: '# $cleanTitle\n\nLinked from [[$originTitle]].\n',
    );

    final createdId = created.id;
    if (sourceNoteId != null &&
        createdId != null &&
        sourceNoteId != createdId) {
      await NoteLink.db.insert(
        session,
        [
          NoteLink(
            id: WikilinkParser.linkId(sourceNoteId, createdId),
            sourceNoteId: sourceNoteId,
            targetNoteId: createdId,
          ),
        ],
        ignoreConflicts: true,
        noReturn: true,
      );
      await _refreshSnapshot(session);
    }

    return created;
  }

  /// Queries all notes linking *to* [targetNoteId] via `NoteLink`.
  Future<List<Note>> getBacklinks(UuidValue targetNoteId) async {
    final session = _requireSession();
    final links = await NoteLink.db.find(
      session,
      where: (t) => t.targetNoteId.equals(targetNoteId),
    );
    final sourceIds = links.map((l) => l.sourceNoteId).toSet();
    if (sourceIds.isEmpty) return const [];
    final notes = await Note.db.find(
      session,
      where: (t) => t.id.inSet(sourceIds),
    );
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  /// Queries all resolved outgoing target notes linked from [sourceNoteId].
  Future<List<Note>> getOutgoingLinkedNotes(UuidValue sourceNoteId) async {
    final session = _requireSession();
    final links = await NoteLink.db.find(
      session,
      where: (t) => t.sourceNoteId.equals(sourceNoteId),
    );
    final targetIds = links.map((l) => l.targetNoteId).toSet();
    if (targetIds.isEmpty) return const [];
    return Note.db.find(
      session,
      where: (t) => t.id.inSet(targetIds),
      orderBy: (t) => t.title,
    );
  }

  /// Cleanly stops sync, cancels reactive watchers, and closes SQLite.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _teardownSession();
    await _snapshotController.close();
    await _syncStateController.close();
  }

  // ---------------------------------------------------------------------------
  // Internals: Watchers, Sync Lifecycle, First-Run Seeding
  // ---------------------------------------------------------------------------

  OfflineSyncDatabaseSession _requireSession() {
    final session = _session;
    if (session == null) {
      throw StateError('VaultSyncService has not been initialized yet.');
    }
    return session;
  }

  Future<void> _reconcileIncomingLinksMatchingTitle(String title) async {
    final key = WikilinkParser.normalizeTitle(title);
    if (key.isEmpty) return;
    final session = _session;
    if (session == null) return;

    final allNotes = await Note.db.find(session);
    for (final candidate in allNotes) {
      final candidateId = candidate.id;
      if (candidateId == null) continue;
      final targets = WikilinkParser.extractTargets(candidate.content);
      final referencesTitle = targets.any(
        (t) => WikilinkParser.normalizeTitle(t) == key,
      );
      if (referencesTitle) {
        await reconcileWikilinksForNote(candidateId);
      }
    }
  }

  void _attachWatchers(OfflineSyncDatabaseSession session) {
    Future<void> scheduleRefresh() async {
      if (_disposed || _session != session) return;
      await _refreshSnapshot(session);
    }

    _watchSubscriptions.addAll([
      Note.db
          .watch(session)
          .listen(
            (_) => unawaited(scheduleRefresh()),
            onError: (Object error) {
              debugPrint('Note.db.watch error: $error');
            },
          ),
      Tag.db
          .watch(session, orderBy: (t) => t.name)
          .listen(
            (_) => unawaited(scheduleRefresh()),
            onError: (Object error) {
              debugPrint('Tag.db.watch error: $error');
            },
          ),
      NoteTag.db
          .watch(session)
          .listen(
            (_) => unawaited(scheduleRefresh()),
            onError: (Object error) {
              debugPrint('NoteTag.db.watch error: $error');
            },
          ),
      NoteLink.db
          .watch(session)
          .listen(
            (_) => unawaited(scheduleRefresh()),
            onError: (Object error) {
              debugPrint('NoteLink.db.watch error: $error');
            },
          ),
    ]);
  }

  Future<void> _refreshSnapshot(OfflineSyncDatabaseSession session) async {
    if (_disposed || _session != session) return;
    final results = await Future.wait([
      Note.db.find(session),
      Tag.db.find(session, orderBy: (t) => t.name),
      NoteTag.db.find(session),
      NoteLink.db.find(session),
    ]);

    if (_disposed || _session != session) return;
    final notes = (results[0] as List<Note>)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _latestSnapshot = VaultSnapshot(
      notes: notes,
      tags: results[1] as List<Tag>,
      noteTags: results[2] as List<NoteTag>,
      noteLinks: results[3] as List<NoteLink>,
    );
    if (!_snapshotController.isClosed) {
      _snapshotController.add(_latestSnapshot);
    }
  }

  void _startContinuousSync({bool markSyncing = true}) {
    final session = _session;
    if (session == null ||
        !_isAuthenticatedSession ||
        _disposed ||
        _syncDisabledForError ||
        _syncOnceInFlight) {
      return;
    }

    _reconnectTimer?.cancel();
    if (_syncSubscription != null) {
      if (_syncState.status == VaultSyncStatus.syncing) {
        _updateSyncState(
          VaultSyncState(
            status: VaultSyncStatus.online,
            isAuthenticated: true,
            lastSyncedAt: _syncState.lastSyncedAt ?? DateTime.now(),
          ),
        );
      }
      return;
    }

    if (markSyncing) {
      _updateSyncState(
        VaultSyncState(
          status: VaultSyncStatus.syncing,
          isAuthenticated: true,
          lastSyncedAt: _syncState.lastSyncedAt,
        ),
      );
    }

    try {
      final subscription = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: _handleMergeEvent,
      );
      _syncSubscription = subscription;

      // Stream opened cleanly — transition from Syncing to Synced. Subsequent
      // onMergeSuccess events refresh lastSyncedAt, and close/error moves back
      // to Offline/Error.
      _updateSyncState(
        VaultSyncState(
          status: VaultSyncStatus.online,
          isAuthenticated: true,
          lastSyncedAt: _syncState.lastSyncedAt ?? DateTime.now(),
        ),
      );

      unawaited(
        subscription.done.then(
          (_) {
            // Ignore completion caused by an intentional cancel in syncOnce/teardown.
            if (_syncSubscription != subscription) return;
            _syncSubscription = null;
            if (_disposed || !_isAuthenticatedSession) return;
            _updateSyncState(
              VaultSyncState(
                status: VaultSyncStatus.offline,
                isAuthenticated: true,
                lastSyncedAt: _syncState.lastSyncedAt,
              ),
            );
            _scheduleReconnect();
          },
          onError: (Object error) {
            if (_syncSubscription != subscription) return;
            _syncSubscription = null;
            if (_disposed || !_isAuthenticatedSession) return;

            if (error is OfflineSyncTablesHashMismatchException ||
                error is OfflineSyncIntegrityViolationException) {
              _syncDisabledForError = true;
              _updateSyncState(
                VaultSyncState(
                  status: VaultSyncStatus.error,
                  isAuthenticated: true,
                  lastSyncedAt: _syncState.lastSyncedAt,
                  errorMessage: '$error',
                ),
              );
              return;
            }

            _updateSyncState(
              VaultSyncState(
                status: VaultSyncStatus.offline,
                isAuthenticated: true,
                lastSyncedAt: _syncState.lastSyncedAt,
                errorMessage: '$error',
              ),
            );
            _scheduleReconnect();
          },
        ),
      );
    } catch (e) {
      _updateSyncState(
        VaultSyncState(
          status: VaultSyncStatus.offline,
          isAuthenticated: true,
          lastSyncedAt: _syncState.lastSyncedAt,
          errorMessage: '$e',
        ),
      );
      _scheduleReconnect();
    }
  }

  void _handleMergeEvent(OfflineSyncMergeEvent event) {
    if (_disposed) return;
    _updateSyncState(
      VaultSyncState(
        status: VaultSyncStatus.online,
        isAuthenticated: true,
        lastSyncedAt: DateTime.now(),
      ),
    );
    final session = _session;
    if (session != null && event is OfflineSyncReceivedMerge) {
      unawaited(_refreshSnapshot(session));
    }
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    if (_disposed || !_isAuthenticatedSession || _syncDisabledForError) return;
    _reconnectTimer = Timer(const Duration(seconds: 6), () {
      if (_disposed || !_isAuthenticatedSession || _syncDisabledForError) {
        return;
      }
      _startContinuousSync();
    });
  }

  void _updateSyncState(VaultSyncState next) {
    _syncState = next;
    if (!_syncStateController.isClosed) {
      _syncStateController.add(next);
    }
  }

  Future<void> _teardownSession() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    final syncSub = _syncSubscription;
    _syncSubscription = null;
    if (syncSub != null) {
      await syncSub.cancel();
    }

    for (final sub in _watchSubscriptions) {
      await sub.cancel();
    }
    _watchSubscriptions.clear();

    final session = _session;
    _session = null;
    if (session != null) {
      await session.close();
    }
  }

  Future<String> _resolveDatabasePath(String fileName) async {
    if (kIsWeb) return fileName;
    final dir = await getApplicationSupportDirectory();
    return p.join(dir.path, fileName);
  }

  /// Seeds 3 interconnected starter notes with tags and `[[wikilinks]]` if the
  /// local vault is completely empty on first launch.
  Future<void> _seedIfEmpty(
    OfflineSyncDatabaseSession session,
    UuidValue spaceUuid,
  ) async {
    final existingCount = await Note.db.count(session);
    if (existingCount > 0) return;

    final now = DateTime.now().toUtc();

    final tagGuide = Tag(
      id: WikilinkParser.tagId(spaceUuid, 'guide'),
      name: 'guide',
      colorHex: '#34D399',
    );
    final tagArch = Tag(
      id: WikilinkParser.tagId(spaceUuid, 'architecture'),
      name: 'architecture',
      colorHex: '#38BDF8',
    );
    final tagDaily = Tag(
      id: WikilinkParser.tagId(spaceUuid, 'daily'),
      name: 'daily',
      colorHex: '#FBBF24',
    );

    await Tag.db.insert(
      session,
      [tagGuide, tagArch, tagDaily],
      ignoreConflicts: true,
    );

    final welcomeId = const Uuid().v5obj(spaceUuid.uuid, 'seed:welcome');
    final archId = const Uuid().v5obj(spaceUuid.uuid, 'seed:architecture');
    final dailyId = const Uuid().v5obj(spaceUuid.uuid, 'seed:daily');

    final welcomeNote = Note(
      id: welcomeId,
      title: 'Welcome to VaultPod',
      isPinned: true,
      createdAt: now.subtract(const Duration(minutes: 15)),
      updatedAt: now.subtract(const Duration(minutes: 2)),
      content: '''# Welcome to VaultPod

Your **local-first** personal knowledge base powered by Serverpod 4.2 CRDT sync and SQLite.

> Every note, tag, and `[[wikilink]]` is written directly to local SQLite first and replicates seamlessly when you sign in.

## Explore Your Starter Vault
- Deep dive into [[Architecture Notes]]
- Capture quick thoughts in [[Daily Scratchpad]]
- Try clicking [[Graph View Roadmap]] to create a missing note in one click

## Quick Checklist
- [x] Open local SQLite CRDT session
- [x] Seed interconnected starter notes
- [ ] Sign in to enable continuous cloud sync
''',
    );

    final archNote = Note(
      id: archId,
      title: 'Architecture Notes',
      isPinned: false,
      createdAt: now.subtract(const Duration(minutes: 12)),
      updatedAt: now.subtract(const Duration(minutes: 6)),
      content: '''# Architecture Notes

VaultPod pairs a Flutter Web UI with Serverpod's native CRDT replication engine.

## Synced Data Model
| Table | Purpose |
| --- | --- |
| `notes` | Title, Markdown body, pin flag, timestamps |
| `tags` | Per-space unique `(spaceId, name)` |
| `note_tags` | UUIDv5 join rows between notes & tags |
| `note_links` | Directed `[[wikilink]]` graph edges |

```dart
// Column-narrowed update preserves concurrent offline edits:
await Note.db.updateRow(
  session,
  note.copyWith(title: nextTitle, updatedAt: DateTime.now().toUtc()),
  columns: (t) => [t.title, t.updatedAt],
);
```

Related: [[Welcome to VaultPod]] • [[Daily Scratchpad]]
''',
    );

    final dailyNote = Note(
      id: dailyId,
      title: 'Daily Scratchpad',
      isPinned: false,
      createdAt: now.subtract(const Duration(minutes: 10)),
      updatedAt: now.subtract(const Duration(minutes: 8)),
      content: '''# Daily Scratchpad

A lightweight capture space for ideas, snippets, and follow-ups.

- [x] Test `Ctrl+K` Quick Switcher
- [ ] Refine [[Architecture Notes]] for shared spaces
- [ ] Add notes for [[Graph View Roadmap]]

Back to [[Welcome to VaultPod]].
''',
    );

    await Note.db.insert(
      session,
      [welcomeNote, archNote, dailyNote],
      ignoreConflicts: true,
    );

    await NoteTag.db.insert(
      session,
      [
        NoteTag(
          id: WikilinkParser.noteTagId(welcomeId, tagGuide.id!),
          noteId: welcomeId,
          tagId: tagGuide.id!,
        ),
        NoteTag(
          id: WikilinkParser.noteTagId(archId, tagArch.id!),
          noteId: archId,
          tagId: tagArch.id!,
        ),
        NoteTag(
          id: WikilinkParser.noteTagId(dailyId, tagDaily.id!),
          noteId: dailyId,
          tagId: tagDaily.id!,
        ),
      ],
      ignoreConflicts: true,
    );

    // Build initial NoteLink graph edges directly from the seeded Markdown.
    await reconcileWikilinksForNote(welcomeId);
    await reconcileWikilinksForNote(archId);
    await reconcileWikilinksForNote(dailyId);
  }
}
