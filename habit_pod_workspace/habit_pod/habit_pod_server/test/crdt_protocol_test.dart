import 'dart:io';

import 'package:habit_pod_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

void main() {
  const uuid = Uuid();

  group('CRDT Protocol Serialization', () {
    test('Habit round-trips through JSON with CRDT defaults', () {
      final id = uuid.v7obj();
      final now = DateTime.utc(2026, 12, 19, 10, 0, 0);
      final habit = Habit(
        id: id,
        spaceId: 7,
        title: 'Deep Work (2h)',
        description: 'Focus block',
        category: 'Engineering',
        colorHex: '#00FF66',
        scheduleType: 'specific_days',
        targetPerPeriod: 1,
        targetWeekdays: '1,2,3,4,5',
        freezeAllowancePerMonth: 3,
        isArchived: false,
        sortOrder: 2,
        createdAt: now,
        updatedAt: now,
      );

      final decoded = Habit.fromJson(habit.toJson());
      expect(decoded.id, id);
      expect(decoded.spaceId, 7);
      expect(decoded.title, 'Deep Work (2h)');
      expect(decoded.colorHex, '#00FF66');
      expect(decoded.targetWeekdays, '1,2,3,4,5');
      expect(decoded.freezeAllowancePerMonth, 3);
      expect(decoded.isArchived, isFalse);
      expect(decoded.createdAt, now);
    });

    test(
      'HabitCheckIn round-trips through JSON preserving freeze and note',
      () {
        final habitId = uuid.v7obj();
        final checkInId = uuid.v5obj(habitId.uuid, 'checkin:2026-12-19');
        final loggedAt = DateTime.utc(2026, 12, 19, 18, 30);

        final entry = HabitCheckIn(
          id: checkInId,
          spaceId: 3,
          habitId: habitId,
          dateKey: '2026-12-19',
          completedCount: 0,
          isFrozen: true,
          note: 'Travel day — streak preserved',
          loggedAt: loggedAt,
        );

        final decoded = HabitCheckIn.fromJson(entry.toJson());
        expect(decoded.id, checkInId);
        expect(decoded.habitId, habitId);
        expect(decoded.dateKey, '2026-12-19');
        expect(decoded.completedCount, 0);
        expect(decoded.isFrozen, isTrue);
        expect(decoded.note, 'Travel day — streak preserved');
        expect(decoded.loggedAt, loggedAt);
      },
    );

    test('HabitMilestone round-trips through JSON', () {
      final habitId = uuid.v7obj();
      final id = uuid.v5obj(habitId.uuid, 'milestone:streak_30');
      final achievedAt = DateTime.utc(2026, 12, 19, 20, 0);

      final milestone = HabitMilestone(
        id: id,
        spaceId: 3,
        habitId: habitId,
        milestoneType: 'streak_30',
        achievedAt: achievedAt,
      );

      final decoded = HabitMilestone.fromJson(milestone.toJson());
      expect(decoded.id, id);
      expect(decoded.habitId, habitId);
      expect(decoded.milestoneType, 'streak_30');
      expect(decoded.achievedAt, achievedAt);
    });
  });

  group('Dual Migration Integrity', () {
    test(
      'PostgreSQL migration defines CRDT tables, deferred FKs, and spaceId indexes',
      () {
        final sqlFile = File(
          'migrations/20261219104152435/migration.sql',
        );
        expect(sqlFile.existsSync(), isTrue);
        final sql = sqlFile.readAsStringSync();

        for (final table in <String>[
          'CREATE TABLE "habits"',
          'CREATE TABLE "habit_check_ins"',
          'CREATE TABLE "habit_milestones"',
          'CREATE TABLE "crdt_data_rows"',
          'CREATE TABLE "crdt_data_fields"',
          'CREATE TABLE "crdt_data_tombstone"',
          'CREATE TABLE "offline_sync_spaces"',
        ]) {
          expect(sql, contains(table));
        }

        expect(
          sql,
          contains(
            'CREATE UNIQUE INDEX "habit_check_in_space_habit_date_idx" '
            'ON "habit_check_ins" USING btree ("spaceId", "habitId", "dateKey")',
          ),
        );
        expect(
          sql,
          contains(
            'CREATE UNIQUE INDEX "habit_milestone_space_habit_type_idx" '
            'ON "habit_milestones" USING btree ("spaceId", "habitId", "milestoneType")',
          ),
        );
        expect(sql, contains('DEFERRABLE INITIALLY DEFERRED'));
        expect(sql, contains('ON DELETE CASCADE'));
        expect(sql, isNot(contains('ON DELETE RESTRICT')));
      },
    );

    test(
      'Client SQLite migration mirrors CRDT schema and composite unique indexes',
      () {
        final dartFile = File(
          '../habit_pod_client/lib/migrations/20261219104152435/migration.dart',
        );
        expect(dartFile.existsSync(), isTrue);
        final content = dartFile.readAsStringSync();

        expect(content, contains('CREATE TABLE "habits"'));
        expect(content, contains('CREATE TABLE "habit_check_ins"'));
        expect(content, contains('CREATE TABLE "habit_milestones"'));
        expect(content, contains('habit_check_in_space_habit_date_idx'));
        expect(content, contains('habit_milestone_space_habit_type_idx'));
        expect(content, contains('DEFERRABLE INITIALLY DEFERRED'));
        expect(content, contains('ON DELETE CASCADE'));
      },
    );
  });
}
