import 'package:split_pod_client/split_pod_client.dart';

import '../models/split_types.dart';
import '../theme/split_theme.dart';
import 'csv_downloader_stub.dart'
    if (dart.library.js_interop) 'csv_downloader_web.dart';

/// Builds a RFC-4180 compliant CSV summary containing the group's expenses,
/// settlements, Min-Cash-Flow simplified transfers, and member net balances.
String buildGroupCsvSummary({
  required ExpenseGroup group,
  required List<GroupMember> members,
  required List<Expense> expenses,
  required List<Settlement> settlements,
  required GroupBalanceSummary summary,
}) {
  final membersById = <UuidValue, GroupMember>{
    for (final m in members)
      if (m.id != null) m.id!: m,
  };
  final currency = group.currencyCode;
  final buffer = StringBuffer();

  void writeRow(List<Object?> cells) {
    buffer.writeln(cells.map((c) => _escapeCsv(c?.toString() ?? '')).join(','));
  }

  writeRow(['SplitPod Summary Export', group.name]);
  writeRow(['Currency', currency]);
  writeRow([
    'Total Spent',
    formatCurrencyCents(summary.totalSpentCents, currencyCode: currency),
  ]);
  writeRow(['Exported At', DateTime.now().toUtc().toIso8601String()]);
  buffer.writeln();

  // Expenses
  writeRow(['EXPENSES']);
  writeRow([
    'Date (UTC)',
    'Title',
    'Category',
    'Paid By',
    'Split Mode',
    'Amount (Minor Units)',
    'Amount Formatted',
    'Receipt Note',
    'Has Receipt Image',
  ]);
  for (final e in expenses) {
    writeRow([
      e.incurredAt.toUtc().toIso8601String(),
      e.title,
      e.category,
      membersById[e.paidByMemberId]?.displayName ?? 'Unknown',
      e.splitType,
      e.amountCents,
      formatCurrencyCents(e.amountCents, currencyCode: currency),
      (e.receiptNote ?? '').replaceAll('\n', ' | '),
      e.receiptImageBase64?.isNotEmpty == true ? 'Yes' : 'No',
    ]);
  }
  buffer.writeln();

  // Settlements
  writeRow(['SETTLEMENTS']);
  writeRow([
    'Date (UTC)',
    'From',
    'To',
    'Amount (Minor Units)',
    'Amount Formatted',
    'Note',
  ]);
  for (final s in settlements) {
    writeRow([
      s.settledAt.toUtc().toIso8601String(),
      membersById[s.fromMemberId]?.displayName ?? 'Unknown',
      membersById[s.toMemberId]?.displayName ?? 'Unknown',
      s.amountCents,
      formatCurrencyCents(s.amountCents, currencyCode: currency),
      s.note ?? '',
    ]);
  }
  buffer.writeln();

  // Simplified Debts
  writeRow(['SIMPLIFIED DEBTS (MIN-CASH-FLOW)']);
  writeRow(['From', 'To', 'Amount (Minor Units)', 'Amount Formatted']);
  if (summary.simplifiedDebts.isEmpty) {
    writeRow([
      'All Settled Up!',
      '',
      0,
      formatCurrencyCents(0, currencyCode: currency),
    ]);
  } else {
    for (final d in summary.simplifiedDebts) {
      writeRow([
        membersById[d.fromMemberId]?.displayName ?? 'Unknown',
        membersById[d.toMemberId]?.displayName ?? 'Unknown',
        d.amountCents,
        formatCurrencyCents(d.amountCents, currencyCode: currency),
      ]);
    }
  }
  buffer.writeln();

  // Member Net Balances
  writeRow(['MEMBER NET BALANCES']);
  writeRow(['Member', 'Net (Minor Units)', 'Net Formatted', 'Status']);
  for (final m in members) {
    final balance = m.id == null ? 0 : (summary.memberBalances[m.id!] ?? 0);
    final status = balance > 0
        ? 'Owed'
        : balance < 0
        ? 'Owes'
        : 'Settled';
    writeRow([
      m.displayName,
      balance,
      formatCurrencyCents(balance, currencyCode: currency, showSign: true),
      status,
    ]);
  }

  return buffer.toString();
}

/// Sanitizes a group name into a safe CSV filename.
String csvFilenameForGroup(ExpenseGroup group) {
  final slug = group.name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return 'splitpod-${slug.isEmpty ? 'group' : slug}-summary.csv';
}

/// Triggers a browser download of the CSV summary on Flutter Web.
/// Returns `true` when a download was initiated.
bool exportGroupCsvSummary({
  required ExpenseGroup group,
  required List<GroupMember> members,
  required List<Expense> expenses,
  required List<Settlement> settlements,
  required GroupBalanceSummary summary,
}) {
  final csv = buildGroupCsvSummary(
    group: group,
    members: members,
    expenses: expenses,
    settlements: settlements,
    summary: summary,
  );
  return triggerCsvDownload(
    filename: csvFilenameForGroup(group),
    content: csv,
  );
}

String _escapeCsv(String value) {
  final needsQuotes =
      value.contains(',') || value.contains('"') || value.contains('\n');
  if (!needsQuotes) return value;
  return '"${value.replaceAll('"', '""')}"';
}
