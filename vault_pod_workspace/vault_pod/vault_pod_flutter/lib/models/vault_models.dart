import 'package:flutter/foundation.dart';

/// Connectivity and CRDT replication status displayed in the VaultPod shell.
enum VaultSyncStatus { online, syncing, offline, error }

/// Center pane layout mode for the Markdown workspace.
enum EditorViewMode { edit, split, preview }

/// Lightweight UI model mirroring the synced `Tag` schema (`table: tags`).
@immutable
class VaultTag {
  const VaultTag({
    required this.id,
    required this.name,
    this.colorHex,
  });

  final String id;
  final String name;
  final String? colorHex;

  VaultTag copyWith({
    String? id,
    String? name,
    String? colorHex,
  }) {
    return VaultTag(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
    );
  }
}

/// Lightweight UI model mirroring the synced `Note` schema (`table: notes`)
/// with resolved `tagIds` from the `note_tags` join table.
@immutable
class VaultNote {
  const VaultNote({
    required this.id,
    required this.title,
    required this.content,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
    this.tagIds = const [],
  });

  final String id;
  final String title;
  final String content;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tagIds;

  /// Number of whitespace-delimited words in the note body.
  int get wordCount {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  /// Total character count in the note body.
  int get charCount => content.length;

  /// Estimated reading time in minutes (at ~200 wpm).
  int get readingMinutes => (wordCount / 200).ceil().clamp(1, 999);

  /// Clean plain-text snippet suitable for sidebar note cards.
  String get snippet {
    final cleaned = content
        .replaceAll(RegExp(r'```[\s\S]*?```'), ' [code] ')
        .replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '')
        .replaceAll(RegExp(r'^\s*[-*+]\s+\[[ xX]\]\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^\s*>\s?', multiLine: true), '')
        .replaceAllMapped(
          RegExp(r'\[\[([^\[\]|\n]+)(?:\|([^\[\]\n]+))?\]\]'),
          (m) {
            final alias = m.group(2)?.trim();
            if (alias != null && alias.isNotEmpty) return alias;
            return m.group(1)?.trim() ?? '';
          },
        )
        .replaceAll(RegExp(r'[*_`~]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.isEmpty ? 'Empty note…' : cleaned;
  }

  VaultNote copyWith({
    String? id,
    String? title,
    String? content,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tagIds,
  }) {
    return VaultNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tagIds: tagIds ?? this.tagIds,
    );
  }
}

/// Represents a `[[wikilink]]` reference extracted from a note's Markdown.
@immutable
class OutgoingLink {
  const OutgoingLink({
    required this.targetTitle,
    this.resolvedNote,
  });

  final String targetTitle;
  final VaultNote? resolvedNote;

  bool get isResolved => resolvedNote != null;
}

/// Represents an incoming backlink from another note pointing to the active one.
@immutable
class BacklinkEntry {
  const BacklinkEntry({
    required this.sourceNote,
    required this.contextLine,
  });

  final VaultNote sourceNote;
  final String contextLine;
}

/// Shared parsing and formatting helpers for `[[wikilinks]]` and metadata.
abstract final class VaultTextUtils {
  /// Matches `[[Note Title]]` or `[[Note Title|Display Alias]]`.
  static final RegExp wikilinkPattern = RegExp(
    r'\[\[([^\[\]|\n]+)(?:\|([^\[\]\n]+))?\]\]',
  );

  /// Normalizes a note title for case-insensitive wikilink matching.
  static String normalizeTitle(String title) => title.trim().toLowerCase();

  /// Extracts unique wikilink target titles from Markdown while skipping
  /// fenced code blocks and inline code spans.
  static List<String> extractWikilinkTargets(String markdown) {
    final withoutCode = _stripCode(markdown);
    final seen = <String>{};
    final results = <String>[];
    for (final match in wikilinkPattern.allMatches(withoutCode)) {
      final rawTarget = match.group(1)?.trim() ?? '';
      if (rawTarget.isEmpty) continue;
      final key = normalizeTitle(rawTarget);
      if (seen.add(key)) {
        results.add(rawTarget);
      }
    }
    return results;
  }

  /// Returns the first non-empty line in [sourceContent] referencing
  /// [targetTitle], suitable for displaying in the Backlinks inspector.
  static String? extractBacklinkContext(
    String sourceContent,
    String targetTitle,
  ) {
    final normalizedTarget = normalizeTitle(targetTitle);
    final lines = sourceContent.split('\n');
    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      for (final match in wikilinkPattern.allMatches(line)) {
        final target = normalizeTitle(match.group(1) ?? '');
        if (target == normalizedTarget) {
          return line
              .replaceAll(RegExp(r'^#{1,6}\s+'), '')
              .replaceAll(RegExp(r'^[-*+]\s+\[[ xX]\]\s*'), '')
              .replaceAll(RegExp(r'^[-*+]\s+'), '')
              .replaceAll(RegExp(r'^>\s*'), '')
              .trim();
        }
      }
    }
    return null;
  }

  static String _stripCode(String markdown) {
    return markdown
        .replaceAll(RegExp(r'```[\s\S]*?```'), '')
        .replaceAll(RegExp(r'`[^`\n]*`'), '');
  }

  /// Formats a [DateTime] as a concise relative string (e.g. `2m ago`, `3d ago`).
  static String formatRelative(DateTime timestamp, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final diff = ref.difference(timestamp);
    if (diff.inSeconds < 45) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formatShortDate(timestamp);
  }

  /// Formats a [DateTime] as `Dec 19, 2026`.
  static String formatShortDate(DateTime timestamp) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[timestamp.month - 1]} ${timestamp.day}, ${timestamp.year}';
  }

  /// Formats a [DateTime] as `Dec 19, 2026 • 11:48`.
  static String formatTimestamp(DateTime timestamp) {
    final hh = timestamp.hour.toString().padLeft(2, '0');
    final mm = timestamp.minute.toString().padLeft(2, '0');
    return '${formatShortDate(timestamp)} • $hh:$mm';
  }
}
