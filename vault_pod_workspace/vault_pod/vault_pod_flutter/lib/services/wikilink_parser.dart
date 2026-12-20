import 'package:vault_pod_client/vault_pod_client.dart';

/// Pure utility for extracting `[[wikilink]]` tokens from Markdown and
/// computing deterministic CRDT graph edge diffs for `NoteLink`.
abstract final class WikilinkParser {
  static const Uuid _uuid = Uuid();

  /// Matches `[[Target Title]]` or `[[Target Title|Display Alias]]`.
  static final RegExp _wikilinkPattern = RegExp(
    r'\[\[([^\[\]|\n]+)(?:\|([^\[\]\n]+))?\]\]',
  );

  /// Normalizes a note title for case-insensitive wikilink matching.
  static String normalizeTitle(String title) => title.trim().toLowerCase();

  /// Extracts unique `[[Target Title]]` values from [markdown] in order of
  /// appearance, skipping fenced code blocks and inline code spans.
  static List<String> extractTargets(String markdown) {
    final cleaned = _stripCode(markdown);
    final seen = <String>{};
    final targets = <String>[];

    for (final match in _wikilinkPattern.allMatches(cleaned)) {
      final rawTarget = match.group(1)?.trim() ?? '';
      if (rawTarget.isEmpty) continue;
      final key = normalizeTitle(rawTarget);
      if (seen.add(key)) {
        targets.add(rawTarget);
      }
    }
    return targets;
  }

  /// Derives a deterministic UUIDv5 primary key for a `NoteLink` edge so
  /// concurrent offline link creations converge on one CRDT row.
  static UuidValue linkId(UuidValue sourceNoteId, UuidValue targetNoteId) {
    return _uuid.v5obj(sourceNoteId.uuid, 'link:${targetNoteId.uuid}');
  }

  /// Derives a deterministic UUIDv5 primary key for a `NoteTag` join row.
  static UuidValue noteTagId(UuidValue noteId, UuidValue tagId) {
    return _uuid.v5obj(noteId.uuid, 'tag:${tagId.uuid}');
  }

  /// Derives a deterministic UUIDv5 primary key for a `Tag` scoped to a space.
  static UuidValue tagId(UuidValue spaceUuid, String name) {
    return _uuid.v5obj(spaceUuid.uuid, 'tag:${normalizeTitle(name)}');
  }

  /// Computes the `NoteLink` rows to insert and delete so [sourceNote]'s
  /// outgoing edges match the `[[wikilinks]]` currently in its Markdown.
  static WikilinkReconciliation reconcile({
    required Note sourceNote,
    required Iterable<Note> allNotes,
    required Iterable<NoteLink> existingOutgoingLinks,
  }) {
    final sourceId = sourceNote.id;
    if (sourceId == null) {
      return const WikilinkReconciliation(toInsert: [], toDelete: []);
    }

    // Index all notes by normalized title for O(1) lookup.
    final notesByTitle = <String, Note>{};
    for (final note in allNotes) {
      if (note.id == null) continue;
      final key = normalizeTitle(note.title);
      if (key.isEmpty) continue;
      notesByTitle.putIfAbsent(key, () => note);
    }

    final targets = extractTargets(sourceNote.content);
    final desiredTargetIds = <UuidValue>{};
    for (final targetTitle in targets) {
      final matched = notesByTitle[normalizeTitle(targetTitle)];
      final targetId = matched?.id;
      if (targetId != null && targetId != sourceId) {
        desiredTargetIds.add(targetId);
      }
    }

    final existingByTargetId = <UuidValue, NoteLink>{};
    final toDelete = <NoteLink>[];
    for (final link in existingOutgoingLinks) {
      final targetId = link.targetNoteId;
      if (!desiredTargetIds.contains(targetId) ||
          existingByTargetId.containsKey(targetId)) {
        toDelete.add(link);
      } else {
        existingByTargetId[targetId] = link;
      }
    }

    final toInsert = <NoteLink>[];
    for (final targetId in desiredTargetIds) {
      if (!existingByTargetId.containsKey(targetId)) {
        toInsert.add(
          NoteLink(
            id: linkId(sourceId, targetId),
            sourceNoteId: sourceId,
            targetNoteId: targetId,
          ),
        );
      }
    }

    return WikilinkReconciliation(toInsert: toInsert, toDelete: toDelete);
  }

  static String _stripCode(String markdown) {
    return markdown
        .replaceAll(RegExp(r'```[\s\S]*?```'), '')
        .replaceAll(RegExp(r'`[^`\n]*`'), '');
  }
}

/// Diff of `NoteLink` rows needed to keep the graph table aligned with a
/// note's Markdown content.
class WikilinkReconciliation {
  const WikilinkReconciliation({
    required this.toInsert,
    required this.toDelete,
  });

  final List<NoteLink> toInsert;
  final List<NoteLink> toDelete;

  bool get isEmpty => toInsert.isEmpty && toDelete.isEmpty;
}
