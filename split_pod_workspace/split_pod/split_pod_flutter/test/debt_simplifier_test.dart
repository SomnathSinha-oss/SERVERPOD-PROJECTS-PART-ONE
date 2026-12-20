import 'package:flutter_test/flutter_test.dart';
import 'package:split_pod/services/csv_exporter.dart';
import 'package:split_pod/services/debt_simplifier.dart';
import 'package:split_pod_client/split_pod_client.dart';

void main() {
  const uuid = Uuid();

  group('DebtSimplifier allocations', () {
    test('handles odd ₹100 / 3 split (10000 paise) without losing a cent', () {
      final ids = [uuid.v4obj(), uuid.v4obj(), uuid.v4obj()];
      final result = DebtSimplifier.allocateEqual(10000, ids);
      expect(result.values.fold<int>(0, (a, b) => a + b), 10000);
      expect(result.values.toList(), [3334, 3333, 3333]);
    });

    test(
      'allocatePercentages preserves exact total with largest-remainder',
      () {
        final a = uuid.v4obj();
        final b = uuid.v4obj();
        final c = uuid.v4obj();
        final result = DebtSimplifier.allocatePercentages(1000, {
          a: 33.33,
          b: 33.33,
          c: 33.34,
        });
        expect(result.values.fold<int>(0, (acc, v) => acc + v), 1000);
      },
    );
  });

  group('Min-Cash-Flow graph simplification', () {
    test('cancels circular debt A -> B -> C -> A down to 0 transfers', () {
      final groupId = uuid.v4obj();
      final a = GroupMember(
        id: uuid.v4obj(),
        groupId: groupId,
        displayName: 'A',
      );
      final b = GroupMember(
        id: uuid.v4obj(),
        groupId: groupId,
        displayName: 'B',
      );
      final c = GroupMember(
        id: uuid.v4obj(),
        groupId: groupId,
        displayName: 'C',
      );
      final members = [a, b, c];

      // A paid 500 for B, B paid 500 for C, C paid 500 for A.
      final e1 = uuid.v4obj();
      final e2 = uuid.v4obj();
      final e3 = uuid.v4obj();
      final expenses = [
        Expense(
          id: e1,
          groupId: groupId,
          paidByMemberId: a.id!,
          title: 'A for B',
          amountCents: 50000,
          category: 'food',
          splitType: 'exact',
        ),
        Expense(
          id: e2,
          groupId: groupId,
          paidByMemberId: b.id!,
          title: 'B for C',
          amountCents: 50000,
          category: 'food',
          splitType: 'exact',
        ),
        Expense(
          id: e3,
          groupId: groupId,
          paidByMemberId: c.id!,
          title: 'C for A',
          amountCents: 50000,
          category: 'food',
          splitType: 'exact',
        ),
      ];
      final splits = {
        e1: [ExpenseSplit(expenseId: e1, memberId: b.id!, owedCents: 50000)],
        e2: [ExpenseSplit(expenseId: e2, memberId: c.id!, owedCents: 50000)],
        e3: [ExpenseSplit(expenseId: e3, memberId: a.id!, owedCents: 50000)],
      };

      final transfers = DebtSimplifier.simplifyGroupTransfers(
        members: members,
        expenses: expenses,
        splitsByExpenseId: splits,
        settlements: const [],
      );
      expect(transfers, isEmpty);
    });

    test('multi-payer uneven splits preserve strict cent conservation', () {
      final groupId = uuid.v4obj();
      final members = [
        GroupMember(id: uuid.v4obj(), groupId: groupId, displayName: 'You'),
        GroupMember(id: uuid.v4obj(), groupId: groupId, displayName: 'Aarav'),
        GroupMember(id: uuid.v4obj(), groupId: groupId, displayName: 'Meera'),
        GroupMember(id: uuid.v4obj(), groupId: groupId, displayName: 'Rohan'),
      ];
      final ids = members.map((m) => m.id!).toList();

      final e1 = uuid.v4obj();
      final e2 = uuid.v4obj();
      final e3 = uuid.v4obj();
      final expenses = [
        Expense(
          id: e1,
          groupId: groupId,
          paidByMemberId: ids[0],
          title: 'Cab',
          amountCents: 10000, // ₹100 / 3 = 3334 + 3333 + 3333
          category: 'transport',
          splitType: 'equal',
        ),
        Expense(
          id: e2,
          groupId: groupId,
          paidByMemberId: ids[1],
          title: 'Coffee',
          amountCents: 7777,
          category: 'food',
          splitType: 'percentage',
        ),
        Expense(
          id: e3,
          groupId: groupId,
          paidByMemberId: ids[2],
          title: 'Tickets',
          amountCents: 12345,
          category: 'entertainment',
          splitType: 'exact',
        ),
      ];

      final e1Alloc = DebtSimplifier.allocateEqual(10000, [
        ids[0],
        ids[1],
        ids[2],
      ]);
      final e2Alloc = DebtSimplifier.allocatePercentages(7777, {
        ids[0]: 20,
        ids[1]: 30,
        ids[2]: 15,
        ids[3]: 35,
      });
      final splits = {
        e1: [
          for (final entry in e1Alloc.entries)
            ExpenseSplit(
              expenseId: e1,
              memberId: entry.key,
              owedCents: entry.value,
            ),
        ],
        e2: [
          for (final entry in e2Alloc.entries)
            ExpenseSplit(
              expenseId: e2,
              memberId: entry.key,
              owedCents: entry.value,
            ),
        ],
        e3: [
          ExpenseSplit(expenseId: e3, memberId: ids[0], owedCents: 4000),
          ExpenseSplit(expenseId: e3, memberId: ids[1], owedCents: 3000),
          ExpenseSplit(expenseId: e3, memberId: ids[2], owedCents: 2345),
          ExpenseSplit(expenseId: e3, memberId: ids[3], owedCents: 3000),
        ],
      };

      final net = DebtSimplifier.computeNetBalances(
        members: members,
        expenses: expenses,
        splitsByExpenseId: splits,
        settlements: const [],
      );
      expect(net.values.fold<int>(0, (a, b) => a + b), 0);

      final transfers = DebtSimplifier.simplifyGroupTransfers(
        members: members,
        expenses: expenses,
        splitsByExpenseId: splits,
        settlements: const [],
      );
      expect(transfers.length, lessThanOrEqualTo(3));

      final after = Map<UuidValue, int>.from(net);
      for (final t in transfers) {
        after[t.fromMember.id!] = after[t.fromMember.id!]! + t.amountCents;
        after[t.toMember.id!] = after[t.toMember.id!]! - t.amountCents;
      }
      expect(after.values.every((v) => v == 0), isTrue);
    });

    test(
      'partial and full settlements reduce remaining transfers accurately',
      () {
        final groupId = uuid.v4obj();
        final alice = GroupMember(
          id: uuid.v4obj(),
          groupId: groupId,
          displayName: 'Alice',
        );
        final bob = GroupMember(
          id: uuid.v4obj(),
          groupId: groupId,
          displayName: 'Bob',
        );
        final members = [alice, bob];

        final expId = uuid.v4obj();
        final expenses = [
          Expense(
            id: expId,
            groupId: groupId,
            paidByMemberId: alice.id!,
            title: 'Hotel',
            amountCents: 100000,
            category: 'stay',
            splitType: 'equal',
          ),
        ];
        final splits = {
          expId: [
            ExpenseSplit(
              expenseId: expId,
              memberId: alice.id!,
              owedCents: 50000,
            ),
            ExpenseSplit(expenseId: expId, memberId: bob.id!, owedCents: 50000),
          ],
        };

        // Partial settlement: Bob pays ₹200 of ₹500 owed -> ₹300 remains.
        final partial = [
          Settlement(
            groupId: groupId,
            fromMemberId: bob.id!,
            toMemberId: alice.id!,
            amountCents: 20000,
          ),
        ];
        final afterPartial = DebtSimplifier.simplifyGroupTransfers(
          members: members,
          expenses: expenses,
          splitsByExpenseId: splits,
          settlements: partial,
        );
        expect(afterPartial, hasLength(1));
        expect(afterPartial.first.fromMember.id, bob.id);
        expect(afterPartial.first.toMember.id, alice.id);
        expect(afterPartial.first.amountCents, 30000);

        // Full settlement: Bob pays remaining ₹300 -> 0 transfers remain.
        final full = [
          ...partial,
          Settlement(
            groupId: groupId,
            fromMemberId: bob.id!,
            toMemberId: alice.id!,
            amountCents: 30000,
          ),
        ];
        final afterFull = DebtSimplifier.simplifyGroupTransfers(
          members: members,
          expenses: expenses,
          splitsByExpenseId: splits,
          settlements: full,
        );
        expect(afterFull, isEmpty);
      },
    );
  });

  group('CSV Summary Export', () {
    test('escapes commas/quotes and emits all sections cleanly', () {
      final groupId = uuid.v4obj();
      final group = ExpenseGroup(
        id: groupId,
        name: 'Goa, "South" Trip',
        currencyCode: 'INR',
      );
      final you = GroupMember(
        id: uuid.v4obj(),
        groupId: groupId,
        displayName: 'You',
      );
      final aarav = GroupMember(
        id: uuid.v4obj(),
        groupId: groupId,
        displayName: 'Aarav',
      );
      final expId = uuid.v4obj();
      final expense = Expense(
        id: expId,
        groupId: groupId,
        paidByMemberId: you.id!,
        title: 'Dinner, Drinks & Tax',
        amountCents: 20000,
        category: 'food',
        splitType: 'equal',
        receiptNote: 'Line 1\nLine 2',
      );
      final splits = {
        expId: [
          ExpenseSplit(expenseId: expId, memberId: you.id!, owedCents: 10000),
          ExpenseSplit(expenseId: expId, memberId: aarav.id!, owedCents: 10000),
        ],
      };
      final summary = DebtSimplifier.computeGroupSummary(
        members: [you, aarav],
        expenses: [expense],
        splitsByExpenseId: splits,
        settlements: const [],
        activeMemberId: you.id,
      );

      final csv = buildGroupCsvSummary(
        group: group,
        members: [you, aarav],
        expenses: [expense],
        settlements: const [],
        summary: summary,
      );

      expect(csv, contains('"Goa, ""South"" Trip"'));
      expect(csv, contains('"Dinner, Drinks & Tax"'));
      expect(csv, contains('Line 1 | Line 2'));
      expect(csv, contains('EXPENSES'));
      expect(csv, contains('SETTLEMENTS'));
      expect(csv, contains('SIMPLIFIED DEBTS (MIN-CASH-FLOW)'));
      expect(csv, contains('MEMBER NET BALANCES'));
      expect(csvFilenameForGroup(group), 'splitpod-goa-south-trip-summary.csv');
    });
  });
}
