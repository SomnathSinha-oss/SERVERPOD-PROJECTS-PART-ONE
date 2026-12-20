import 'package:flutter_test/flutter_test.dart';
import 'package:vault_pod/models/vault_models.dart';
import 'package:vault_pod/services/markdown_exporter.dart';
import 'package:vault_pod/services/wikilink_parser.dart';
import 'package:vault_pod_client/vault_pod_client.dart';

void main() {
  group('WikilinkParser.extractTargets', () {
    test('extracts single and multiple wikilinks in order', () {
      const md =
          'Start with [[Welcome to VaultPod]], then check [[Architecture Notes]] and [[Daily Scratchpad]].';
      expect(
        WikilinkParser.extractTargets(md),
        ['Welcome to VaultPod', 'Architecture Notes', 'Daily Scratchpad'],
      );
    });

    test('deduplicates repeated wikilinks case-insensitively', () {
      const md = 'See [[Alpha]], [[alpha]], and [[ALPHA|Display]].';
      expect(WikilinkParser.extractTargets(md), ['Alpha']);
    });

    test('supports alias syntax and trims whitespace', () {
      const md = 'Read [[  CRDT Sync  |  Sync Engine  ]] now.';
      expect(WikilinkParser.extractTargets(md), ['CRDT Sync']);
    });

    test('ignores malformed, empty, and multiline brackets', () {
      const md = '''
Single [brackets] should not match.
Empty [[]] and [[   ]] should not match.
Unclosed [[Open only
Multiline [[Line one
line two]] should not match.
Valid [[Real Note]] should match.
''';
      expect(WikilinkParser.extractTargets(md), ['Real Note']);
    });

    test('skips wikilinks inside fenced code blocks and inline code', () {
      const md = '''
Inline `[[Ignored Inline]]` stays literal.

```dart
// [[Ignored In Code]]
final x = 1;
```

Only [[Actual Target]] is extracted.
''';
      expect(WikilinkParser.extractTargets(md), ['Actual Target']);
    });
  });

  group('WikilinkParser deterministic UUIDv5 keys', () {
    final spaceId = UuidValue.fromString(
      '00000000-0000-4000-8000-000000000001',
    );
    final noteA = UuidValue.fromString('00000000-0000-4000-8000-000000000010');
    final noteB = UuidValue.fromString('00000000-0000-4000-8000-000000000020');
    final tagA = UuidValue.fromString('00000000-0000-4000-8000-000000000100');

    test('produces stable IDs for identical inputs', () {
      expect(
        WikilinkParser.linkId(noteA, noteB),
        equals(WikilinkParser.linkId(noteA, noteB)),
      );
      expect(
        WikilinkParser.noteTagId(noteA, tagA),
        equals(WikilinkParser.noteTagId(noteA, tagA)),
      );
      expect(
        WikilinkParser.tagId(spaceId, '  Design  '),
        equals(WikilinkParser.tagId(spaceId, 'design')),
      );
    });

    test('distinguishes directed note link edges', () {
      expect(
        WikilinkParser.linkId(noteA, noteB),
        isNot(equals(WikilinkParser.linkId(noteB, noteA))),
      );
    });
  });

  group('WikilinkParser.reconcile', () {
    final now = DateTime.utc(2026, 12, 19);
    final source = Note(
      id: UuidValue.fromString('00000000-0000-4000-8000-000000000001'),
      title: 'Source Note',
      content:
          'Links to [[target alpha]], [[Missing Note]], and [[Source Note]].',
      createdAt: now,
      updatedAt: now,
    );
    final alpha = Note(
      id: UuidValue.fromString('00000000-0000-4000-8000-000000000002'),
      title: 'Target Alpha',
      content: '',
      createdAt: now,
      updatedAt: now,
    );
    final beta = Note(
      id: UuidValue.fromString('00000000-0000-4000-8000-000000000003'),
      title: 'Target Beta',
      content: '',
      createdAt: now,
      updatedAt: now,
    );

    test('inserts matched edges, ignores self/unresolved, deletes stale', () {
      final staleLink = NoteLink(
        id: WikilinkParser.linkId(source.id!, beta.id!),
        sourceNoteId: source.id!,
        targetNoteId: beta.id!,
      );

      final diff = WikilinkParser.reconcile(
        sourceNote: source,
        allNotes: [source, alpha, beta],
        existingOutgoingLinks: [staleLink],
      );

      expect(diff.toInsert, hasLength(1));
      expect(diff.toInsert.first.sourceNoteId, source.id);
      expect(diff.toInsert.first.targetNoteId, alpha.id);
      expect(
        diff.toInsert.first.id,
        WikilinkParser.linkId(source.id!, alpha.id!),
      );

      expect(diff.toDelete, hasLength(1));
      expect(diff.toDelete.first.targetNoteId, beta.id);
    });
  });

  group('VaultNote.snippet', () {
    test('replaces wikilinks cleanly without literal \$1', () {
      final now = DateTime(2026, 12, 19);
      final note = VaultNote(
        id: 'n1',
        title: 'Index',
        isPinned: false,
        createdAt: now,
        updatedAt: now,
        content: '''# Overview
Check [[Welcome to VaultPod]] and [[Architecture Notes|Arch Docs]].
> Quoted text
- [x] Done task
```dart
print("hi");
```''',
      );

      final snippet = note.snippet;
      expect(snippet, isNot(contains(r'$1')));
      expect(snippet, contains('Welcome to VaultPod'));
      expect(snippet, contains('Arch Docs'));
      expect(snippet, contains('[code]'));
      expect(snippet, isNot(contains('[[')));
      expect(snippet, isNot(contains(']]')));
    });

    test('returns fallback text when content is empty', () {
      final now = DateTime(2026, 12, 19);
      final note = VaultNote(
        id: 'n2',
        title: 'Blank',
        isPinned: false,
        createdAt: now,
        updatedAt: now,
        content: '   \n\t  ',
      );
      expect(note.snippet, 'Empty note…');
    });
  });

  group('sanitizeMarkdownFileName', () {
    test('creates clean filesystem-safe .md filenames', () {
      expect(
        sanitizeMarkdownFileName('Welcome to VaultPod!'),
        'Welcome_to_VaultPod.md',
      );
      expect(sanitizeMarkdownFileName('   '), 'untitled-note.md');
    });
  });
}
