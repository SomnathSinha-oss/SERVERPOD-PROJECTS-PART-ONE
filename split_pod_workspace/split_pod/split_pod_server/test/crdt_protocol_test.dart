import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:split_pod_server/src/generated/protocol.dart';
import 'package:test/test.dart';

void main() {
  const uuid = Uuid();

  group('CRDT Synced Model Serialization', () {
    test('ExpenseGroup round-trips JSON cleanly with default INR currency', () {
      final now = DateTime.utc(2026, 12, 19, 10, 0);
      final model = ExpenseGroup(
        id: uuid.v7obj(),
        name: 'Goa Trip 2026',
        iconName: 'beach',
        createdAt: now,
        updatedAt: now,
      );
      expect(model.currencyCode, 'INR');

      final json = model.toJson();
      final decoded = ExpenseGroup.fromJson(json);
      expect(decoded.id, model.id);
      expect(decoded.name, 'Goa Trip 2026');
      expect(decoded.currencyCode, 'INR');
      expect(decoded.iconName, 'beach');
    });

    test('GroupMember round-trips JSON cleanly', () {
      final groupId = uuid.v7obj();
      final member = GroupMember(
        id: uuid.v7obj(),
        groupId: groupId,
        displayName: 'Aarav',
        email: 'aarav@splitpod.dev',
        avatarColorHex: '#38BDF8',
      );
      final decoded = GroupMember.fromJson(member.toJson());
      expect(decoded.id, member.id);
      expect(decoded.groupId, groupId);
      expect(decoded.displayName, 'Aarav');
      expect(decoded.avatarColorHex, '#38BDF8');
    });

    test('Expense preserves offline receipt note and base64 image payload', () {
      final groupId = uuid.v7obj();
      final payerId = uuid.v7obj();
      final expense = Expense(
        id: uuid.v7obj(),
        groupId: groupId,
        paidByMemberId: payerId,
        title: 'Thalassa Dinner',
        amountCents: 684000,
        category: 'food',
        splitType: 'percentage',
        receiptNote: '• Pizza: ₹1,620\n• Service: ₹600',
        receiptImageBase64: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwC',
      );
      final decoded = Expense.fromJson(expense.toJson());
      expect(decoded.amountCents, 684000);
      expect(decoded.splitType, 'percentage');
      expect(decoded.receiptNote, expense.receiptNote);
      expect(decoded.receiptImageBase64, expense.receiptImageBase64);
    });

    test(
      'ExpenseSplit preserves UUIDv5 join ID, integer cents, and shareValue',
      () {
        final expenseId = uuid.v7obj();
        final memberId = uuid.v7obj();
        final joinId = uuid.v5obj(expenseId.uuid, 'member:${memberId.uuid}');
        final split = ExpenseSplit(
          id: joinId,
          expenseId: expenseId,
          memberId: memberId,
          owedCents: 3334,
          shareValue: 33.34,
        );
        final decoded = ExpenseSplit.fromJson(split.toJson());
        expect(decoded.id, joinId);
        expect(decoded.expenseId, expenseId);
        expect(decoded.memberId, memberId);
        expect(decoded.owedCents, 3334);
        expect(decoded.shareValue, closeTo(33.34, 0.0001));
      },
    );

    test('Settlement round-trips JSON cleanly', () {
      final settlement = Settlement(
        id: uuid.v7obj(),
        groupId: uuid.v7obj(),
        fromMemberId: uuid.v7obj(),
        toMemberId: uuid.v7obj(),
        amountCents: 250000,
        note: 'UPI Ref #12345',
      );
      final decoded = Settlement.fromJson(settlement.toJson());
      expect(decoded.id, settlement.id);
      expect(decoded.amountCents, 250000);
      expect(decoded.note, 'UPI Ref #12345');
    });
  });

  group('Dual Migration Integrity (PostgreSQL & SQLite)', () {
    test(
      'server migration defines all 5 synced tables, deferred Cascade FKs, and CRDT metadata',
      () {
        final registry = File(
          'migrations/migration_registry.txt',
        ).readAsLinesSync();
        final latestVersion = registry
            .where((l) => l.trim().isNotEmpty)
            .last
            .trim();
        final sqlFile = File('migrations/$latestVersion/migration.sql');
        expect(sqlFile.existsSync(), isTrue);

        final sql = sqlFile.readAsStringSync();
        for (final table in [
          'expense_groups',
          'group_members',
          'expenses',
          'expense_splits',
          'settlements',
          'crdt_data_rows',
          'crdt_data_fields',
          'crdt_data_tombstone',
          'offline_sync_spaces',
        ]) {
          expect(sql, contains('CREATE TABLE "$table"'));
        }

        expect(sql, contains('DEFERRABLE INITIALLY DEFERRED'));
        expect(sql, contains('ON DELETE CASCADE'));
        expect(sql, isNot(contains('ON DELETE RESTRICT')));
        expect(
          sql,
          contains(
            'CREATE UNIQUE INDEX "group_member_space_group_name_idx" ON "group_members" USING btree ("spaceId", "groupId", "displayName")',
          ),
        );
      },
    );

    test(
      'matching client SQLite migration defines STRICT tables and deferred Cascade FKs',
      () {
        final registry = File(
          'migrations/migration_registry.txt',
        ).readAsLinesSync();
        final latestVersion = registry
            .where((l) => l.trim().isNotEmpty)
            .last
            .trim();
        final clientMigration = File(
          '../split_pod_client/lib/migrations/$latestVersion/migration.dart',
        );
        expect(clientMigration.existsSync(), isTrue);

        final dart = clientMigration.readAsStringSync();
        for (final table in [
          'expense_groups',
          'group_members',
          'expenses',
          'expense_splits',
          'settlements',
          'crdt_data_rows',
          'offline_sync_spaces',
        ]) {
          expect(dart, contains('CREATE TABLE "$table"'));
        }
        expect(dart, contains(') STRICT;'));
        expect(dart, contains('DEFERRABLE INITIALLY DEFERRED'));
        expect(dart, contains('ON DELETE CASCADE'));
      },
    );
  });
}
