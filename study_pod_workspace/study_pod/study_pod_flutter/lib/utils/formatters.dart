// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:study_pod_client/study_pod_client.dart';

import '../theme/study_theme.dart';

/// Supported academic subject tags for StudyPod doubts.
const List<String> studySubjects = [
  'Analog Electronics',
  'Signals & Systems',
  'Algorithms',
  'Calculus & Linear Algebra',
  'Embedded Systems',
  'General',
];

/// Primary sidebar filter chips for academic subjects (excluding General fallback).
const List<String> studyFilterSubjects = [
  'Analog Electronics',
  'Signals & Systems',
  'Algorithms',
  'Calculus & Linear Algebra',
  'Embedded Systems',
];

/// Supported academic departments for study group members.
const List<String> studyDepartments = [
  'ECE',
  'CSE',
  'Mathematics',
  'Physics',
  'General',
];

/// Formats a timestamp into a compact relative readout (e.g. `4m ago`, `2h ago`).
String formatRelativeTime(DateTime time, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(time);

  if (diff.isNegative || diff.inSeconds < 45) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 30) return '${diff.inDays}d ago';
  if (diff.inDays < 365) return '${diff.inDays ~/ 30}mo ago';

  final y = time.year.toString().padLeft(4, '0');
  final m = time.month.toString().padLeft(2, '0');
  final d = time.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Splits a comma-separated tag string into clean lowercase tokens.
List<String> parseTags(String rawTags) {
  return rawTags
      .split(',')
      .map((tag) => tag.trim())
      .where((tag) => tag.isNotEmpty)
      .toList(growable: false);
}

/// Human-readable label for a `ReputationEvent.reason` code.
String reputationReasonLabel(String reason) {
  return switch (reason) {
    'answer_accepted' => 'Answer Accepted',
    'accepted_bonus' => 'Accepted Bonus',
    'answer_upvote' => 'Answer Upvote',
    'question_upvote' => 'Question Upvote',
    'downvote' => 'Downvote',
    _ => reason.replaceAll('_', ' '),
  };
}

/// Accent color for a reputation delta value.
Color reputationDeltaColor(int delta) {
  if (delta >= 15) return StudyColors.emerald;
  if (delta > 0) return StudyColors.amber;
  return StudyColors.crimson;
}

/// Compact two-letter monogram derived from a member's display name.
String memberInitials(String displayName) {
  final parts = displayName
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

/// Formats a reputation delta with explicit sign (e.g. `+15`, `-2`).
String formatSignedDelta(int delta) => delta >= 0 ? '+$delta' : '$delta';

/// Escapes a single CSV field per RFC 4180.
String escapeCsvField(String value) {
  final needsQuotes =
      value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r');
  if (!needsQuotes) return value;
  return '"${value.replaceAll('"', '""')}"';
}

/// Builds a UTF-8 BOM (`\uFEFF`) RFC-4180 CSV archive of [questions] so
/// Microsoft Excel on Windows renders Unicode math symbols cleanly.
String buildDoubtsCsv({
  required List<DoubtQuestion> questions,
  required StudyMember? Function(UuidValue id) resolveMember,
  required int Function(UuidValue questionId) countAnswers,
}) {
  final buffer = StringBuffer('\uFEFF')
    ..writeln(
      'questionId,subjectTag,title,authorHandle,voteScore,answerCount,isResolved,tags,createdAt',
    );
  for (final q in questions) {
    final author = resolveMember(q.authorId);
    final answerCount = q.id != null ? countAnswers(q.id!) : 0;
    buffer.writeln(
      [
        q.id?.uuid ?? '',
        q.subjectTag,
        q.title,
        author?.handle ?? 'unknown',
        q.voteScore.toString(),
        answerCount.toString(),
        q.isResolved.toString(),
        q.tags,
        q.createdAt.toIso8601String(),
      ].map(escapeCsvField).join(','),
    );
  }
  return buffer.toString();
}
