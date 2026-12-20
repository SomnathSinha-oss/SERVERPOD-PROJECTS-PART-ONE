import 'dart:math' as math;

import 'package:split_pod_client/split_pod_client.dart';

import '../models/split_types.dart';

/// A resolved transfer emitted by the Min-Cash-Flow debt simplification engine.
///
/// All amounts are strictly integer minor units ([amountCents]) to prevent
/// floating-point rounding drift.
@immutable
class SimplifiedTransfer {
  const SimplifiedTransfer({
    required this.fromMember,
    required this.toMember,
    required this.amountCents,
  });

  final GroupMember fromMember;
  final GroupMember toMember;
  final int amountCents;

  /// Converts to the ID-based [SimplifiedDebt] representation used by UI cards.
  SimplifiedDebt? toSimplifiedDebt() {
    final fromId = fromMember.id;
    final toId = toMember.id;
    if (fromId == null || toId == null) return null;
    return SimplifiedDebt(
      fromMemberId: fromId,
      toMemberId: toId,
      amountCents: amountCents,
    );
  }
}

/// Pure integer-cent Min-Cash-Flow debt simplification and split allocators.
abstract final class DebtSimplifier {
  /// Computes every member's exact net integer-cent balance from all [expenses],
  /// [expenseSplits], and [settlements] in a group.
  ///
  /// Convention:
  /// - `balance > 0` → Creditor (owed money by the group)
  /// - `balance < 0` → Debtor (owes money to the group)
  /// - `balance == 0` → Settled
  static Map<UuidValue, int> computeNetBalances({
    required List<GroupMember> members,
    required List<Expense> expenses,
    required Map<UuidValue, List<ExpenseSplit>> splitsByExpenseId,
    required List<Settlement> settlements,
  }) {
    final net = <UuidValue, int>{};
    for (final member in members) {
      final id = member.id;
      if (id != null) net[id] = 0;
    }

    for (final expense in expenses) {
      final expenseId = expense.id;
      final splits = expenseId == null
          ? const <ExpenseSplit>[]
          : (splitsByExpenseId[expenseId] ?? const <ExpenseSplit>[]);

      // Payer fronts the full expense amount.
      net[expense.paidByMemberId] =
          (net[expense.paidByMemberId] ?? 0) + expense.amountCents;

      // Each participant owes their exact share.
      for (final split in splits) {
        net[split.memberId] = (net[split.memberId] ?? 0) - split.owedCents;
      }
    }

    // Settlements move funds from debtor -> creditor.
    for (final settlement in settlements) {
      net[settlement.fromMemberId] =
          (net[settlement.fromMemberId] ?? 0) + settlement.amountCents;
      net[settlement.toMemberId] =
          (net[settlement.toMemberId] ?? 0) - settlement.amountCents;
    }

    return net;
  }

  /// Runs the greedy Min-Cash-Flow graph algorithm and returns rich
  /// [SimplifiedTransfer] objects referencing the actual [GroupMember] rows.
  static List<SimplifiedTransfer> simplifyGroupTransfers({
    required List<GroupMember> members,
    required List<Expense> expenses,
    required Map<UuidValue, List<ExpenseSplit>> splitsByExpenseId,
    required List<Settlement> settlements,
  }) {
    final membersById = <UuidValue, GroupMember>{
      for (final member in members)
        if (member.id != null) member.id!: member,
    };

    final net = computeNetBalances(
      members: members,
      expenses: expenses,
      splitsByExpenseId: splitsByExpenseId,
      settlements: settlements,
    );

    final rawTransfers = simplifyBalances(net);
    return [
      for (final transfer in rawTransfers)
        if (membersById.containsKey(transfer.fromMemberId) &&
            membersById.containsKey(transfer.toMemberId))
          SimplifiedTransfer(
            fromMember: membersById[transfer.fromMemberId]!,
            toMember: membersById[transfer.toMemberId]!,
            amountCents: transfer.amountCents,
          ),
    ];
  }

  /// Computes exact per-member net balances and the minimal transfer graph
  /// needed to settle every member in a group.
  static GroupBalanceSummary computeGroupSummary({
    required List<GroupMember> members,
    required List<Expense> expenses,
    required Map<UuidValue, List<ExpenseSplit>> splitsByExpenseId,
    required List<Settlement> settlements,
    UuidValue? activeMemberId,
  }) {
    final net = computeNetBalances(
      members: members,
      expenses: expenses,
      splitsByExpenseId: splitsByExpenseId,
      settlements: settlements,
    );

    var totalSpent = 0;
    for (final expense in expenses) {
      totalSpent += expense.amountCents;
    }

    final simplified = simplifyBalances(net);
    final activeNet = activeMemberId == null ? 0 : (net[activeMemberId] ?? 0);

    return GroupBalanceSummary(
      memberBalances: net,
      simplifiedDebts: simplified,
      totalSpentCents: totalSpent,
      activeMemberNetCents: activeNet,
    );
  }

  /// Greedy Min-Cash-Flow reduction backed by binary max-heaps:
  /// repeatedly matches the largest debtor with the largest creditor and emits
  /// a transfer for `min(debt, credit)` until all balances reach zero.
  ///
  /// Time complexity: `O(V log V)` where `V` is the number of non-zero members.
  /// Strictly preserves integer cent conservation.
  static List<SimplifiedDebt> simplifyBalances(Map<UuidValue, int> net) {
    final creditors = _MaxHeap<_MemberAmount>();
    final debtors = _MaxHeap<_MemberAmount>();

    net.forEach((memberId, balance) {
      if (balance > 0) {
        creditors.push(_MemberAmount(memberId, balance));
      } else if (balance < 0) {
        debtors.push(_MemberAmount(memberId, -balance));
      }
    });

    final transfers = <SimplifiedDebt>[];
    while (creditors.isNotEmpty && debtors.isNotEmpty) {
      final creditor = creditors.pop();
      final debtor = debtors.pop();
      final settled = math.min(creditor.amountCents, debtor.amountCents);

      if (settled > 0) {
        transfers.add(
          SimplifiedDebt(
            fromMemberId: debtor.memberId,
            toMemberId: creditor.memberId,
            amountCents: settled,
          ),
        );
      }

      final remCredit = creditor.amountCents - settled;
      final remDebit = debtor.amountCents - settled;

      if (remCredit > 0) {
        creditors.push(_MemberAmount(creditor.memberId, remCredit));
      }
      if (remDebit > 0) {
        debtors.push(_MemberAmount(debtor.memberId, remDebit));
      }
    }

    return transfers;
  }

  /// Splits [totalCents] equally across [memberIds], distributing remainder
  /// cents deterministically to the first participants so the sum matches exactly.
  static Map<UuidValue, int> allocateEqual(
    int totalCents,
    List<UuidValue> memberIds,
  ) {
    final result = <UuidValue, int>{};
    if (memberIds.isEmpty || totalCents <= 0) {
      for (final id in memberIds) {
        result[id] = 0;
      }
      return result;
    }

    final base = totalCents ~/ memberIds.length;
    var remainder = totalCents % memberIds.length;
    for (final id in memberIds) {
      final extra = remainder > 0 ? 1 : 0;
      if (remainder > 0) remainder--;
      result[id] = base + extra;
    }
    return result;
  }

  /// Converts percentage shares (expected to sum to ~100%) into integer cents
  /// using largest-remainder rounding so shares sum strictly to [totalCents].
  static Map<UuidValue, int> allocatePercentages(
    int totalCents,
    Map<UuidValue, double> percentages,
  ) {
    final result = <UuidValue, int>{};
    if (percentages.isEmpty) return result;
    if (totalCents <= 0) {
      for (final id in percentages.keys) {
        result[id] = 0;
      }
      return result;
    }

    final rawEntries = <({UuidValue id, int floorCents, double frac})>[];
    var floorSum = 0;
    for (final entry in percentages.entries) {
      final exact = totalCents * (entry.value / 100.0);
      final floored = exact.floor();
      floorSum += floored;
      rawEntries.add((
        id: entry.key,
        floorCents: floored,
        frac: exact - floored,
      ));
    }

    var leftover = totalCents - floorSum;
    final sorted = [...rawEntries]..sort((a, b) => b.frac.compareTo(a.frac));
    final bonus = <UuidValue, int>{};
    for (final item in sorted) {
      if (leftover <= 0) break;
      bonus[item.id] = 1;
      leftover--;
    }

    for (final item in rawEntries) {
      result[item.id] = item.floorCents + (bonus[item.id] ?? 0);
    }
    return result;
  }
}

final class _MemberAmount implements Comparable<_MemberAmount> {
  const _MemberAmount(this.memberId, this.amountCents);

  final UuidValue memberId;
  final int amountCents;

  @override
  int compareTo(_MemberAmount other) {
    final byAmount = amountCents.compareTo(other.amountCents);
    if (byAmount != 0) return byAmount;
    // Deterministic tie-breaker so graph output is stable across runs.
    return other.memberId.uuid.compareTo(memberId.uuid);
  }
}

/// Simple binary max-heap for deterministic `O(log V)` greedy extraction.
final class _MaxHeap<T extends Comparable<T>> {
  final List<T> _items = [];

  bool get isNotEmpty => _items.isNotEmpty;

  void push(T value) {
    _items.add(value);
    _siftUp(_items.length - 1);
  }

  T pop() {
    final top = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      _siftDown(0);
    }
    return top;
  }

  void _siftUp(int index) {
    var i = index;
    while (i > 0) {
      final parent = (i - 1) >> 1;
      if (_items[i].compareTo(_items[parent]) <= 0) break;
      final tmp = _items[i];
      _items[i] = _items[parent];
      _items[parent] = tmp;
      i = parent;
    }
  }

  void _siftDown(int index) {
    var i = index;
    final len = _items.length;
    while (true) {
      final left = (i << 1) + 1;
      final right = left + 1;
      var largest = i;
      if (left < len && _items[left].compareTo(_items[largest]) > 0) {
        largest = left;
      }
      if (right < len && _items[right].compareTo(_items[largest]) > 0) {
        largest = right;
      }
      if (largest == i) break;
      final tmp = _items[i];
      _items[i] = _items[largest];
      _items[largest] = tmp;
      i = largest;
    }
  }
}
