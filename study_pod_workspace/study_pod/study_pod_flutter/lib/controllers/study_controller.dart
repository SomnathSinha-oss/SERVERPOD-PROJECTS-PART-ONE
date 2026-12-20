import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:study_pod_client/study_pod_client.dart';

import '../services/study_engine.dart';
import '../utils/formatters.dart';

/// Live replication state displayed in the StudyPod sync status pill.
enum StudySyncState { offline, syncing, synced }

/// Top-level workspace navigation sections in the left sidebar.
enum StudyNavTab { feed, unanswered, reputation, cheatsheet }

/// Ordering options for the doubt feed toolbar.
enum DoubtSortOrder { newest, mostVoted, unresolvedFirst }

/// Controller contract consumed by the StudyPod Flutter Web UI.
///
/// Implementations may be backed by in-memory seed data (for previews and widget
/// tests) or Serverpod's local-first SQLite CRDT sync session.
abstract class StudyController extends ChangeNotifier {
  StudySyncState get syncState;
  DateTime? get lastSyncedAt;
  String? get syncError;

  List<StudyMember> get members;
  StudyMember? get activeMember;
  List<DoubtQuestion> get questions;
  List<DoubtAnswer> get answers;
  List<ReputationEvent> get reputationEvents;

  /// Total questions that do not yet have an accepted answer.
  int get unansweredCount => questions.where((q) => !q.isResolved).length;

  /// Finds a member by UUID, returning `null` if not present.
  StudyMember? memberById(UuidValue id);

  /// Finds a question by UUID, returning `null` if not present.
  DoubtQuestion? questionById(UuidValue id);

  /// Returns answers for [questionId] with the accepted answer pinned first.
  List<DoubtAnswer> answersForQuestion(UuidValue questionId);

  /// Returns the current member's vote (`1`, `-1`, or `0`) on a question.
  int myQuestionVote(UuidValue questionId);

  /// Returns the current member's vote (`1`, `-1`, or `0`) on an answer.
  int myAnswerVote(UuidValue answerId);

  /// Switches the active peer identity for testing ask/answer/accept flows.
  Future<void> setActiveMember(UuidValue memberId);

  /// Requests an immediate CRDT sync cycle.
  Future<void> triggerSync();

  /// Creates a new doubt question authored by [activeMember].
  Future<DoubtQuestion> createQuestion({
    required String title,
    required String bodyMarkdown,
    required String subjectTag,
    required String tags,
  });

  /// Deletes a doubt question and its cascading answers.
  Future<void> deleteQuestion(UuidValue questionId);

  /// Posts a new answer authored by [activeMember].
  Future<DoubtAnswer> createAnswer({
    required UuidValue questionId,
    required String bodyMarkdown,
  });

  /// Deletes an answer (clearing `acceptedAnswerId` on its question if needed).
  Future<void> deleteAnswer(UuidValue answerId);

  /// Casts or toggles a vote (`+1` or `-1`) on a question.
  Future<void> voteQuestion(UuidValue questionId, int delta);

  /// Casts or toggles a vote (`+1` or `-1`) on an answer.
  Future<void> voteAnswer(UuidValue answerId, int delta);

  /// Marks [answerId] as the accepted answer for [questionId], cleanly
  /// swapping any previously accepted answer and updating reputation.
  Future<void> acceptAnswer({
    required UuidValue questionId,
    required UuidValue answerId,
  });

  /// Serializes the current doubt list (or filtered subset) to RFC-4180 CSV.
  String exportDoubtsCsv([List<DoubtQuestion>? subset]);
}

/// Interactive in-memory [StudyController] pre-seeded with realistic academic
/// Q&A threads containing inline and block LaTeX equations.
class InMemoryStudyController extends StudyController {
  InMemoryStudyController({
    List<StudyMember>? members,
    List<DoubtQuestion>? questions,
    List<DoubtAnswer>? answers,
    List<ReputationEvent>? reputationEvents,
    StudySyncState syncState = StudySyncState.synced,
  }) : _members = List.of(members ?? const []),
       _questions = List.of(questions ?? const []),
       _answers = List.of(answers ?? const []),
       _reputationEvents = List.of(reputationEvents ?? const []),
       _syncState = syncState,
       _lastSyncedAt = syncState == StudySyncState.synced
           ? DateTime.now().subtract(const Duration(seconds: 12))
           : null {
    if (_members.isNotEmpty) {
      _activeMemberId = _members.first.id;
    }
  }

  /// Creates a controller populated with sample engineering/math Q&A threads.
  factory InMemoryStudyController.seeded() {
    final now = DateTime.now();
    const uuid = Uuid();

    final ananyaId = uuid.v4obj();
    final rohanId = uuid.v4obj();
    final meeraId = uuid.v4obj();
    final kabirId = uuid.v4obj();

    final members = [
      StudyMember(
        id: ananyaId,
        displayName: 'Ananya Sharma',
        handle: '@ananya_ece',
        department: 'ECE',
        reputationPoints: 185,
        acceptedCount: 6,
        questionsCount: 4,
        answersCount: 11,
        createdAt: now.subtract(const Duration(days: 34)),
      ),
      StudyMember(
        id: rohanId,
        displayName: 'Rohan Iyer',
        handle: '@rohan_algo',
        department: 'CSE',
        reputationPoints: 142,
        acceptedCount: 4,
        questionsCount: 6,
        answersCount: 9,
        createdAt: now.subtract(const Duration(days: 28)),
      ),
      StudyMember(
        id: meeraId,
        displayName: 'Meera Nair',
        handle: '@meera_math',
        department: 'Mathematics',
        reputationPoints: 120,
        acceptedCount: 3,
        questionsCount: 3,
        answersCount: 7,
        createdAt: now.subtract(const Duration(days: 21)),
      ),
      StudyMember(
        id: kabirId,
        displayName: 'Kabir Das',
        handle: '@kabir_emb',
        department: 'Physics',
        reputationPoints: 74,
        acceptedCount: 1,
        questionsCount: 5,
        answersCount: 4,
        createdAt: now.subtract(const Duration(days: 14)),
      ),
    ];

    final q1Id = uuid.v4obj();
    final q2Id = uuid.v4obj();
    final q3Id = uuid.v4obj();
    final q4Id = uuid.v4obj();
    final q5Id = uuid.v4obj();

    final a1AcceptedId = uuid.v4obj();
    final a1AltId = uuid.v4obj();
    final a2AcceptedId = uuid.v4obj();
    final a3Id = uuid.v4obj();
    final a4AcceptedId = uuid.v4obj();

    final questions = [
      DoubtQuestion(
        id: q1Id,
        authorId: kabirId,
        title:
            'Why does Miller compensation split poles in a two-stage CMOS op-amp?',
        bodyMarkdown:
            r'''I am deriving the transfer function of a two-stage Miller op-amp with compensation capacitor $C_c$ between the drain of the first stage and output $V_{out}$.

Without $C_c$, the two poles sit fairly close together. Adding $C_c$ gives the dominant pole approximation:

$$p_1 \approx -\frac{1}{g_{m2} R_{o1} R_{o2} C_c}$$

How do we rigorously show that the non-dominant pole $p_2$ moves **outward** to $\frac{g_{m2}}{C_L}$ instead of collapsing inward? Also, what happens to the right-half-plane zero $z_1 = \frac{g_{m2}}{C_c}$?''',
        subjectTag: 'Analog Electronics',
        tags: 'cmos, op-amp, miller-effect, stability',
        voteScore: 14,
        acceptedAnswerId: a1AcceptedId,
        isResolved: true,
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      DoubtQuestion(
        id: q2Id,
        authorId: rohanId,
        title: 'Intuition behind the ROC of a two-sided Laplace transform',
        bodyMarkdown:
            r'''For a causal signal $x(t) = e^{-at} u(t)$, the Laplace integral converges when $\operatorname{Re}(s) > -a$.

$$X(s) = \int_{-\infty}^{\infty} x(t) e^{-st} \, dt$$

When we combine a causal term and an anti-causal term, we get a vertical strip $\sigma_1 < \operatorname{Re}(s) < \sigma_2$. What if $\sigma_1 \ge \sigma_2$? Does that mean the signal cannot have a Fourier transform either?''',
        subjectTag: 'Signals & Systems',
        tags: 'laplace, roc, stability, fourier',
        voteScore: 9,
        acceptedAnswerId: a2AcceptedId,
        isResolved: true,
        createdAt: now.subtract(const Duration(hours: 9)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      DoubtQuestion(
        id: q3Id,
        authorId: kabirId,
        title:
            'Tight time complexity bound for Dijkstra with a binary heap vs Fibonacci heap',
        bodyMarkdown:
            r'''When $|E| = \Theta(|V|^2)$ in a dense graph, binary heap Dijkstra takes $O((|V| + |E|)\log|V|)$ while a Fibonacci heap achieves:

$$T(V, E) = O(|E| + |V|\log|V|)$$

In practice, why do competitive programming and routing engines still prefer binary heaps or pairing heaps for graphs around $|V| = 10^5$?''',
        subjectTag: 'Algorithms',
        tags: 'graphs, dijkstra, heaps, complexity',
        voteScore: 7,
        isResolved: false,
        createdAt: now.subtract(const Duration(hours: 15)),
        updatedAt: now.subtract(const Duration(hours: 14)),
      ),
      DoubtQuestion(
        id: q4Id,
        authorId: meeraId,
        title:
            r'Proving positive definiteness of $A^T A$ when columns are linearly independent',
        bodyMarkdown:
            r'''Suppose $A \in \mathbb{R}^{m \times n}$ has full column rank ($m \ge n$). I want a clean proof that the Gram matrix $G = A^T A$ is strictly positive definite, i.e.:

$$x^T (A^T A) x > 0 \quad \forall \, x \in \mathbb{R}^n \setminus \{0\}$$

And as a corollary, does every singular value satisfy $\sigma_i > 0$?''',
        subjectTag: 'Calculus & Linear Algebra',
        tags: 'svd, linear-algebra, matrices, proof',
        voteScore: 11,
        acceptedAnswerId: a4AcceptedId,
        isResolved: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 4)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      DoubtQuestion(
        id: q5Id,
        authorId: ananyaId,
        title:
            'Eliminating timer jitter in STM32 DMA double-buffered ADC sampling',
        bodyMarkdown:
            r'''We are sampling an analog sensor at $f_s = 100\,\text{kHz}$ using `TIM2` TRGO and circular DMA double buffering on an STM32F4.

With bus contention from SPI display updates, the effective sample period drifts slightly around $T_s = 10\,\mu\text{s}$. Should we raise the DMA stream priority to `VERY_HIGH`, or move the framebuffer to a separate AHB bank so the SNR penalty stays below:

$$\Delta\text{SNR} = -20\log_{10}(2\pi f_{in} \sigma_j)$$''',
        subjectTag: 'Embedded Systems',
        tags: 'stm32, dma, adc, jitter',
        voteScore: 5,
        isResolved: false,
        createdAt: now.subtract(const Duration(minutes: 42)),
        updatedAt: now.subtract(const Duration(minutes: 42)),
      ),
    ];

    final answers = [
      DoubtAnswer(
        id: a1AcceptedId,
        questionId: q1Id,
        authorId: ananyaId,
        bodyMarkdown:
            r'''Write KCL at the internal node $V_1$ and output node $V_{out}$ assuming the poles are widely separated ($|p_2| \gg |p_1|$). The denominator polynomial expands to:

$$D(s) = 1 + s(R_{o1}(C_1 + C_c) + R_{o2}(C_L + C_c) + g_{m2} R_{o1} R_{o2} C_c) + s^2 R_{o1} R_{o2}(C_1 C_L + C_c C_1 + C_c C_L)$$

Because the dominant pole is $p_1 \approx -\frac{1}{b_1}$ and $p_1 p_2 = \frac{1}{b_2}$, we immediately get:

$$p_2 \approx -\frac{b_1}{b_2} \approx -\frac{g_{m2} C_c}{C_1 C_L + C_c(C_1 + C_L)} \approx -\frac{g_{m2}}{C_L}$$

when $C_c \gg C_1$. That's why the second pole moves **out** to the output transconductance frequency while $p_1$ moves **in**!

For the RHP zero $z_1 = +\frac{g_{m2}}{C_c}$, insert a nulling resistor $R_z$ in series with $C_c$ so that $z_1 = \frac{1}{C_c(1/g_{m2} - R_z)}$. Choosing $R_z = \frac{1}{g_{m2}}$ sends the zero to $\infty$.''',
        voteScore: 18,
        isAccepted: true,
        createdAt: now.subtract(const Duration(hours: 2, minutes: 20)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      DoubtAnswer(
        id: a1AltId,
        questionId: q1Id,
        authorId: meeraId,
        bodyMarkdown:
            r'''A nice intuition for the RHP zero: at high frequencies $C_c$ acts as a short circuit providing a **feedforward** path from $V_1$ to $V_{out}$ that has the opposite sign of the inverting stage $-g_{m2} R_{o2}$. Setting $R_z > \frac{1}{g_{m2}}$ actually flips the zero into the LHP to cancel $p_2$ directly.''',
        voteScore: 6,
        isAccepted: false,
        createdAt: now.subtract(const Duration(hours: 1, minutes: 45)),
        updatedAt: now.subtract(const Duration(hours: 1, minutes: 45)),
      ),
      DoubtAnswer(
        id: a2AcceptedId,
        questionId: q2Id,
        authorId: meeraId,
        bodyMarkdown:
            r'''If $\sigma_1 \ge \sigma_2$, the intersection of the left-sided and right-sided regions is the **empty set** $\varnothing$, so the bilateral Laplace transform does not exist anywhere in the $s$-plane.

For the continuous-time Fourier transform $X(j\omega)$ to converge, the imaginary axis $\operatorname{Re}(s) = 0$ must lie strictly inside the ROC:

$$\sigma_1 < 0 < \sigma_2$$

Thus an empty ROC guarantees the signal is neither absolutely integrable nor Laplace-transformable.''',
        voteScore: 12,
        isAccepted: true,
        createdAt: now.subtract(const Duration(hours: 7)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      DoubtAnswer(
        id: a3Id,
        questionId: q3Id,
        authorId: rohanId,
        bodyMarkdown:
            r'''Mainly **cache locality** and pointer overhead. A binary heap lives in a contiguous `List<Node>` so parent/child jumps stay in L1/L2 cache, while a Fibonacci heap allocates 4 pointers per node plus cascading cuts. Also, with lazy deletion in a binary heap you avoid `decrease-key` completely and pay only $O(|E|\log|E|)$, which beats the hidden constant of Fibonacci heaps until graphs are astronomically large.''',
        voteScore: 5,
        isAccepted: false,
        createdAt: now.subtract(const Duration(hours: 11)),
        updatedAt: now.subtract(const Duration(hours: 11)),
      ),
      DoubtAnswer(
        id: a4AcceptedId,
        questionId: q4Id,
        authorId: rohanId,
        bodyMarkdown: r'''Rewrite the quadratic form using the Euclidean norm:

$$x^T (A^T A) x = (Ax)^T (Ax) = \|Ax\|_2^2 \ge 0$$

Equality $\|Ax\|_2^2 = 0$ holds if and only if $Ax = 0$. Since the columns of $A$ are linearly independent, $\ker(A) = \{0\}$, so for every $x \ne 0$ we have $\|Ax\|_2^2 > 0$.

And yes: the eigenvalues of $A^T A$ are $\lambda_i = \sigma_i^2 > 0$, so every singular value satisfies $\sigma_i = \sqrt{\lambda_i} > 0$.''',
        voteScore: 15,
        isAccepted: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    final events = [
      ReputationEvent(
        id: uuid.v4obj(),
        memberId: ananyaId,
        delta: 15,
        reason: 'answer_accepted',
        targetId: q1Id,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      ReputationEvent(
        id: uuid.v4obj(),
        memberId: kabirId,
        delta: 2,
        reason: 'accepted_bonus',
        targetId: q1Id,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      ReputationEvent(
        id: uuid.v4obj(),
        memberId: ananyaId,
        delta: 10,
        reason: 'answer_upvote',
        targetId: q1Id,
        createdAt: now.subtract(const Duration(hours: 1, minutes: 30)),
      ),
      ReputationEvent(
        id: uuid.v4obj(),
        memberId: meeraId,
        delta: 15,
        reason: 'answer_accepted',
        targetId: q2Id,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      ReputationEvent(
        id: uuid.v4obj(),
        memberId: rohanId,
        delta: 15,
        reason: 'answer_accepted',
        targetId: q4Id,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      ReputationEvent(
        id: uuid.v4obj(),
        memberId: kabirId,
        delta: 10,
        reason: 'question_upvote',
        targetId: q1Id,
        createdAt: now.subtract(const Duration(hours: 2, minutes: 45)),
      ),
      ReputationEvent(
        id: uuid.v4obj(),
        memberId: rohanId,
        delta: 10,
        reason: 'answer_upvote',
        targetId: q3Id,
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
      ReputationEvent(
        id: uuid.v4obj(),
        memberId: meeraId,
        delta: -2,
        reason: 'downvote',
        targetId: q1Id,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
    ];

    return InMemoryStudyController(
      members: members,
      questions: questions,
      answers: answers,
      reputationEvents: events,
    );
  }

  static const Uuid _uuid = Uuid();

  final List<StudyMember> _members;
  final List<DoubtQuestion> _questions;
  final List<DoubtAnswer> _answers;
  final List<ReputationEvent> _reputationEvents;
  final Map<String, int> _questionVotes = {};
  final Map<String, int> _answerVotes = {};

  UuidValue? _activeMemberId;
  StudySyncState _syncState;
  DateTime? _lastSyncedAt;
  String? _syncError;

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
      '${activeMember?.id?.uuid ?? 'anon'}:${itemId.uuid}';

  @override
  int myQuestionVote(UuidValue questionId) =>
      _questionVotes[_voteKey(questionId)] ?? 0;

  @override
  int myAnswerVote(UuidValue answerId) => _answerVotes[_voteKey(answerId)] ?? 0;

  @override
  Future<void> setActiveMember(UuidValue memberId) async {
    if (memberById(memberId) == null) return;
    _activeMemberId = memberId;
    notifyListeners();
  }

  @override
  Future<void> triggerSync() async {
    if (_syncState == StudySyncState.syncing) return;
    _syncState = StudySyncState.syncing;
    _syncError = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 550));
    _syncState = StudySyncState.synced;
    _lastSyncedAt = DateTime.now();
    notifyListeners();
  }

  void _adjustMember(
    UuidValue memberId, {
    int repDelta = 0,
    int acceptedDelta = 0,
    int questionsDelta = 0,
    int answersDelta = 0,
  }) {
    final idx = _members.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;
    final current = _members[idx];
    _members[idx] = current.copyWith(
      reputationPoints: ReputationRules.applyDelta(
        current.reputationPoints,
        repDelta,
      ),
      acceptedCount: (current.acceptedCount + acceptedDelta).clamp(0, 1 << 30),
      questionsCount: (current.questionsCount + questionsDelta).clamp(
        0,
        1 << 30,
      ),
      answersCount: (current.answersCount + answersDelta).clamp(0, 1 << 30),
    );
  }

  void _recordRepEvent({
    required UuidValue memberId,
    required int delta,
    required String reason,
    required UuidValue targetId,
  }) {
    if (delta == 0) return;
    _reputationEvents.add(
      ReputationEvent(
        id: _uuid.v4obj(),
        memberId: memberId,
        delta: delta,
        reason: reason,
        targetId: targetId,
        createdAt: DateTime.now(),
      ),
    );
    _adjustMember(memberId, repDelta: delta);
  }

  @override
  Future<DoubtQuestion> createQuestion({
    required String title,
    required String bodyMarkdown,
    required String subjectTag,
    required String tags,
  }) async {
    final author = activeMember;
    if (author?.id == null) {
      throw StateError('No active StudyPod member selected.');
    }
    final now = DateTime.now();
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
    _questions.insert(0, question);
    _adjustMember(author.id!, questionsDelta: 1);
    notifyListeners();
    return question;
  }

  @override
  Future<void> deleteQuestion(UuidValue questionId) async {
    final idx = _questions.indexWhere((q) => q.id == questionId);
    if (idx == -1) return;
    final removed = _questions.removeAt(idx);
    _answers.removeWhere((a) => a.questionId == questionId);
    _adjustMember(removed.authorId, questionsDelta: -1);
    notifyListeners();
  }

  @override
  Future<DoubtAnswer> createAnswer({
    required UuidValue questionId,
    required String bodyMarkdown,
  }) async {
    final author = activeMember;
    if (author?.id == null) {
      throw StateError('No active StudyPod member selected.');
    }
    final now = DateTime.now();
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
    _answers.add(answer);
    _adjustMember(author.id!, answersDelta: 1);
    final qIdx = _questions.indexWhere((q) => q.id == questionId);
    if (qIdx != -1) {
      _questions[qIdx] = _questions[qIdx].copyWith(updatedAt: now);
    }
    notifyListeners();
    return answer;
  }

  @override
  Future<void> deleteAnswer(UuidValue answerId) async {
    final idx = _answers.indexWhere((a) => a.id == answerId);
    if (idx == -1) return;
    final removed = _answers.removeAt(idx);
    _adjustMember(removed.authorId, answersDelta: -1);

    if (removed.isAccepted) {
      _adjustMember(removed.authorId, acceptedDelta: -1);
      final qIdx = _questions.indexWhere((q) => q.id == removed.questionId);
      if (qIdx != -1) {
        _questions[qIdx] = _questions[qIdx].copyWith(
          acceptedAnswerId: null,
          isResolved: false,
          updatedAt: DateTime.now(),
        );
      }
    }
    notifyListeners();
  }

  @override
  Future<void> voteQuestion(UuidValue questionId, int delta) async {
    final qIdx = _questions.indexWhere((q) => q.id == questionId);
    if (qIdx == -1) return;
    final key = _voteKey(questionId);
    final effect = computeQuestionVoteEffect(
      previousVote: _questionVotes[key] ?? 0,
      requestedDelta: delta,
    );
    if (!effect.hasChange) return;

    _questionVotes[key] = effect.nextVote;
    final question = _questions[qIdx];
    _questions[qIdx] = question.copyWith(
      voteScore: question.voteScore + effect.voteScoreDelta,
    );

    if (effect.reputationDelta != 0 && effect.reason != null) {
      _recordRepEvent(
        memberId: question.authorId,
        delta: effect.reputationDelta,
        reason: effect.reason!,
        targetId: questionId,
      );
    }
    notifyListeners();
  }

  @override
  Future<void> voteAnswer(UuidValue answerId, int delta) async {
    final aIdx = _answers.indexWhere((a) => a.id == answerId);
    if (aIdx == -1) return;
    final key = _voteKey(answerId);
    final effect = computeAnswerVoteEffect(
      previousVote: _answerVotes[key] ?? 0,
      requestedDelta: delta,
    );
    if (!effect.hasChange) return;

    _answerVotes[key] = effect.nextVote;
    final answer = _answers[aIdx];
    _answers[aIdx] = answer.copyWith(
      voteScore: answer.voteScore + effect.voteScoreDelta,
    );

    if (effect.reputationDelta != 0 && effect.reason != null) {
      _recordRepEvent(
        memberId: answer.authorId,
        delta: effect.reputationDelta,
        reason: effect.reason!,
        targetId: answer.questionId,
      );
    }
    notifyListeners();
  }

  @override
  Future<void> acceptAnswer({
    required UuidValue questionId,
    required UuidValue answerId,
  }) async {
    final qIdx = _questions.indexWhere((q) => q.id == questionId);
    final newIdx = _answers.indexWhere(
      (a) => a.id == answerId && a.questionId == questionId,
    );
    if (qIdx == -1 || newIdx == -1) return;

    final now = DateTime.now();
    final question = _questions[qIdx];
    final previousAcceptedId = question.acceptedAnswerId;
    if (previousAcceptedId == answerId) return;

    if (previousAcceptedId != null) {
      final oldIdx = _answers.indexWhere((a) => a.id == previousAcceptedId);
      if (oldIdx != -1) {
        final oldAnswer = _answers[oldIdx];
        _answers[oldIdx] = oldAnswer.copyWith(
          isAccepted: false,
          updatedAt: now,
        );
        _adjustMember(oldAnswer.authorId, repDelta: -15, acceptedDelta: -1);
      }
    }

    final newAnswer = _answers[newIdx];
    _answers[newIdx] = newAnswer.copyWith(isAccepted: true, updatedAt: now);
    _questions[qIdx] = question.copyWith(
      acceptedAnswerId: answerId,
      isResolved: true,
      updatedAt: now,
    );

    _recordRepEvent(
      memberId: newAnswer.authorId,
      delta: 15,
      reason: 'answer_accepted',
      targetId: questionId,
    );
    _adjustMember(newAnswer.authorId, acceptedDelta: 1);

    if (previousAcceptedId == null && question.authorId != newAnswer.authorId) {
      _recordRepEvent(
        memberId: question.authorId,
        delta: 2,
        reason: 'accepted_bonus',
        targetId: questionId,
      );
    }
    notifyListeners();
  }

  @override
  String exportDoubtsCsv([List<DoubtQuestion>? subset]) => buildDoubtsCsv(
    questions: subset ?? _questions,
    resolveMember: memberById,
    countAnswers: (questionId) => answersForQuestion(questionId).length,
  );
}
