// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../theme/split_theme.dart';

/// Live synchronization status between the local SQLite database and Serverpod.
enum SyncConnectionState {
  offline,
  syncing,
  synced,
}

/// Split allocation mode supported by the Add/Edit Expense modal.
enum SplitMode {
  equal('equal', 'Equal'),
  exact('exact', 'Exact Amounts'),
  percentage('percentage', 'Percentages');

  const SplitMode(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static SplitMode fromStorage(String value) {
    return SplitMode.values.firstWhere(
      (mode) => mode.storageKey == value.toLowerCase(),
      orElse: () => SplitMode.equal,
    );
  }
}

/// Category metadata for expenses with icons and obsidian-tuned accents.
class ExpenseCategoryInfo {
  const ExpenseCategoryInfo({
    required this.key,
    required this.label,
    required this.icon,
    required this.accent,
  });

  final String key;
  final String label;
  final IconData icon;
  final Color accent;
}

const List<ExpenseCategoryInfo> kExpenseCategories = [
  ExpenseCategoryInfo(
    key: 'food',
    label: 'Food & Dining',
    icon: Icons.restaurant_rounded,
    accent: Color(0xFFFFB020),
  ),
  ExpenseCategoryInfo(
    key: 'groceries',
    label: 'Groceries',
    icon: Icons.shopping_basket_rounded,
    accent: Color(0xFF00FF66),
  ),
  ExpenseCategoryInfo(
    key: 'stay',
    label: 'Stay & Rent',
    icon: Icons.home_work_rounded,
    accent: Color(0xFF38BDF8),
  ),
  ExpenseCategoryInfo(
    key: 'transport',
    label: 'Transport',
    icon: Icons.directions_car_rounded,
    accent: Color(0xFFA78BFA),
  ),
  ExpenseCategoryInfo(
    key: 'utilities',
    label: 'Utilities',
    icon: Icons.bolt_rounded,
    accent: Color(0xFF2DD4BF),
  ),
  ExpenseCategoryInfo(
    key: 'entertainment',
    label: 'Entertainment',
    icon: Icons.confirmation_number_rounded,
    accent: Color(0xFFFB7185),
  ),
  ExpenseCategoryInfo(
    key: 'shopping',
    label: 'Shopping',
    icon: Icons.shopping_bag_rounded,
    accent: Color(0xFFF97316),
  ),
  ExpenseCategoryInfo(
    key: 'other',
    label: 'General',
    icon: Icons.receipt_long_rounded,
    accent: Color(0xFF98A4BC),
  ),
];

ExpenseCategoryInfo categoryInfoFor(String key) {
  final normalized = key.trim().toLowerCase();
  return kExpenseCategories.firstWhere(
    (c) => c.key == normalized,
    orElse: () => kExpenseCategories.last,
  );
}

/// Icon catalog for expense groups.
IconData groupIconFor(String? iconName) {
  return switch (iconName) {
    'flight' => Icons.flight_takeoff_rounded,
    'home' => Icons.home_rounded,
    'beach' => Icons.beach_access_rounded,
    'terrain' => Icons.terrain_rounded,
    'restaurant' => Icons.restaurant_menu_rounded,
    'work' => Icons.work_rounded,
    'celebration' => Icons.celebration_rounded,
    _ => Icons.groups_2_rounded,
  };
}

const List<({String key, IconData icon, String label})> kGroupIconOptions = [
  (key: 'beach', icon: Icons.beach_access_rounded, label: 'Trip'),
  (key: 'home', icon: Icons.home_rounded, label: 'Flat'),
  (key: 'flight', icon: Icons.flight_takeoff_rounded, label: 'Flight'),
  (key: 'terrain', icon: Icons.terrain_rounded, label: 'Trek'),
  (key: 'restaurant', icon: Icons.restaurant_menu_rounded, label: 'Dining'),
  (key: 'celebration', icon: Icons.celebration_rounded, label: 'Event'),
  (key: 'work', icon: Icons.work_rounded, label: 'Office'),
];

const List<String> kSupportedCurrencies = ['INR', 'USD', 'EUR', 'GBP'];

/// A single directed transfer produced by the Min-Cash-Flow algorithm.
@immutable
class SimplifiedDebt {
  const SimplifiedDebt({
    required this.fromMemberId,
    required this.toMemberId,
    required this.amountCents,
  });

  final UuidValue fromMemberId;
  final UuidValue toMemberId;
  final int amountCents;
}

/// Aggregated balance standing for a single group.
@immutable
class GroupBalanceSummary {
  const GroupBalanceSummary({
    required this.memberBalances,
    required this.simplifiedDebts,
    required this.totalSpentCents,
    required this.activeMemberNetCents,
  });

  /// Net signed cents per member (`> 0` = creditor/owed, `< 0` = debtor/owes).
  final Map<UuidValue, int> memberBalances;

  /// Minimum set of transfers that settles the entire group.
  final List<SimplifiedDebt> simplifiedDebts;

  /// Total volume of logged expenses in this group (excluding settlements).
  final int totalSpentCents;

  /// Net standing of the current user inside this group.
  final int activeMemberNetCents;
}

/// Overall net standing across every group visible to the user.
@immutable
class OverallBalanceSummary {
  const OverallBalanceSummary({
    required this.totalOwedToYouCents,
    required this.totalYouOweCents,
  });

  final int totalOwedToYouCents;
  final int totalYouOweCents;

  int get netCents => totalOwedToYouCents - totalYouOweCents;
}

/// Input payload for one member's share when creating or updating an expense.
@immutable
class SplitDraftInput {
  const SplitDraftInput({
    required this.memberId,
    required this.owedCents,
    this.shareValue,
  });

  final UuidValue memberId;
  final int owedCents;
  final double? shareValue;
}

/// Chronological feed entry wrapping either an [Expense] or a [Settlement].
sealed class FeedEntry {
  const FeedEntry();

  DateTime get timestamp;
}

class ExpenseFeedEntry extends FeedEntry {
  const ExpenseFeedEntry({
    required this.expense,
    required this.splits,
  });

  final Expense expense;
  final List<ExpenseSplit> splits;

  @override
  DateTime get timestamp => expense.incurredAt;
}

class SettlementFeedEntry extends FeedEntry {
  const SettlementFeedEntry(this.settlement);

  final Settlement settlement;

  @override
  DateTime get timestamp => settlement.settledAt;
}

/// Derives a deterministic UUIDv5 join-row id for `(expenseId, memberId)` in
/// accordance with Serverpod 4.2 CRDT offline-sync modeling rules.
UuidValue expenseSplitId(UuidValue expenseId, UuidValue memberId) {
  return const Uuid().v5obj(expenseId.uuid, 'member:${memberId.uuid}');
}

/// Parses a `#RRGGBB` or `RRGGBB` string into a [Color], falling back cleanly.
Color parseHexColor(String? hex, {Color fallback = SplitColors.emerald}) {
  if (hex == null || hex.trim().isEmpty) return fallback;
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    if (parsed != null) return Color(parsed);
  } else if (cleaned.length == 8) {
    final parsed = int.tryParse(cleaned, radix: 16);
    if (parsed != null) return Color(parsed);
  }
  return fallback;
}

/// Converts a [Color] to `#RRGGBB` hex string.
String colorToHex(Color color) {
  final value = color.toARGB32() & 0xFFFFFF;
  return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// Concise human-friendly date label for the expense feed and headers.
String formatShortDate(DateTime date) {
  final local = date.toLocal();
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
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(local.year, local.month, local.day);
  final diff = today.difference(target).inDays;

  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (local.year == now.year) {
    return '${months[local.month - 1]} ${local.day}';
  }
  return '${months[local.month - 1]} ${local.day}, ${local.year}';
}

/// Builds 1–2 uppercase initials from a display name.
String initialsFor(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  final list = parts.toList();
  if (list.isEmpty) return '?';
  if (list.length == 1) {
    final word = list.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${list.first[0]}${list.last[0]}'.toUpperCase();
}
