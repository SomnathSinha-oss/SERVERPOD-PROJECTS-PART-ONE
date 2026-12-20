// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../models/split_types.dart';
import '../services/debt_simplifier.dart';
import '../theme/split_theme.dart';

/// Backend-agnostic controller contract for SplitPod's UI workspace.
///
/// Swap [InMemorySplitPodController] with a Serverpod CRDT `OfflineSyncDatabaseSession`
/// implementation without modifying any screen or widget.
abstract class SplitPodController extends ChangeNotifier {
  SyncConnectionState get syncState;
  DateTime? get lastSyncedAt;
  int get pendingOpsCount;
  String? get syncErrorMessage => null;
  bool get isInitialized => true;

  List<ExpenseGroup> get groups;
  UuidValue? get selectedGroupId;
  ExpenseGroup? get selectedGroup;

  String get currentUserName;

  /// Returns members belonging to [groupId].
  List<GroupMember> membersForGroup(UuidValue groupId);

  /// Identifies the local user's member row inside [groupId], if present.
  GroupMember? activeMemberForGroup(UuidValue groupId);

  /// Returns all expenses belonging to [groupId].
  List<Expense> expensesForGroup(UuidValue groupId);

  /// Returns splits attached to [expenseId].
  List<ExpenseSplit> splitsForExpense(UuidValue expenseId);

  /// Returns all settlements belonging to [groupId].
  List<Settlement> settlementsForGroup(UuidValue groupId);

  /// Returns combined chronological feed entries (newest first).
  List<FeedEntry> feedForGroup(UuidValue groupId);

  /// Returns net balances and simplified Min-Cash-Flow transfers for [groupId].
  GroupBalanceSummary balanceSummaryForGroup(UuidValue groupId);

  /// Returns overall "you are owed" vs "you owe" standing across all groups.
  OverallBalanceSummary get overallBalanceSummary;

  void selectGroup(UuidValue groupId);

  Future<ExpenseGroup> createGroup({
    required String name,
    required String currencyCode,
    String? iconName,
    List<String> initialMemberNames = const [],
  });

  Future<GroupMember> addMember({
    required UuidValue groupId,
    required String displayName,
    String? email,
    String? avatarColorHex,
  });

  Future<void> deleteGroup(UuidValue groupId);

  Future<void> removeMember(UuidValue memberId);

  Future<Expense> saveExpense({
    UuidValue? expenseId,
    required UuidValue groupId,
    required UuidValue paidByMemberId,
    required String title,
    required int amountCents,
    required String category,
    required SplitMode splitMode,
    required List<SplitDraftInput> splits,
    required DateTime incurredAt,
    String? receiptNote,
    String? receiptImageBase64,
  });

  Future<void> deleteExpense(UuidValue expenseId);

  Future<Settlement> recordSettlement({
    required UuidValue groupId,
    required UuidValue fromMemberId,
    required UuidValue toMemberId,
    required int amountCents,
    String? note,
    DateTime? settledAt,
  });

  Future<void> triggerSync();
}

/// Interactive in-memory implementation pre-seeded with realistic SplitPod data
/// so the Flutter Web workspace can be explored and tested immediately before
/// wiring up the live Serverpod CRDT session.
class InMemorySplitPodController extends SplitPodController {
  InMemorySplitPodController() {
    _seedDemoData();
    if (_groups.isNotEmpty) {
      _selectedGroupId = _groups.first.id;
    }
  }

  static const _uuid = Uuid();

  SyncConnectionState _syncState = SyncConnectionState.synced;
  DateTime? _lastSyncedAt = DateTime.now().subtract(const Duration(minutes: 2));
  int _pendingOpsCount = 0;

  final List<ExpenseGroup> _groups = [];
  final Map<UuidValue, List<GroupMember>> _membersByGroup = {};
  final Map<UuidValue, List<Expense>> _expensesByGroup = {};
  final Map<UuidValue, List<ExpenseSplit>> _splitsByExpense = {};
  final Map<UuidValue, List<Settlement>> _settlementsByGroup = {};
  UuidValue? _selectedGroupId;

  @override
  String get currentUserName => 'You';

  @override
  SyncConnectionState get syncState => _syncState;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  @override
  int get pendingOpsCount => _pendingOpsCount;

  @override
  List<ExpenseGroup> get groups => List.unmodifiable(_groups);

  @override
  UuidValue? get selectedGroupId => _selectedGroupId;

  @override
  ExpenseGroup? get selectedGroup {
    final targetId = _selectedGroupId;
    if (targetId == null) return null;
    for (final group in _groups) {
      if (group.id == targetId) return group;
    }
    return null;
  }

  @override
  List<GroupMember> membersForGroup(UuidValue groupId) =>
      List.unmodifiable(_membersByGroup[groupId] ?? const []);

  @override
  GroupMember? activeMemberForGroup(UuidValue groupId) {
    final members = _membersByGroup[groupId];
    if (members == null || members.isEmpty) return null;
    for (final member in members) {
      if (member.displayName.toLowerCase() == currentUserName.toLowerCase()) {
        return member;
      }
    }
    return members.first;
  }

  @override
  List<Expense> expensesForGroup(UuidValue groupId) {
    final list = [...?_expensesByGroup[groupId]];
    list.sort((a, b) => b.incurredAt.compareTo(a.incurredAt));
    return list;
  }

  @override
  List<ExpenseSplit> splitsForExpense(UuidValue expenseId) =>
      List.unmodifiable(_splitsByExpense[expenseId] ?? const []);

  @override
  List<Settlement> settlementsForGroup(UuidValue groupId) {
    final list = [...?_settlementsByGroup[groupId]];
    list.sort((a, b) => b.settledAt.compareTo(a.settledAt));
    return list;
  }

  @override
  List<FeedEntry> feedForGroup(UuidValue groupId) {
    final entries = <FeedEntry>[
      for (final expense in _expensesByGroup[groupId] ?? const <Expense>[])
        ExpenseFeedEntry(
          expense: expense,
          splits: expense.id == null
              ? const []
              : (_splitsByExpense[expense.id!] ?? const []),
        ),
      for (final settlement
          in _settlementsByGroup[groupId] ?? const <Settlement>[])
        SettlementFeedEntry(settlement),
    ];
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  @override
  GroupBalanceSummary balanceSummaryForGroup(UuidValue groupId) {
    final members = _membersByGroup[groupId] ?? const [];
    final expenses = _expensesByGroup[groupId] ?? const [];
    final settlements = _settlementsByGroup[groupId] ?? const [];
    final activeMember = activeMemberForGroup(groupId);

    return DebtSimplifier.computeGroupSummary(
      members: members,
      expenses: expenses,
      splitsByExpenseId: _splitsByExpense,
      settlements: settlements,
      activeMemberId: activeMember?.id,
    );
  }

  @override
  OverallBalanceSummary get overallBalanceSummary {
    var owedToYou = 0;
    var youOwe = 0;
    for (final group in _groups) {
      final id = group.id;
      if (id == null) continue;
      final net = balanceSummaryForGroup(id).activeMemberNetCents;
      if (net > 0) {
        owedToYou += net;
      } else if (net < 0) {
        youOwe += -net;
      }
    }
    return OverallBalanceSummary(
      totalOwedToYouCents: owedToYou,
      totalYouOweCents: youOwe,
    );
  }

  @override
  void selectGroup(UuidValue groupId) {
    if (_selectedGroupId == groupId) return;
    _selectedGroupId = groupId;
    notifyListeners();
  }

  @override
  Future<ExpenseGroup> createGroup({
    required String name,
    required String currencyCode,
    String? iconName,
    List<String> initialMemberNames = const [],
  }) async {
    final now = DateTime.now();
    final groupId = _uuid.v7obj();
    final group = ExpenseGroup(
      id: groupId,
      name: name.trim(),
      currencyCode: currencyCode,
      iconName: iconName ?? 'beach',
      createdAt: now,
      updatedAt: now,
    );

    _groups.insert(0, group);
    _membersByGroup[groupId] = [];
    _expensesByGroup[groupId] = [];
    _settlementsByGroup[groupId] = [];

    // Always ensure the local user is in the group.
    final names = <String>[
      currentUserName,
      ...initialMemberNames
          .map((n) => n.trim())
          .where((n) => n.isNotEmpty && n.toLowerCase() != 'you'),
    ];
    for (var i = 0; i < names.length; i++) {
      final color =
          SplitColors.avatarPalette[i % SplitColors.avatarPalette.length];
      _membersByGroup[groupId]!.add(
        GroupMember(
          id: _uuid.v7obj(),
          groupId: groupId,
          displayName: names[i],
          avatarColorHex: colorToHex(color),
        ),
      );
    }

    _selectedGroupId = groupId;
    _markPendingLocalWrite();
    notifyListeners();
    return group;
  }

  @override
  Future<GroupMember> addMember({
    required UuidValue groupId,
    required String displayName,
    String? email,
    String? avatarColorHex,
  }) async {
    final list = _membersByGroup.putIfAbsent(groupId, () => []);
    final chosenHex =
        avatarColorHex ??
        colorToHex(
          SplitColors.avatarPalette[list.length %
              SplitColors.avatarPalette.length],
        );

    final member = GroupMember(
      id: _uuid.v7obj(),
      groupId: groupId,
      displayName: displayName.trim(),
      email: email?.trim().isEmpty == true ? null : email?.trim(),
      avatarColorHex: chosenHex,
    );
    list.add(member);
    _markPendingLocalWrite();
    notifyListeners();
    return member;
  }

  @override
  Future<void> deleteGroup(UuidValue groupId) async {
    _groups.removeWhere((g) => g.id == groupId);
    final removedExpenses = _expensesByGroup.remove(groupId) ?? const [];
    for (final expense in removedExpenses) {
      if (expense.id != null) {
        _splitsByExpense.remove(expense.id!);
      }
    }
    _membersByGroup.remove(groupId);
    _settlementsByGroup.remove(groupId);
    if (_selectedGroupId == groupId) {
      _selectedGroupId = _groups.isNotEmpty ? _groups.first.id : null;
    }
    _markPendingLocalWrite();
    notifyListeners();
  }

  @override
  Future<void> removeMember(UuidValue memberId) async {
    for (final entry in _membersByGroup.entries) {
      final before = entry.value.length;
      entry.value.removeWhere((m) => m.id == memberId);
      if (entry.value.length != before) {
        final groupId = entry.key;
        final expenses = _expensesByGroup[groupId] ?? const [];
        expenses.removeWhere((e) => e.paidByMemberId == memberId);
        for (final expense in expenses) {
          if (expense.id != null) {
            _splitsByExpense[expense.id!]?.removeWhere(
              (s) => s.memberId == memberId,
            );
          }
        }
        _settlementsByGroup[groupId]?.removeWhere(
          (s) => s.fromMemberId == memberId || s.toMemberId == memberId,
        );
      }
    }
    _markPendingLocalWrite();
    notifyListeners();
  }

  @override
  Future<Expense> saveExpense({
    UuidValue? expenseId,
    required UuidValue groupId,
    required UuidValue paidByMemberId,
    required String title,
    required int amountCents,
    required String category,
    required SplitMode splitMode,
    required List<SplitDraftInput> splits,
    required DateTime incurredAt,
    String? receiptNote,
    String? receiptImageBase64,
  }) async {
    final now = DateTime.now();
    final id = expenseId ?? _uuid.v7obj();
    final expenses = _expensesByGroup.putIfAbsent(groupId, () => []);

    final existingIdx = expenses.indexWhere((e) => e.id == id);
    final createdAt = existingIdx >= 0 ? expenses[existingIdx].createdAt : now;

    final expense = Expense(
      id: id,
      groupId: groupId,
      paidByMemberId: paidByMemberId,
      title: title.trim(),
      amountCents: amountCents,
      category: category,
      splitType: splitMode.storageKey,
      receiptNote: receiptNote?.trim().isEmpty == true
          ? null
          : receiptNote?.trim(),
      receiptImageBase64: receiptImageBase64?.trim().isEmpty == true
          ? null
          : receiptImageBase64?.trim(),
      incurredAt: incurredAt,
      createdAt: createdAt,
      updatedAt: now,
    );

    if (existingIdx >= 0) {
      expenses[existingIdx] = expense;
    } else {
      expenses.add(expense);
    }

    _splitsByExpense[id] = [
      for (final split in splits)
        ExpenseSplit(
          id: expenseSplitId(id, split.memberId),
          expenseId: id,
          memberId: split.memberId,
          owedCents: split.owedCents,
          shareValue: split.shareValue,
        ),
    ];

    _markPendingLocalWrite();
    notifyListeners();
    return expense;
  }

  @override
  Future<void> deleteExpense(UuidValue expenseId) async {
    for (final list in _expensesByGroup.values) {
      list.removeWhere((e) => e.id == expenseId);
    }
    _splitsByExpense.remove(expenseId);
    _markPendingLocalWrite();
    notifyListeners();
  }

  @override
  Future<Settlement> recordSettlement({
    required UuidValue groupId,
    required UuidValue fromMemberId,
    required UuidValue toMemberId,
    required int amountCents,
    String? note,
    DateTime? settledAt,
  }) async {
    final settlement = Settlement(
      id: _uuid.v7obj(),
      groupId: groupId,
      fromMemberId: fromMemberId,
      toMemberId: toMemberId,
      amountCents: amountCents,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      settledAt: settledAt ?? DateTime.now(),
    );
    _settlementsByGroup.putIfAbsent(groupId, () => []).add(settlement);
    _markPendingLocalWrite();
    notifyListeners();
    return settlement;
  }

  @override
  Future<void> triggerSync() async {
    if (_syncState == SyncConnectionState.syncing) return;
    _syncState = SyncConnectionState.syncing;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 650));

    _pendingOpsCount = 0;
    _syncState = SyncConnectionState.synced;
    _lastSyncedAt = DateTime.now();
    notifyListeners();
  }

  void _markPendingLocalWrite() {
    _pendingOpsCount++;
    if (_syncState == SyncConnectionState.synced) {
      _syncState = SyncConnectionState.offline;
    }
  }

  void _seedDemoData() {
    final now = DateTime.now();

    // ─── Group 1: Goa Trip 2026 ─────────────────────────────────────────────
    final goaId = _uuid.v7obj();
    _groups.add(
      ExpenseGroup(
        id: goaId,
        name: 'Goa Trip 2026',
        currencyCode: 'INR',
        iconName: 'beach',
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
    );
    final you = GroupMember(
      id: _uuid.v7obj(),
      groupId: goaId,
      displayName: 'You',
      email: 'you@splitpod.dev',
      avatarColorHex: '#00FF66',
    );
    final aarav = GroupMember(
      id: _uuid.v7obj(),
      groupId: goaId,
      displayName: 'Aarav',
      email: 'aarav@splitpod.dev',
      avatarColorHex: '#38BDF8',
    );
    final meera = GroupMember(
      id: _uuid.v7obj(),
      groupId: goaId,
      displayName: 'Meera',
      email: 'meera@splitpod.dev',
      avatarColorHex: '#A78BFA',
    );
    final rohan = GroupMember(
      id: _uuid.v7obj(),
      groupId: goaId,
      displayName: 'Rohan',
      email: 'rohan@splitpod.dev',
      avatarColorHex: '#FFB020',
    );
    _membersByGroup[goaId] = [you, aarav, meera, rohan];

    final goaMemberIds = [you.id!, aarav.id!, meera.id!, rohan.id!];

    void addSeedExpense({
      required UuidValue groupId,
      required UuidValue payerId,
      required String title,
      required int amountCents,
      required String category,
      required SplitMode splitMode,
      required Map<UuidValue, int> owedByMember,
      Map<UuidValue, double>? shareValues,
      String? receiptNote,
      required DateTime when,
    }) {
      final expId = _uuid.v7obj();
      _expensesByGroup
          .putIfAbsent(groupId, () => [])
          .add(
            Expense(
              id: expId,
              groupId: groupId,
              paidByMemberId: payerId,
              title: title,
              amountCents: amountCents,
              category: category,
              splitType: splitMode.storageKey,
              receiptNote: receiptNote,
              incurredAt: when,
              createdAt: when,
              updatedAt: when,
            ),
          );
      _splitsByExpense[expId] = [
        for (final entry in owedByMember.entries)
          ExpenseSplit(
            id: expenseSplitId(expId, entry.key),
            expenseId: expId,
            memberId: entry.key,
            owedCents: entry.value,
            shareValue: shareValues?[entry.key],
          ),
      ];
    }

    addSeedExpense(
      groupId: goaId,
      payerId: you.id!,
      title: 'Sea Breeze Villa (3 nights)',
      amountCents: 2400000,
      category: 'stay',
      splitMode: SplitMode.equal,
      owedByMember: DebtSimplifier.allocateEqual(2400000, goaMemberIds),
      receiptNote:
          'Booking Ref #SB-8821\n• Villa Base Rate: ₹21,600.00\n• GST (11.1%): ₹2,400.00\nCheck-in 2PM / Check-out 11AM',
      when: now.subtract(const Duration(days: 3, hours: 4)),
    );
    addSeedExpense(
      groupId: goaId,
      payerId: aarav.id!,
      title: 'Thalassa Sunset Dinner',
      amountCents: 684000,
      category: 'food',
      splitMode: SplitMode.percentage,
      owedByMember: DebtSimplifier.allocatePercentages(684000, {
        you.id!: 25,
        aarav.id!: 30,
        meera.id!: 20,
        rohan.id!: 25,
      }),
      shareValues: {
        you.id!: 25,
        aarav.id!: 30,
        meera.id!: 20,
        rohan.id!: 25,
      },
      receiptNote:
          '• Mezze Platter x2: ₹1,840\n• Wood-fired Pizzas x2: ₹1,620\n• Drinks & Mocktails: ₹2,780\n• Service Charge: ₹600',
      when: now.subtract(const Duration(days: 2, hours: 2)),
    );
    addSeedExpense(
      groupId: goaId,
      payerId: meera.id!,
      title: 'Scooter Rentals & Fuel',
      amountCents: 360000,
      category: 'transport',
      splitMode: SplitMode.equal,
      owedByMember: DebtSimplifier.allocateEqual(360000, goaMemberIds),
      when: now.subtract(const Duration(days: 1, hours: 6)),
    );
    addSeedExpense(
      groupId: goaId,
      payerId: rohan.id!,
      title: 'Beach Shack Brunch & Coffee',
      amountCents: 245000,
      category: 'food',
      splitMode: SplitMode.exact,
      owedByMember: {
        you.id!: 65000,
        aarav.id!: 70000,
        meera.id!: 50000,
        rohan.id!: 60000,
      },
      receiptNote: 'Artjuna Cafe receipt #204\nSaved offline at Anjuna Beach.',
      when: now.subtract(const Duration(hours: 5)),
    );

    _settlementsByGroup[goaId] = [
      Settlement(
        id: _uuid.v7obj(),
        groupId: goaId,
        fromMemberId: rohan.id!,
        toMemberId: you.id!,
        amountCents: 200000,
        note: 'UPI advance settlement',
        settledAt: now.subtract(const Duration(hours: 14)),
      ),
    ];

    // ─── Group 2: Indiranagar Flat ──────────────────────────────────────────
    final flatId = _uuid.v7obj();
    _groups.add(
      ExpenseGroup(
        id: flatId,
        name: 'Indiranagar Flat',
        currencyCode: 'INR',
        iconName: 'home',
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    );
    final fYou = GroupMember(
      id: _uuid.v7obj(),
      groupId: flatId,
      displayName: 'You',
      avatarColorHex: '#00FF66',
    );
    final kabir = GroupMember(
      id: _uuid.v7obj(),
      groupId: flatId,
      displayName: 'Kabir',
      avatarColorHex: '#2DD4BF',
    );
    final diya = GroupMember(
      id: _uuid.v7obj(),
      groupId: flatId,
      displayName: 'Diya',
      avatarColorHex: '#FB7185',
    );
    _membersByGroup[flatId] = [fYou, kabir, diya];

    addSeedExpense(
      groupId: flatId,
      payerId: kabir.id!,
      title: 'BESCOM Electricity & ACT Fiber',
      amountCents: 428000,
      category: 'utilities',
      splitMode: SplitMode.equal,
      owedByMember: DebtSimplifier.allocateEqual(
        428000,
        [fYou.id!, kabir.id!, diya.id!],
      ),
      receiptNote: '• BESCOM Bill: ₹2,980\n• ACT Fibernet 300Mbps: ₹1,300',
      when: now.subtract(const Duration(days: 2)),
    );
    addSeedExpense(
      groupId: flatId,
      payerId: diya.id!,
      title: 'Weekly Organic Groceries',
      amountCents: 315000,
      category: 'groceries',
      splitMode: SplitMode.equal,
      owedByMember: DebtSimplifier.allocateEqual(
        315000,
        [fYou.id!, kabir.id!, diya.id!],
      ),
      when: now.subtract(const Duration(days: 1)),
    );
    _settlementsByGroup[flatId] = [];

    // ─── Group 3: Coorg Weekend Trek ────────────────────────────────────────
    final trekId = _uuid.v7obj();
    _groups.add(
      ExpenseGroup(
        id: trekId,
        name: 'Coorg Weekend Trek',
        currencyCode: 'INR',
        iconName: 'terrain',
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
    );
    final tYou = GroupMember(
      id: _uuid.v7obj(),
      groupId: trekId,
      displayName: 'You',
      avatarColorHex: '#00FF66',
    );
    final vikram = GroupMember(
      id: _uuid.v7obj(),
      groupId: trekId,
      displayName: 'Vikram',
      avatarColorHex: '#F97316',
    );
    _membersByGroup[trekId] = [tYou, vikram];
    addSeedExpense(
      groupId: trekId,
      payerId: tYou.id!,
      title: 'Homestay & Coffee Estate Tour',
      amountCents: 740000,
      category: 'stay',
      splitMode: SplitMode.equal,
      owedByMember: DebtSimplifier.allocateEqual(740000, [
        tYou.id!,
        vikram.id!,
      ]),
      when: now.subtract(const Duration(days: 7)),
    );
    addSeedExpense(
      groupId: trekId,
      payerId: vikram.id!,
      title: 'SUV Rental & Toll',
      amountCents: 520000,
      category: 'transport',
      splitMode: SplitMode.equal,
      owedByMember: DebtSimplifier.allocateEqual(520000, [
        tYou.id!,
        vikram.id!,
      ]),
      when: now.subtract(const Duration(days: 6)),
    );
    _settlementsByGroup[trekId] = [];
  }
}
