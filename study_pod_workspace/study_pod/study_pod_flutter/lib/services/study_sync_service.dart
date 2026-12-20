import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';
import 'package:study_pod_client/study_pod_client.dart';

import '../controllers/study_controller.dart';
import '../utils/formatters.dart';
import 'study_engine.dart';

/// Deterministic UUID reserved for the local-only offline vault when launched
/// without signing in against a backend server.
final UuidValue localOfflineVaultUserId = const Uuid().v5obj(
  Namespace.url.value,
  'https://studypod.local/offline-vault',
);

/// Local-first SQLite CRDT implementation of [StudyController] backed by
/// Serverpod 4.2's `OfflineSyncDatabaseSession`.
///
/// All reads and writes execute locally first with instant optimistic UI
/// updates. When authenticated, [syncOnce] followed by [syncContinuously]
/// replicates changes with the Serverpod backend and settles cleanly to
/// [StudySyncState.synced] or falls back to [StudySyncState.offline].
class StudySyncService extends StudyController {
  StudySyncService({
    required this.client,
    required this.userId,
    this.remoteSyncEnabled = true,
    this.databasePath,
    this.syncOnceTimeout = const Duration(seconds: 8),
    this.reconnectDelay = const Duration(seconds: 12),
  });

  final Client client;
  final UuidValue userId;
  final bool remoteSyncEnabled;
  final String? databasePath;
  final Duration syncOnceTimeout;
  final Duration reconnectDelay;

  static const Uuid _uuid = Uuid();

  OfflineSyncDatabaseSession? _session;
  OfflineSyncSubscription? _syncSubscription;
  Timer? _retryTimer;

  final List<StreamSubscription<dynamic>> _watchSubscriptions = [];
  final Map<String, int> _questionVotes = {};
  final Map<String, int> _answerVotes = {};

  List<StudyMember> _members = const [];
  List<DoubtQuestion> _questions = const [];
  List<DoubtAnswer> _answers = const [];
  List<ReputationEvent> _reputationEvents = const [];

  UuidValue? _activeMemberId;
  StudySyncState _syncState = StudySyncState.offline;
  DateTime? _lastSyncedAt;
  String? _syncError;
  bool _isInitialized = false;
  bool _isDisposed = false;
  bool _isSyncInFlight = false;
  bool _fatalSyncError = false;

  bool get isInitialized => _isInitialized;

  @override
  StudySyncState get syncState => _syncState;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  @override
  String? get syncError => _syncError;

  @override
  List<StudyMember> get members => List.unmodifiable(_members);

  @override
  StudyMember? get activeMember {
    final id = _activeMemberId;
    if (id == null) return _members.isEmpty ? null : _members.first;
    return memberById(id) ?? (_members.isEmpty ? null : _members.first);
  }

  @override
  List<DoubtQuestion> get questions => List.unmodifiable(_questions);

  @override
  List<DoubtAnswer> get answers => List.unmodifiable(_answers);

  @override
  List<ReputationEvent> get reputationEvents {
    final sorted = List<ReputationEvent>.of(_reputationEvents)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  @override
  StudyMember? memberById(UuidValue id) {
    for (final m in _members) {
      if (m.id == id) return m;
    }
    return null;
  }

  @override
  DoubtQuestion? questionById(UuidValue id) {
    for (final q in _questions) {
      if (q.id == id) return q;
    }
    return null;
  }

  @override
  List<DoubtAnswer> answersForQuestion(UuidValue questionId) =>
      sortAnswers(_answers.where((a) => a.questionId == questionId));

  String _voteKey(UuidValue itemId) =>
      '${activeMember?.id?.uuid ?? userId.uuid}:${itemId.uuid}';

  @override
  int myQuestionVote(UuidValue questionId) =>
      _questionVotes[_voteKey(questionId)] ?? 0;

  @override
  int myAnswerVote(UuidValue answerId) => _answerVotes[_voteKey(answerId)] ?? 0;

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  /// Opens the local SQLite CRDT session, seeds demo data if empty, attaches
  /// reactive table watchers, and starts remote replication when enabled.
  Future<void> initialize() async {
    if (_isInitialized || _isDisposed) return;

    final path = databasePath ?? 'study_pod_${userId.uuid}.db';
    final session = await client.createSyncSession(
      path,
      isDebugMode: kDebugMode,
      persistentUserId: userId,
    );

    if (_isDisposed) {
      await session.close();
      return;
    }

    _session = session;
    await _seedIfEmpty(session);
    await _reloadAll(session);
    _attachWatchers(session);
    _isInitialized = true;
    _safeNotify();

    if (remoteSyncEnabled && client.auth.isAuthenticated) {
      unawaited(_connectRemoteSync());
    } else {
      _syncState = StudySyncState.offline;
      _syncError = remoteSyncEnabled
          ? 'Sign in to replicate with the StudyPod server.'
          : 'Running in local-only offline vault.';
      _safeNotify();
    }
  }

  OfflineSyncDatabaseSession _requireSession() {
    final session = _session;
    if (session == null) {
      throw StateError('StudySyncService has not been initialized.');
    }
    return session;
  }

  void _attachWatchers(OfflineSyncDatabaseSession session) {
    _watchSubscriptions
      ..add(
        StudyMember.db.watch(session).listen((rows) {
          _members = rows;
          _ensureActiveMember();
          _safeNotify();
        }),
      )
      ..add(
        DoubtQuestion.db.watch(session).listen((rows) {
          _questions = rows;
          _safeNotify();
        }),
      )
      ..add(
        DoubtAnswer.db.watch(session).listen((rows) {
          _answers = rows;
          _safeNotify();
        }),
      )
      ..add(
        ReputationEvent.db.watch(session).listen((rows) {
          _reputationEvents = rows;
          _safeNotify();
        }),
      );
  }

  Future<void> _reloadAll(OfflineSyncDatabaseSession session) async {
    final results = await Future.wait<dynamic>([
      StudyMember.db.find(session),
      DoubtQuestion.db.find(session),
      DoubtAnswer.db.find(session),
      ReputationEvent.db.find(session),
    ]);
    _members = results[0] as List<StudyMember>;
    _questions = results[1] as List<DoubtQuestion>;
    _answers = results[2] as List<DoubtAnswer>;
    _reputationEvents = results[3] as List<ReputationEvent>;
    _ensureActiveMember();
    _safeNotify();
  }

  void _ensureActiveMember() {
    if (_members.isEmpty) {
      _activeMemberId = null;
      return;
    }
    final current = _activeMemberId;
    if (current == null || memberById(current) == null) {
      _activeMemberId = _members.first.id;
    }
  }

  UuidValue _seedId(String key) => _uuid.v5obj(userId.uuid, 'studypod:$key');

  /// Seeds 4 peers, 4 LaTeX doubts, 6 answers (2 accepted), and matching
  /// reputation events when the local SQLite vault is empty on first launch.
  Future<void> _seedIfEmpty(OfflineSyncDatabaseSession session) async {
    final memberCount = await StudyMember.db.count(session);
    final questionCount = await DoubtQuestion.db.count(session);
    if (memberCount > 0 || questionCount > 0) return;

    final now = DateTime.now().toUtc();

    final ananyaId = _seedId('member:ananya_ece');
    final rohanId = _seedId('member:rohan_algo');
    final meeraId = _seedId('member:meera_math');
    final kabirId = _seedId('member:kabir_emb');

    final qWienId = _seedId('question:wien_bridge');
    final qFourierId = _seedId('question:rect_fourier');
    final qGaussId = _seedId('question:gauss_seidel');
    final qDijkstraId = _seedId('question:dijkstra_bellman');

    final aWienAcceptedId = _seedId('answer:wien_1');
    final aWienAltId = _seedId('answer:wien_2');
    final aFourierAcceptedId = _seedId('answer:fourier_1');
    final aFourierAltId = _seedId('answer:fourier_2');
    final aGaussId = _seedId('answer:gauss_1');
    final aDijkstraId = _seedId('answer:dijkstra_1');

    final seedMembers = [
      StudyMember(
        id: ananyaId,
        displayName: 'Ananya Sharma',
        handle: '@ananya_ece',
        department: 'ECE',
        reputationPoints: 165,
        acceptedCount: 1,
        questionsCount: 1,
        answersCount: 2,
        createdAt: now.subtract(const Duration(days: 28)),
      ),
      StudyMember(
        id: meeraId,
        displayName: 'Meera Nair',
        handle: '@meera_math',
        department: 'Mathematics',
        reputationPoints: 132,
        acceptedCount: 1,
        questionsCount: 1,
        answersCount: 2,
        createdAt: now.subtract(const Duration(days: 21)),
      ),
      StudyMember(
        id: rohanId,
        displayName: 'Rohan Iyer',
        handle: '@rohan_algo',
        department: 'CSE',
        reputationPoints: 94,
        acceptedCount: 0,
        questionsCount: 1,
        answersCount: 1,
        createdAt: now.subtract(const Duration(days: 16)),
      ),
      StudyMember(
        id: kabirId,
        displayName: 'Kabir Das',
        handle: '@kabir_emb',
        department: 'Physics',
        reputationPoints: 47,
        acceptedCount: 0,
        questionsCount: 1,
        answersCount: 1,
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    ];

    final seedQuestions = [
      DoubtQuestion(
        id: qWienId,
        authorId: kabirId,
        title:
            r'Deriving the Wien-bridge oscillator frequency $f_0 = \frac{1}{2\pi RC}$ and loop gain condition',
        bodyMarkdown:
            r'''In a Wien-bridge RC oscillator, the feedback network pairs a series $RC$ branch with a parallel $RC$ branch. I keep getting stuck simplifying the zero-phase condition to obtain:

$$f_0 = \frac{1}{2\pi RC}$$

Can someone show the clean derivation of $\beta(j\omega)$ and prove why the non-inverting amplifier must satisfy $1 + \frac{R_f}{R_1} \ge 3$ for sustained oscillations?''',
        subjectTag: 'Analog Electronics',
        tags: 'oscillator, wien-bridge, barkhausen, rc-network',
        voteScore: 12,
        acceptedAnswerId: aWienAcceptedId,
        isResolved: true,
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      DoubtQuestion(
        id: qFourierId,
        authorId: ananyaId,
        title:
            'Evaluating the Fourier transform of a rectangular pulse using the sinc function',
        bodyMarkdown:
            r'''Consider a symmetric rectangular pulse of amplitude $A$ and width $\tau$, defined as $x(t) = A$ for $|t| \le \tau/2$ and $0$ otherwise.

$$X(\omega) = \int_{-\tau/2}^{\tau/2} A e^{-j\omega t}\,dt$$

How do we simplify the complex exponentials cleanly into $A\tau\,\operatorname{sinc}\!\left(\frac{\omega\tau}{2}\right)$ and locate the first null bandwidth?''',
        subjectTag: 'Signals & Systems',
        tags: 'fourier, sinc, bandwidth, rectangular-pulse',
        voteScore: 9,
        acceptedAnswerId: aFourierAcceptedId,
        isResolved: true,
        createdAt: now.subtract(const Duration(hours: 14)),
        updatedAt: now.subtract(const Duration(hours: 9)),
      ),
      DoubtQuestion(
        id: qGaussId,
        authorId: meeraId,
        title:
            'Sufficient vs. necessary convergence condition for the Gauss–Seidel method',
        bodyMarkdown:
            r'''We are solving $Ax = b$ iteratively using the splitting $A = D - L - U$ so that the iteration matrix is:

$$T_{GS} = (D - L)^{-1} U$$

Strict diagonal dominance $|a_{ii}| > \sum_{j \ne i} |a_{ij}|$ guarantees convergence, but I encountered a system that fails diagonal dominance and still converges. Is $\rho(T_{GS}) < 1$ the exact necessary and sufficient condition?''',
        subjectTag: 'Calculus & Linear Algebra',
        tags: 'numerical-analysis, gauss-seidel, spectral-radius',
        voteScore: 7,
        isResolved: false,
        createdAt: now.subtract(const Duration(hours: 20)),
        updatedAt: now.subtract(const Duration(hours: 18)),
      ),
      DoubtQuestion(
        id: qDijkstraId,
        authorId: rohanId,
        title:
            'Comparing Dijkstra vs. Bellman-Ford complexity and negative edge weight failure',
        bodyMarkdown:
            r'''With a binary heap, Dijkstra runs in $O((|V| + |E|)\log|V|)$ while Bellman-Ford takes:

$$T_{BF} = O(|V|\cdot|E|)$$

Why does a single negative-weight edge break Dijkstra's greedy relaxation invariant even when there are **no** negative cycles?''',
        subjectTag: 'Algorithms',
        tags: 'dijkstra, bellman-ford, shortest-path, graphs',
        voteScore: 5,
        isResolved: false,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        updatedAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
    ];

    final seedAnswers = [
      DoubtAnswer(
        id: aWienAcceptedId,
        questionId: qWienId,
        authorId: ananyaId,
        bodyMarkdown:
            r'''Write the impedances of the series branch $Z_1 = R + \frac{1}{j\omega C}$ and parallel branch $Z_2 = \frac{R}{1 + j\omega RC}$. The feedback ratio is:

$$\beta(j\omega) = \frac{Z_2}{Z_1 + Z_2} = \frac{1}{3 + j\left(\omega RC - \frac{1}{\omega RC}\right)}$$

For zero phase shift ($\angle \beta = 0$), the imaginary part must vanish:

$$\omega_0 RC = \frac{1}{\omega_0 RC} \implies f_0 = \frac{1}{2\pi RC}$$

At resonance $\beta(j\omega_0) = \frac{1}{3}$, so Barkhausen's criterion $A_v \beta \ge 1$ requires $A_v = 1 + \frac{R_f}{R_1} \ge 3$ (i.e. $R_f \ge 2R_1$).''',
        voteScore: 16,
        isAccepted: true,
        createdAt: now.subtract(const Duration(hours: 4, minutes: 30)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      DoubtAnswer(
        id: aWienAltId,
        questionId: qWienId,
        authorId: kabirId,
        bodyMarkdown:
            r'''Tip for lab builds: start with $R_f \approx 2.1 R_1$ and place two antiparallel diodes or an incandescent lamp across part of $R_f$ so the gain automatically compresses back to $3$ after startup instead of clipping the sine wave.''',
        voteScore: 4,
        isAccepted: false,
        createdAt: now.subtract(const Duration(hours: 3, minutes: 45)),
        updatedAt: now.subtract(const Duration(hours: 3, minutes: 45)),
      ),
      DoubtAnswer(
        id: aFourierAcceptedId,
        questionId: qFourierId,
        authorId: meeraId,
        bodyMarkdown: r'''Integrating directly over $[-\tau/2, \tau/2]$ gives:

$$X(\omega) = A \left[\frac{e^{-j\omega t}}{-j\omega}\right]_{-\tau/2}^{\tau/2} = A \cdot \frac{e^{j\omega\tau/2} - e^{-j\omega\tau/2}}{j\omega} = \frac{2A}{\omega}\sin\!\left(\frac{\omega\tau}{2}\right)$$

Multiplying and dividing by $\tau$ produces $X(\omega) = A\tau\,\frac{\sin(\omega\tau/2)}{\omega\tau/2}$. The first zero crossing occurs at $\frac{\omega\tau}{2} = \pi$, so the first null is at $f = \frac{1}{\tau}$.''',
        voteScore: 11,
        isAccepted: true,
        createdAt: now.subtract(const Duration(hours: 11)),
        updatedAt: now.subtract(const Duration(hours: 9)),
      ),
      DoubtAnswer(
        id: aFourierAltId,
        questionId: qFourierId,
        authorId: rohanId,
        bodyMarkdown:
            r'''Watch the convention! Engineering textbooks define $\operatorname{sinc}(x) = \frac{\sin(\pi x)}{\pi x}$, while math texts use $\frac{\sin(x)}{x}$. Always state which convention you use so the argument is either $\frac{\omega\tau}{2\pi}$ or $\frac{\omega\tau}{2}$.''',
        voteScore: 5,
        isAccepted: false,
        createdAt: now.subtract(const Duration(hours: 10)),
        updatedAt: now.subtract(const Duration(hours: 10)),
      ),
      DoubtAnswer(
        id: aGaussId,
        questionId: qGaussId,
        authorId: meeraId,
        bodyMarkdown:
            r'''Yes — the spectral radius condition $\rho(T_{GS}) < 1$ is both **necessary and sufficient** for convergence from any starting vector $x^{(0)}$. Diagonal dominance and symmetry positive-definiteness are only convenient *sufficient* tests so you avoid computing eigenvalues explicitly.''',
        voteScore: 6,
        isAccepted: false,
        createdAt: now.subtract(const Duration(hours: 16)),
        updatedAt: now.subtract(const Duration(hours: 16)),
      ),
      DoubtAnswer(
        id: aDijkstraId,
        questionId: qDijkstraId,
        authorId: rohanId,
        bodyMarkdown:
            r'''Dijkstra pops vertex $u$ with the smallest tentative distance $d[u]$ and permanently marks it **final**, assuming any path through an unvisited vertex $v$ must have length $\ge d[v] \ge d[u]$. A negative edge $(v, u)$ violates that monotonicity because $d[v] + w(v,u)$ can beat $d[u]$ after $u$ has already been settled. Bellman-Ford relaxes all edges $|V|-1$ times, so it propagates reductions regardless of edge sign.''',
        voteScore: 8,
        isAccepted: false,
        createdAt: now.subtract(const Duration(hours: 22)),
        updatedAt: now.subtract(const Duration(hours: 22)),
      ),
    ];

    final seedEvents = [
      ReputationEvent(
        id: _seedId('rep:wien_accepted'),
        memberId: ananyaId,
        delta: ReputationRules.answerAccepted,
        reason: ReputationRules.reasonAnswerAccepted,
        targetId: qWienId,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      ReputationEvent(
        id: _seedId('rep:wien_bonus'),
        memberId: kabirId,
        delta: ReputationRules.acceptedBonus,
        reason: ReputationRules.reasonAcceptedBonus,
        targetId: qWienId,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      ReputationEvent(
        id: _seedId('rep:wien_q_up'),
        memberId: kabirId,
        delta: ReputationRules.questionUpvote,
        reason: ReputationRules.reasonQuestionUpvote,
        targetId: qWienId,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      ReputationEvent(
        id: _seedId('rep:wien_a_up'),
        memberId: ananyaId,
        delta: ReputationRules.answerUpvote,
        reason: ReputationRules.reasonAnswerUpvote,
        targetId: qWienId,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      ReputationEvent(
        id: _seedId('rep:fourier_accepted'),
        memberId: meeraId,
        delta: ReputationRules.answerAccepted,
        reason: ReputationRules.reasonAnswerAccepted,
        targetId: qFourierId,
        createdAt: now.subtract(const Duration(hours: 9)),
      ),
      ReputationEvent(
        id: _seedId('rep:fourier_bonus'),
        memberId: ananyaId,
        delta: ReputationRules.acceptedBonus,
        reason: ReputationRules.reasonAcceptedBonus,
        targetId: qFourierId,
        createdAt: now.subtract(const Duration(hours: 9)),
      ),
      ReputationEvent(
        id: _seedId('rep:dijkstra_a_up'),
        memberId: rohanId,
        delta: ReputationRules.answerUpvote,
        reason: ReputationRules.reasonAnswerUpvote,
        targetId: qDijkstraId,
        createdAt: now.subtract(const Duration(hours: 21)),
      ),
    ];

    await session.db.transactionForUser(userId, (tx) async {
      await StudyMember.db.insert(
        session,
        seedMembers,
        transaction: tx,
        ignoreConflicts: true,
      );
      await DoubtQuestion.db.insert(
        session,
        seedQuestions,
        transaction: tx,
        ignoreConflicts: true,
      );
      await DoubtAnswer.db.insert(
        session,
        seedAnswers,
        transaction: tx,
        ignoreConflicts: true,
      );
      await ReputationEvent.db.insert(
        session,
        seedEvents,
        transaction: tx,
        ignoreConflicts: true,
      );
    });
  }

  /// Runs `syncOnce` to catch up and settle cleanly to [StudySyncState.synced],
  /// then attaches `syncContinuously`. Any network error falls back cleanly to
  /// [StudySyncState.offline] and schedules a delayed reconnect.
  Future<void> _connectRemoteSync() async {
    if (_isDisposed || !remoteSyncEnabled || !client.auth.isAuthenticated) {
      return;
    }
    if (_isSyncInFlight || _fatalSyncError) return;

    final session = _session;
    if (session == null) return;

    _isSyncInFlight = true;
    _retryTimer?.cancel();
    _syncState = StudySyncState.syncing;
    _syncError = null;
    _safeNotify();

    try {
      await _cancelContinuousSync();

      await client.offlineSync
          .syncOnce(session, onMergeSuccess: _handleMergeSuccess)
          .timeout(syncOnceTimeout);

      if (_isDisposed) return;

      _syncState = StudySyncState.synced;
      _lastSyncedAt = DateTime.now();
      _syncError = null;
      _safeNotify();

      final subscription = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );
      _syncSubscription = subscription;

      unawaited(
        subscription.done.then(
          (_) {
            if (_isDisposed || !identical(_syncSubscription, subscription)) {
              return;
            }
            _syncSubscription = null;
            _markOfflineAndScheduleRetry('Sync stream closed by server.');
          },
          onError: (Object error) {
            if (_isDisposed || !identical(_syncSubscription, subscription)) {
              return;
            }
            _syncSubscription = null;
            _handleSyncFailure(error);
          },
        ),
      );
    } catch (error) {
      _handleSyncFailure(error);
    } finally {
      _isSyncInFlight = false;
    }
  }

  void _handleMergeSuccess(OfflineSyncMergeEvent event) {
    if (_isDisposed) return;
    _lastSyncedAt = DateTime.now();
    _syncState = StudySyncState.synced;
    _syncError = null;
    _safeNotify();
  }

  void _handleSyncFailure(Object error) {
    if (_isDisposed) return;
    if (error is OfflineSyncTablesHashMismatchException ||
        error is OfflineSyncIntegrityViolationException) {
      _fatalSyncError = true;
      _syncState = StudySyncState.offline;
      _syncError = 'Sync paused: $error';
      _safeNotify();
      return;
    }
    _markOfflineAndScheduleRetry('$error');
  }

  void _markOfflineAndScheduleRetry(String reason) {
    if (_isDisposed) return;
    _syncState = StudySyncState.offline;
    _syncError = reason;
    _safeNotify();

    _retryTimer?.cancel();
    if (remoteSyncEnabled && client.auth.isAuthenticated && !_fatalSyncError) {
      _retryTimer = Timer(reconnectDelay, () {
        if (!_isDisposed && _syncSubscription == null) {
          unawaited(_connectRemoteSync());
        }
      });
    }
  }

  Future<void> _cancelContinuousSync() async {
    final existing = _syncSubscription;
    _syncSubscription = null;
    if (existing != null) {
      try {
        await existing.cancel();
      } catch (_) {
        // Ignore teardown transport errors when reconnecting or disposing.
      }
    }
  }

  @override
  Future<void> setActiveMember(UuidValue memberId) async {
    if (memberById(memberId) == null) return;
    _activeMemberId = memberId;
    _safeNotify();
  }

  @override
  Future<void> triggerSync() async {
    if (!remoteSyncEnabled || !client.auth.isAuthenticated) {
      _syncState = StudySyncState.offline;
      _syncError = remoteSyncEnabled
          ? 'Sign in to replicate with the StudyPod server.'
          : 'Running in local-only offline vault.';
      _safeNotify();
      return;
    }
    _fatalSyncError = false;
    await _connectRemoteSync();
  }

  void _optimisticReplaceMember(StudyMember updated) {
    final idx = _members.indexWhere((m) => m.id == updated.id);
    if (idx == -1) return;
    final next = List<StudyMember>.of(_members);
    next[idx] = updated;
    _members = next;
  }

  void _optimisticReplaceQuestion(DoubtQuestion updated) {
    final idx = _questions.indexWhere((q) => q.id == updated.id);
    if (idx == -1) return;
    final next = List<DoubtQuestion>.of(_questions);
    next[idx] = updated;
    _questions = next;
  }

  void _optimisticReplaceAnswer(DoubtAnswer updated) {
    final idx = _answers.indexWhere((a) => a.id == updated.id);
    if (idx == -1) return;
    final next = List<DoubtAnswer>.of(_answers);
    next[idx] = updated;
    _answers = next;
  }

  // ---- Primary ORM CRUD API ----

  /// Creates and persists a new [DoubtQuestion] offline-first in SQLite.
  Future<DoubtQuestion> postQuestion({
    required String title,
    required String bodyMarkdown,
    required String subjectTag,
    required String tags,
  }) async {
    final session = _requireSession();
    final author = activeMember;
    if (author?.id == null) {
      throw StateError('No active StudyPod member available.');
    }

    final now = DateTime.now().toUtc();
    final question = DoubtQuestion(
      id: _uuid.v4obj(),
      authorId: author!.id!,
      title: title.trim(),
      bodyMarkdown: bodyMarkdown.trim(),
      subjectTag: subjectTag.trim().isEmpty ? 'General' : subjectTag.trim(),
      tags: parseTags(tags).join(', '),
      voteScore: 0,
      isResolved: false,
      createdAt: now,
      updatedAt: now,
    );

    final updatedAuthor = author.copyWith(
      questionsCount: author.questionsCount + 1,
    );

    // Optimistic local UI update.
    _questions = [question, ..._questions];
    _optimisticReplaceMember(updatedAuthor);
    _safeNotify();

    try {
      await session.db.transactionForUser(userId, (tx) async {
        await DoubtQuestion.db.insertRow(session, question, transaction: tx);
        await StudyMember.db.updateRow(
          session,
          updatedAuthor,
          columns: (t) => [t.questionsCount],
          transaction: tx,
        );
      });
    } catch (_) {
      await _reloadAll(session);
      rethrow;
    }

    return question;
  }

  /// Creates and persists a new [DoubtAnswer] offline-first in SQLite.
  Future<DoubtAnswer> postAnswer({
    required UuidValue questionId,
    required String bodyMarkdown,
  }) async {
    final session = _requireSession();
    final author = activeMember;
    if (author?.id == null) {
      throw StateError('No active StudyPod member available.');
    }
    final question = questionById(questionId);
    if (question == null) {
      throw StateError('Question $questionId not found.');
    }

    final now = DateTime.now().toUtc();
    final answer = DoubtAnswer(
      id: _uuid.v4obj(),
      questionId: questionId,
      authorId: author!.id!,
      bodyMarkdown: bodyMarkdown.trim(),
      voteScore: 0,
      isAccepted: false,
      createdAt: now,
      updatedAt: now,
    );

    final updatedAuthor = author.copyWith(
      answersCount: author.answersCount + 1,
    );
    final updatedQuestion = question.copyWith(updatedAt: now);

    // Optimistic local UI update.
    _answers = [..._answers, answer];
    _optimisticReplaceMember(updatedAuthor);
    _optimisticReplaceQuestion(updatedQuestion);
    _safeNotify();

    try {
      await session.db.transactionForUser(userId, (tx) async {
        await DoubtAnswer.db.insertRow(session, answer, transaction: tx);
        await StudyMember.db.updateRow(
          session,
          updatedAuthor,
          columns: (t) => [t.answersCount],
          transaction: tx,
        );
        await DoubtQuestion.db.updateRow(
          session,
          updatedQuestion,
          columns: (t) => [t.updatedAt],
          transaction: tx,
        );
      });
    } catch (_) {
      await _reloadAll(session);
      rethrow;
    }

    return answer;
  }

  /// Votes on [question] with [delta] (`+1` or `-1`) using deterministic
  /// reputation rules (`+5` upvote, `-2` downvote, clamped `>= 0`).
  Future<void> voteQuestionRow(DoubtQuestion question, int delta) async {
    final session = _requireSession();
    final qId = question.id;
    if (qId == null) return;

    final key = _voteKey(qId);
    final effect = computeQuestionVoteEffect(
      previousVote: _questionVotes[key] ?? 0,
      requestedDelta: delta,
    );
    if (!effect.hasChange) return;

    final updatedQuestion = question.copyWith(
      voteScore: question.voteScore + effect.voteScoreDelta,
      updatedAt: DateTime.now().toUtc(),
    );
    final author = memberById(question.authorId);
    final updatedAuthor = author?.copyWith(
      reputationPoints: ReputationRules.applyDelta(
        author.reputationPoints,
        effect.reputationDelta,
      ),
    );
    final event = (effect.reputationDelta != 0 && effect.reason != null)
        ? ReputationEvent(
            id: _uuid.v4obj(),
            memberId: question.authorId,
            delta: effect.reputationDelta,
            reason: effect.reason!,
            targetId: qId,
            createdAt: DateTime.now().toUtc(),
          )
        : null;

    // Optimistic update.
    _questionVotes[key] = effect.nextVote;
    _optimisticReplaceQuestion(updatedQuestion);
    if (updatedAuthor != null) _optimisticReplaceMember(updatedAuthor);
    if (event != null) _reputationEvents = [event, ..._reputationEvents];
    _safeNotify();

    try {
      await session.db.transactionForUser(userId, (tx) async {
        await DoubtQuestion.db.updateRow(
          session,
          updatedQuestion,
          columns: (t) => [t.voteScore, t.updatedAt],
          transaction: tx,
        );
        if (updatedAuthor != null) {
          await StudyMember.db.updateRow(
            session,
            updatedAuthor,
            columns: (t) => [t.reputationPoints],
            transaction: tx,
          );
        }
        if (event != null) {
          await ReputationEvent.db.insertRow(session, event, transaction: tx);
        }
      });
    } catch (_) {
      _questionVotes[key] = effect.previousVote;
      await _reloadAll(session);
      rethrow;
    }
  }

  /// Votes on [answer] with [delta] (`+1` or `-1`) using deterministic
  /// reputation rules (`+10` upvote, `-2` downvote, clamped `>= 0`).
  Future<void> voteAnswerRow(DoubtAnswer answer, int delta) async {
    final session = _requireSession();
    final aId = answer.id;
    if (aId == null) return;

    final key = _voteKey(aId);
    final effect = computeAnswerVoteEffect(
      previousVote: _answerVotes[key] ?? 0,
      requestedDelta: delta,
    );
    if (!effect.hasChange) return;

    final updatedAnswer = answer.copyWith(
      voteScore: answer.voteScore + effect.voteScoreDelta,
      updatedAt: DateTime.now().toUtc(),
    );
    final author = memberById(answer.authorId);
    final updatedAuthor = author?.copyWith(
      reputationPoints: ReputationRules.applyDelta(
        author.reputationPoints,
        effect.reputationDelta,
      ),
    );
    final event = (effect.reputationDelta != 0 && effect.reason != null)
        ? ReputationEvent(
            id: _uuid.v4obj(),
            memberId: answer.authorId,
            delta: effect.reputationDelta,
            reason: effect.reason!,
            targetId: answer.questionId,
            createdAt: DateTime.now().toUtc(),
          )
        : null;

    // Optimistic update.
    _answerVotes[key] = effect.nextVote;
    _optimisticReplaceAnswer(updatedAnswer);
    if (updatedAuthor != null) _optimisticReplaceMember(updatedAuthor);
    if (event != null) _reputationEvents = [event, ..._reputationEvents];
    _safeNotify();

    try {
      await session.db.transactionForUser(userId, (tx) async {
        await DoubtAnswer.db.updateRow(
          session,
          updatedAnswer,
          columns: (t) => [t.voteScore, t.updatedAt],
          transaction: tx,
        );
        if (updatedAuthor != null) {
          await StudyMember.db.updateRow(
            session,
            updatedAuthor,
            columns: (t) => [t.reputationPoints],
            transaction: tx,
          );
        }
        if (event != null) {
          await ReputationEvent.db.insertRow(session, event, transaction: tx);
        }
      });
    } catch (_) {
      _answerVotes[key] = effect.previousVote;
      await _reloadAll(session);
      rethrow;
    }
  }

  /// Atomically marks [answer] as accepted for [question], reversing any prior
  /// accepted answer's `+15` rep and awarding `+15` to the new answer author
  /// (plus `+2` to the question author on first resolution).
  Future<void> acceptAnswerRow(
    DoubtQuestion question,
    DoubtAnswer answer,
  ) async {
    final session = _requireSession();
    final qId = question.id;
    final newAnswerId = answer.id;
    if (qId == null || newAnswerId == null) return;
    if (answer.questionId != qId) return;
    if (question.acceptedAnswerId == newAnswerId) return;

    final now = DateTime.now().toUtc();
    final prevAcceptedId = question.acceptedAnswerId;
    DoubtAnswer? oldAnswer;
    if (prevAcceptedId != null) {
      for (final a in _answers) {
        if (a.id == prevAcceptedId) {
          oldAnswer = a;
          break;
        }
      }
    }

    final updatedQuestion = question.copyWith(
      acceptedAnswerId: newAnswerId,
      isResolved: true,
      updatedAt: now,
    );
    final updatedNewAnswer = answer.copyWith(isAccepted: true, updatedAt: now);
    final updatedOldAnswer = oldAnswer?.copyWith(
      isAccepted: false,
      updatedAt: now,
    );

    // Track cumulative member edits cleanly (supports same author switching).
    final memberMap = <UuidValue, StudyMember>{
      for (final m in _members)
        if (m.id != null) m.id!: m,
    };
    final dirtyMemberIds = <UuidValue>{};
    final newEvents = <ReputationEvent>[];

    void adjustMember(
      UuidValue memberId, {
      int repDelta = 0,
      int acceptedDelta = 0,
    }) {
      final current = memberMap[memberId];
      if (current == null) return;
      memberMap[memberId] = current.copyWith(
        reputationPoints: ReputationRules.applyDelta(
          current.reputationPoints,
          repDelta,
        ),
        acceptedCount: (current.acceptedCount + acceptedDelta).clamp(
          0,
          1 << 30,
        ),
      );
      dirtyMemberIds.add(memberId);
    }

    // Reverse previously accepted answer's award.
    if (oldAnswer != null) {
      adjustMember(
        oldAnswer.authorId,
        repDelta: -ReputationRules.answerAccepted,
        acceptedDelta: -1,
      );
      newEvents.add(
        ReputationEvent(
          id: _uuid.v4obj(),
          memberId: oldAnswer.authorId,
          delta: -ReputationRules.answerAccepted,
          reason: ReputationRules.reasonAnswerAccepted,
          targetId: qId,
          createdAt: now,
        ),
      );
    }

    // Award newly accepted answer author +15 rep.
    adjustMember(
      answer.authorId,
      repDelta: ReputationRules.answerAccepted,
      acceptedDelta: 1,
    );
    newEvents.add(
      ReputationEvent(
        id: _uuid.v4obj(),
        memberId: answer.authorId,
        delta: ReputationRules.answerAccepted,
        reason: ReputationRules.reasonAnswerAccepted,
        targetId: qId,
        createdAt: now,
      ),
    );

    // First-time resolution bonus (+2 to question author).
    if (prevAcceptedId == null && question.authorId != answer.authorId) {
      adjustMember(
        question.authorId,
        repDelta: ReputationRules.acceptedBonus,
      );
      newEvents.add(
        ReputationEvent(
          id: _uuid.v4obj(),
          memberId: question.authorId,
          delta: ReputationRules.acceptedBonus,
          reason: ReputationRules.reasonAcceptedBonus,
          targetId: qId,
          createdAt: now,
        ),
      );
    }

    // Optimistic update.
    _optimisticReplaceQuestion(updatedQuestion);
    if (updatedOldAnswer != null) _optimisticReplaceAnswer(updatedOldAnswer);
    _optimisticReplaceAnswer(updatedNewAnswer);
    for (final mId in dirtyMemberIds) {
      final m = memberMap[mId];
      if (m != null) _optimisticReplaceMember(m);
    }
    _reputationEvents = [...newEvents, ..._reputationEvents];
    _safeNotify();

    try {
      await session.db.transactionForUser(userId, (tx) async {
        if (updatedOldAnswer != null) {
          await DoubtAnswer.db.updateRow(
            session,
            updatedOldAnswer,
            columns: (t) => [t.isAccepted, t.updatedAt],
            transaction: tx,
          );
        }
        await DoubtAnswer.db.updateRow(
          session,
          updatedNewAnswer,
          columns: (t) => [t.isAccepted, t.updatedAt],
          transaction: tx,
        );
        await DoubtQuestion.db.updateRow(
          session,
          updatedQuestion,
          columns: (t) => [t.acceptedAnswerId, t.isResolved, t.updatedAt],
          transaction: tx,
        );
        for (final mId in dirtyMemberIds) {
          final m = memberMap[mId];
          if (m != null) {
            await StudyMember.db.updateRow(
              session,
              m,
              columns: (t) => [t.reputationPoints, t.acceptedCount],
              transaction: tx,
            );
          }
        }
        await ReputationEvent.db.insert(session, newEvents, transaction: tx);
      });
    } catch (_) {
      await _reloadAll(session);
      rethrow;
    }
  }

  // ---- StudyController Overrides ----

  @override
  Future<DoubtQuestion> createQuestion({
    required String title,
    required String bodyMarkdown,
    required String subjectTag,
    required String tags,
  }) => postQuestion(
    title: title,
    bodyMarkdown: bodyMarkdown,
    subjectTag: subjectTag,
    tags: tags,
  );

  @override
  Future<void> deleteQuestion(UuidValue questionId) async {
    final session = _requireSession();
    final question = questionById(questionId);
    if (question == null) return;

    final author = memberById(question.authorId);
    final updatedAuthor = author?.copyWith(
      questionsCount: (author.questionsCount - 1).clamp(0, 1 << 30),
    );

    _questions = _questions.where((q) => q.id != questionId).toList();
    _answers = _answers.where((a) => a.questionId != questionId).toList();
    if (updatedAuthor != null) _optimisticReplaceMember(updatedAuthor);
    _safeNotify();

    try {
      await session.db.transactionForUser(userId, (tx) async {
        await DoubtQuestion.db.deleteRow(session, question, transaction: tx);
        if (updatedAuthor != null) {
          await StudyMember.db.updateRow(
            session,
            updatedAuthor,
            columns: (t) => [t.questionsCount],
            transaction: tx,
          );
        }
      });
    } catch (_) {
      await _reloadAll(session);
      rethrow;
    }
  }

  @override
  Future<DoubtAnswer> createAnswer({
    required UuidValue questionId,
    required String bodyMarkdown,
  }) => postAnswer(questionId: questionId, bodyMarkdown: bodyMarkdown);

  @override
  Future<void> deleteAnswer(UuidValue answerId) async {
    final session = _requireSession();
    DoubtAnswer? target;
    for (final a in _answers) {
      if (a.id == answerId) {
        target = a;
        break;
      }
    }
    if (target == null) return;

    final author = memberById(target.authorId);
    final updatedAuthor = author?.copyWith(
      answersCount: (author.answersCount - 1).clamp(0, 1 << 30),
      acceptedCount: target.isAccepted
          ? (author.acceptedCount - 1).clamp(0, 1 << 30)
          : author.acceptedCount,
    );
    final parentQuestion = target.isAccepted
        ? questionById(target.questionId)
        : null;
    final updatedQuestion = parentQuestion?.copyWith(
      acceptedAnswerId: null,
      isResolved: false,
      updatedAt: DateTime.now().toUtc(),
    );

    _answers = _answers.where((a) => a.id != answerId).toList();
    if (updatedAuthor != null) _optimisticReplaceMember(updatedAuthor);
    if (updatedQuestion != null) _optimisticReplaceQuestion(updatedQuestion);
    _safeNotify();

    try {
      await session.db.transactionForUser(userId, (tx) async {
        await DoubtAnswer.db.deleteRow(session, target!, transaction: tx);
        if (updatedAuthor != null) {
          await StudyMember.db.updateRow(
            session,
            updatedAuthor,
            columns: (t) => [t.answersCount, t.acceptedCount],
            transaction: tx,
          );
        }
        if (updatedQuestion != null) {
          await DoubtQuestion.db.updateRow(
            session,
            updatedQuestion,
            columns: (t) => [t.acceptedAnswerId, t.isResolved, t.updatedAt],
            transaction: tx,
          );
        }
      });
    } catch (_) {
      await _reloadAll(session);
      rethrow;
    }
  }

  @override
  Future<void> voteQuestion(UuidValue questionId, int delta) async {
    final question = questionById(questionId);
    if (question == null) return;
    await voteQuestionRow(question, delta);
  }

  @override
  Future<void> voteAnswer(UuidValue answerId, int delta) async {
    for (final answer in _answers) {
      if (answer.id == answerId) {
        await voteAnswerRow(answer, delta);
        return;
      }
    }
  }

  @override
  Future<void> acceptAnswer({
    required UuidValue questionId,
    required UuidValue answerId,
  }) async {
    final question = questionById(questionId);
    if (question == null) return;
    for (final answer in _answers) {
      if (answer.id == answerId && answer.questionId == questionId) {
        await acceptAnswerRow(question, answer);
        return;
      }
    }
  }

  @override
  String exportDoubtsCsv([List<DoubtQuestion>? subset]) => buildDoubtsCsv(
    questions: subset ?? _questions,
    resolveMember: memberById,
    countAnswers: (questionId) => answersForQuestion(questionId).length,
  );

  @override
  void dispose() {
    _isDisposed = true;
    _retryTimer?.cancel();
    for (final sub in _watchSubscriptions) {
      unawaited(sub.cancel());
    }
    _watchSubscriptions.clear();
    final syncSub = _syncSubscription;
    _syncSubscription = null;
    final session = _session;
    _session = null;
    unawaited(() async {
      if (syncSub != null) {
        try {
          await syncSub.cancel();
        } catch (_) {}
      }
      if (session != null) {
        try {
          await session.close();
        } catch (_) {}
      }
    }());
    super.dispose();
  }
}
