import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:study_pod_server/src/generated/protocol.dart';
import 'package:test/test.dart';

void main() {
  group('CRDT model serialization', () {
    const uuid = Uuid();
    final now = DateTime.utc(2026, 12, 20, 6, 30);

    test('StudyMember round-trips through JSON with defaults', () {
      final id = uuid.v4obj();
      final member = StudyMember(
        id: id,
        displayName: 'Ananya Sharma',
        handle: '@ananya_ece',
        department: 'ECE',
        reputationPoints: 165,
        acceptedCount: 4,
        questionsCount: 2,
        answersCount: 7,
        createdAt: now,
      );

      final decoded = StudyMember.fromJson(member.toJson());
      expect(decoded.id, id);
      expect(decoded.displayName, 'Ananya Sharma');
      expect(decoded.handle, '@ananya_ece');
      expect(decoded.department, 'ECE');
      expect(decoded.reputationPoints, 165);
      expect(decoded.acceptedCount, 4);
      expect(decoded.questionsCount, 2);
      expect(decoded.answersCount, 7);
      expect(decoded.createdAt, now);

      final defaults = StudyMember(
        displayName: 'New Peer',
        handle: '@new_peer',
        department: 'General',
      );
      expect(defaults.reputationPoints, 0);
      expect(defaults.acceptedCount, 0);
      expect(defaults.questionsCount, 0);
      expect(defaults.answersCount, 0);
    });

    test(
      'DoubtQuestion round-trips through JSON with LaTeX and acceptedAnswerId',
      () {
        final id = uuid.v4obj();
        final authorId = uuid.v4obj();
        final acceptedId = uuid.v4obj();
        final question = DoubtQuestion(
          id: id,
          authorId: authorId,
          title: r'Wien-bridge $f_0$',
          bodyMarkdown: r'$$f_0 = \frac{1}{2\pi RC}$$',
          subjectTag: 'Analog Electronics',
          tags: 'oscillator, rc',
          voteScore: 12,
          acceptedAnswerId: acceptedId,
          isResolved: true,
          createdAt: now,
          updatedAt: now,
        );

        final decoded = DoubtQuestion.fromJson(question.toJson());
        expect(decoded.id, id);
        expect(decoded.authorId, authorId);
        expect(decoded.acceptedAnswerId, acceptedId);
        expect(decoded.isResolved, isTrue);
        expect(decoded.bodyMarkdown, r'$$f_0 = \frac{1}{2\pi RC}$$');
        expect(decoded.voteScore, 12);
      },
    );

    test('DoubtAnswer round-trips through JSON', () {
      final id = uuid.v4obj();
      final qId = uuid.v4obj();
      final authorId = uuid.v4obj();
      final answer = DoubtAnswer(
        id: id,
        questionId: qId,
        authorId: authorId,
        bodyMarkdown: r'Use $\beta(j\omega_0) = 1/3$.',
        voteScore: 16,
        isAccepted: true,
        createdAt: now,
        updatedAt: now,
      );

      final decoded = DoubtAnswer.fromJson(answer.toJson());
      expect(decoded.id, id);
      expect(decoded.questionId, qId);
      expect(decoded.authorId, authorId);
      expect(decoded.voteScore, 16);
      expect(decoded.isAccepted, isTrue);
    });

    test('ReputationEvent round-trips through JSON', () {
      final id = uuid.v4obj();
      final memberId = uuid.v4obj();
      final targetId = uuid.v4obj();
      final event = ReputationEvent(
        id: id,
        memberId: memberId,
        delta: 15,
        reason: 'answer_accepted',
        targetId: targetId,
        createdAt: now,
      );

      final decoded = ReputationEvent.fromJson(event.toJson());
      expect(decoded.id, id);
      expect(decoded.memberId, memberId);
      expect(decoded.delta, 15);
      expect(decoded.reason, 'answer_accepted');
      expect(decoded.targetId, targetId);
      expect(decoded.createdAt, now);
    });
  });

  group('migration integrity', () {
    test('server PostgreSQL migration satisfies Serverpod CRDT rules', () {
      final migrationsDir = Directory('migrations');
      expect(migrationsDir.existsSync(), isTrue);

      final versionDirs =
          migrationsDir.listSync().whereType<Directory>().toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      expect(versionDirs, isNotEmpty);

      final sql = File(
        '${versionDirs.last.path}/migration.sql',
      ).readAsStringSync();

      // Domain tables exist.
      for (final table in [
        'study_members',
        'doubt_questions',
        'doubt_answers',
        'reputation_events',
      ]) {
        expect(sql, contains('CREATE TABLE "$table"'));
      }

      // Unique index on study_members includes spaceId.
      expect(
        sql,
        contains(
          'CREATE UNIQUE INDEX "study_members__spaceId__handle__unique_idx" ON "study_members" USING btree ("spaceId", "handle")',
        ),
      );

      // Non-nullable FKs are deferred + Cascade; no Restrict allowed.
      expect(sql, isNot(contains('ON DELETE RESTRICT')));
      expect(sql, contains('DEFERRABLE INITIALLY DEFERRED'));
      expect(sql, contains('ON DELETE CASCADE'));

      // Offline sync CRDT metadata tables & migration registry present.
      for (final crdtTable in [
        'offline_sync_spaces',
        'offline_sync_space_members',
        'crdt_data_rows',
        'crdt_data_fields',
        'crdt_data_tombstone',
      ]) {
        expect(sql, contains('CREATE TABLE "$crdtTable"'));
      }
      expect(sql, contains("VALUES ('serverpod_offline_sync'"));
    });

    test('client SQLite migration mirrors all synced domain and CRDT tables', () {
      final clientMigrationsDir = Directory(
        '../study_pod_client/lib/migrations',
      );
      expect(clientMigrationsDir.existsSync(), isTrue);

      final versionDirs =
          clientMigrationsDir.listSync().whereType<Directory>().toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      expect(versionDirs, isNotEmpty);

      final dartSql = File(
        '${versionDirs.last.path}/migration.dart',
      ).readAsStringSync();

      for (final table in [
        'study_members',
        'doubt_questions',
        'doubt_answers',
        'reputation_events',
        'offline_sync_spaces',
        'crdt_data_rows',
        'crdt_data_fields',
        'crdt_data_tombstone',
      ]) {
        expect(dartSql, contains('CREATE TABLE "$table"'));
      }
      expect(
        dartSql,
        contains(
          'CREATE UNIQUE INDEX "study_members__spaceId__handle__unique_idx" ON "study_members" ("spaceId", "handle")',
        ),
      );
      expect(dartSql, isNot(contains('ON DELETE RESTRICT')));
      expect(dartSql, contains('DEFERRABLE INITIALLY DEFERRED'));
    });
  });
}
