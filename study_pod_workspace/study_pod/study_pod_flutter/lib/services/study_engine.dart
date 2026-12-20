import 'package:study_pod_client/study_pod_client.dart';

/// Segment classification emitted by [parseLatexSegments].
enum LatexSegmentType { plainText, inlineMath, blockMath }

/// A typed slice of mixed academic prose and LaTeX math.
class LatexSegment {
  const LatexSegment({required this.type, required this.content});

  final LatexSegmentType type;
  final String content;

  bool get isMath =>
      type == LatexSegmentType.inlineMath || type == LatexSegmentType.blockMath;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LatexSegment && type == other.type && content == other.content;

  @override
  int get hashCode => Object.hash(type, content);

  @override
  String toString() => 'LatexSegment($type, ${content.length} chars)';
}

final RegExp _currencyLikePattern = RegExp(r'^\d[\d,.]*\s+');

/// Pure-Dart tokenizer that splits mixed prose into [LatexSegmentType.plainText],
/// [LatexSegmentType.inlineMath] (`$...$`), and [LatexSegmentType.blockMath]
/// (`$$...$$`) segments.
///
/// Unmatched `$` / `$$` signs, escaped `\$`, and currency expressions like
/// `costs $5 and $10` are safely preserved as plain text.
List<LatexSegment> parseLatexSegments(String input) {
  if (input.isEmpty) return const [];

  final segments = <LatexSegment>[];
  final plainBuffer = StringBuffer();
  final length = input.length;
  var i = 0;

  void flushPlain() {
    if (plainBuffer.isEmpty) return;
    segments.add(
      LatexSegment(
        type: LatexSegmentType.plainText,
        content: plainBuffer.toString(),
      ),
    );
    plainBuffer.clear();
  }

  while (i < length) {
    // Escaped dollar sign: `\$` -> literal `$`.
    if (input[i] == r'\' && i + 1 < length && input[i + 1] == r'$') {
      plainBuffer.write(r'$');
      i += 2;
      continue;
    }

    // Block math: `$$...$$` (may span multiple lines).
    if (input[i] == r'$' && i + 1 < length && input[i + 1] == r'$') {
      final closeIdx = _findClosingBlockDollar(input, i + 2);
      if (closeIdx != -1) {
        final formula = input.substring(i + 2, closeIdx).trim();
        if (formula.isNotEmpty) {
          flushPlain();
          segments.add(
            LatexSegment(
              type: LatexSegmentType.blockMath,
              content: formula,
            ),
          );
          i = closeIdx + 2;
          continue;
        }
      }
      // Unmatched `$$` or empty `$$$$` -> preserve literally.
      plainBuffer.write(r'$$');
      i += 2;
      continue;
    }

    // Inline math: `$...$` (single line, non-empty, not currency-like).
    if (input[i] == r'$') {
      final closeIdx = _findClosingInlineDollar(input, i + 1);
      if (closeIdx != -1) {
        final rawInner = input.substring(i + 1, closeIdx);
        final formula = rawInner.trim();
        if (_isValidInlineMathBody(rawInner, formula)) {
          flushPlain();
          segments.add(
            LatexSegment(
              type: LatexSegmentType.inlineMath,
              content: formula,
            ),
          );
          i = closeIdx + 1;
          continue;
        }
      }
      // Unmatched or currency `$` -> preserve as plain text.
      plainBuffer.write(r'$');
      i++;
      continue;
    }

    plainBuffer.write(input[i]);
    i++;
  }

  flushPlain();
  return segments;
}

int _findClosingBlockDollar(String input, int start) {
  var i = start;
  while (i + 1 < input.length) {
    if (input[i] == r'$' &&
        input[i + 1] == r'$' &&
        (i == 0 || input[i - 1] != r'\')) {
      return i;
    }
    i++;
  }
  return -1;
}

int _findClosingInlineDollar(String input, int start) {
  var i = start;
  while (i < input.length) {
    final ch = input[i];
    if (ch == '\n' || ch == '\r') return -1;
    if (ch == r'$' && (i == 0 || input[i - 1] != r'\')) {
      // Do not consume the opening half of a `$$` block delimiter.
      if (i + 1 < input.length && input[i + 1] == r'$') return -1;
      return i;
    }
    i++;
  }
  return -1;
}

bool _isValidInlineMathBody(String rawInner, String trimmed) {
  if (trimmed.isEmpty) return false;
  // Standard TeX inline math does not have leading or trailing spaces inside `$`.
  if (rawInner.startsWith(' ') || rawInner.endsWith(' ')) return false;
  // Guard currency pairs like "costs $5 and $10".
  if (_currencyLikePattern.hasMatch(trimmed)) return false;
  return true;
}

/// Deterministic reputation scoring constants for StudyPod.
abstract final class ReputationRules {
  static const int questionUpvote = 5;
  static const int answerUpvote = 10;
  static const int downvote = -2;
  static const int answerAccepted = 15;
  static const int acceptedBonus = 2;

  static const String reasonQuestionUpvote = 'question_upvote';
  static const String reasonAnswerUpvote = 'answer_upvote';
  static const String reasonDownvote = 'downvote';
  static const String reasonAnswerAccepted = 'answer_accepted';
  static const String reasonAcceptedBonus = 'accepted_bonus';

  /// Clamps reputation so a member's score never drops below `0`.
  static int clamp(int value) => value < 0 ? 0 : value;

  /// Applies [delta] to [current] while clamping at a minimum of `0`.
  static int applyDelta(int current, int delta) => clamp(current + delta);
}

/// Outcome of toggling or switching a vote on a question or answer.
class VoteEffect {
  const VoteEffect({
    required this.previousVote,
    required this.nextVote,
    required this.voteScoreDelta,
    required this.reputationDelta,
    this.reason,
  });

  final int previousVote;
  final int nextVote;
  final int voteScoreDelta;
  final int reputationDelta;
  final String? reason;

  bool get hasChange => voteScoreDelta != 0;
}

int _voteRepValue(int vote, {required int upvoteDelta}) {
  return switch (vote) {
    1 => upvoteDelta,
    -1 => ReputationRules.downvote,
    _ => 0,
  };
}

/// Computes vote score and reputation changes for voting on a question.
///
/// - Upvote (`+1`): `+5` to question author.
/// - Downvote (`-1`): `-2` to question author.
/// - Toggling the same vote off or switching reverses the prior reputation delta.
VoteEffect computeQuestionVoteEffect({
  required int previousVote,
  required int requestedDelta,
}) {
  final normalized = requestedDelta >= 0 ? 1 : -1;
  final nextVote = previousVote == normalized ? 0 : normalized;
  final scoreDelta = nextVote - previousVote;
  final repDelta =
      _voteRepValue(nextVote, upvoteDelta: ReputationRules.questionUpvote) -
      _voteRepValue(previousVote, upvoteDelta: ReputationRules.questionUpvote);

  final reason = nextVote == 1
      ? ReputationRules.reasonQuestionUpvote
      : nextVote == -1
      ? ReputationRules.reasonDownvote
      : previousVote == 1
      ? ReputationRules.reasonDownvote
      : ReputationRules.reasonQuestionUpvote;

  return VoteEffect(
    previousVote: previousVote,
    nextVote: nextVote,
    voteScoreDelta: scoreDelta,
    reputationDelta: repDelta,
    reason: scoreDelta == 0 ? null : reason,
  );
}

/// Computes vote score and reputation changes for voting on an answer.
///
/// - Upvote (`+1`): `+10` to answer author.
/// - Downvote (`-1`): `-2` to answer author.
/// - Toggling the same vote off or switching reverses the prior reputation delta.
VoteEffect computeAnswerVoteEffect({
  required int previousVote,
  required int requestedDelta,
}) {
  final normalized = requestedDelta >= 0 ? 1 : -1;
  final nextVote = previousVote == normalized ? 0 : normalized;
  final scoreDelta = nextVote - previousVote;
  final repDelta =
      _voteRepValue(nextVote, upvoteDelta: ReputationRules.answerUpvote) -
      _voteRepValue(previousVote, upvoteDelta: ReputationRules.answerUpvote);

  final reason = nextVote == 1
      ? ReputationRules.reasonAnswerUpvote
      : nextVote == -1
      ? ReputationRules.reasonDownvote
      : previousVote == 1
      ? ReputationRules.reasonDownvote
      : ReputationRules.reasonAnswerUpvote;

  return VoteEffect(
    previousVote: previousVote,
    nextVote: nextVote,
    voteScoreDelta: scoreDelta,
    reputationDelta: repDelta,
    reason: scoreDelta == 0 ? null : reason,
  );
}

/// Deterministic comparator ordering answers by:
/// 1. Accepted answer always first.
/// 2. `voteScore` descending.
/// 3. `createdAt` ascending.
/// 4. UUID ascending as a CRDT-stable tie-breaker.
int compareAnswers(DoubtAnswer a, DoubtAnswer b) {
  if (a.isAccepted != b.isAccepted) return a.isAccepted ? -1 : 1;
  final scoreCmp = b.voteScore.compareTo(a.voteScore);
  if (scoreCmp != 0) return scoreCmp;
  final timeCmp = a.createdAt.compareTo(b.createdAt);
  if (timeCmp != 0) return timeCmp;
  return (a.id?.uuid ?? '').compareTo(b.id?.uuid ?? '');
}

/// Returns a new sorted list of [answers] using [compareAnswers].
List<DoubtAnswer> sortAnswers(Iterable<DoubtAnswer> answers) {
  final sorted = answers.toList(growable: true)..sort(compareAnswers);
  return sorted;
}
