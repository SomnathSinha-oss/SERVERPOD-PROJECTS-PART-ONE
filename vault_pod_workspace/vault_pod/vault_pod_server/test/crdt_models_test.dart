import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';
import 'package:vault_pod_server/src/generated/protocol.dart';

void main() {
  group('CRDT model serialization', () {
    final now = DateTime.utc(2026, 12, 19, 6, 30);
    final noteId = UuidValue.fromString('01940000-0000-7000-8000-000000000001');
    final targetId = UuidValue.fromString(
      '01940000-0000-7000-8000-000000000002',
    );
    final tagId = UuidValue.fromString('01940000-0000-7000-8000-000000000010');
    final joinId = UuidValue.fromString('01940000-0000-7000-8000-000000000100');

    test('Note round-trips through JSON and protocol JSON', () {
      final note = Note(
        id: noteId,
        spaceId: 7,
        title: 'Welcome to VaultPod',
        content: 'Linked to [[Architecture Notes]]',
        isPinned: true,
        createdAt: now,
        updatedAt: now,
      );

      final decoded = Note.fromJson(note.toJson());
      expect(decoded.id, noteId);
      expect(decoded.spaceId, 7);
      expect(decoded.title, 'Welcome to VaultPod');
      expect(decoded.content, 'Linked to [[Architecture Notes]]');
      expect(decoded.isPinned, isTrue);
      expect(decoded.createdAt, now);
      expect(decoded.updatedAt, now);

      final protocolDecoded = Note.fromJson(note.toJsonForProtocol());
      expect(protocolDecoded.title, note.title);
      expect(protocolDecoded.isPinned, isTrue);
    });

    test('Tag round-trips with optional colorHex', () {
      final tag = Tag(
        id: tagId,
        spaceId: 3,
        name: 'architecture',
        colorHex: '#38BDF8',
      );
      final decoded = Tag.fromJson(tag.toJson());
      expect(decoded.id, tagId);
      expect(decoded.name, 'architecture');
      expect(decoded.colorHex, '#38BDF8');

      final noColor = Tag.fromJson(Tag(id: tagId, name: 'daily').toJson());
      expect(noColor.colorHex, isNull);
    });

    test('NoteTag and NoteLink round-trip cleanly', () {
      final noteTag = NoteTag(id: joinId, noteId: noteId, tagId: tagId);
      final decodedTagJoin = NoteTag.fromJson(noteTag.toJson());
      expect(decodedTagJoin.id, joinId);
      expect(decodedTagJoin.noteId, noteId);
      expect(decodedTagJoin.tagId, tagId);

      final noteLink = NoteLink(
        id: joinId,
        sourceNoteId: noteId,
        targetNoteId: targetId,
      );
      final decodedLink = NoteLink.fromJson(noteLink.toJson());
      expect(decodedLink.id, joinId);
      expect(decodedLink.sourceNoteId, noteId);
      expect(decodedLink.targetNoteId, targetId);
    });
  });

  group('Dual migration integrity (PostgreSQL + SQLite)', () {
    const migrationVersion = '20261219062029319';

    test(
      'PostgreSQL migration includes synced tables, CRDT FKs, and indexes',
      () {
        final sqlFile = File('migrations/$migrationVersion/migration.sql');
        expect(sqlFile.existsSync(), isTrue);
        final sql = sqlFile.readAsStringSync();

        for (final table in [
          'notes',
          'tags',
          'note_tags',
          'note_links',
          'crdt_data_rows',
          'crdt_data_fields',
          'crdt_data_tombstone',
          'offline_sync_spaces',
          'offline_sync_space_members',
        ]) {
          expect(sql, contains('CREATE TABLE "$table"'));
        }

        expect(
          sql,
          contains(
            'CREATE UNIQUE INDEX "tag_space_name_idx" ON "tags" USING btree ("spaceId", "name")',
          ),
        );
        expect(sql, contains('DEFERRABLE INITIALLY DEFERRED'));
        expect(sql, contains('ON DELETE CASCADE'));
        expect(sql, isNot(contains('ON DELETE RESTRICT')));
        expect(
          sql,
          contains("VALUES ('serverpod_offline_sync'"),
        );
      },
    );

    test('Client SQLite migration mirrors synced STRICT tables and CRDT FKs', () {
      final dartFile = File(
        '../vault_pod_client/lib/migrations/$migrationVersion/migration.dart',
      );
      expect(dartFile.existsSync(), isTrue);
      final content = dartFile.readAsStringSync();

      for (final table in [
        'notes',
        'tags',
        'note_tags',
        'note_links',
        'crdt_data_rows',
        'crdt_data_fields',
        'crdt_data_tombstone',
        'offline_sync_spaces',
      ]) {
        expect(content, contains('CREATE TABLE "$table"'));
      }

      expect(
        content,
        contains(
          'CREATE UNIQUE INDEX "tag_space_name_idx" ON "tags" ("spaceId", "name")',
        ),
      );
      expect(content, contains('DEFERRABLE INITIALLY DEFERRED'));
      expect(content, contains('ON DELETE CASCADE'));
      expect(content, contains(') STRICT;'));
    });
  });
}
