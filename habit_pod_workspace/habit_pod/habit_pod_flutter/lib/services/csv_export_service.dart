import '../controllers/habit_controller.dart';
import 'csv_export_stub.dart'
    if (dart.library.js_interop) 'csv_export_web.dart';

/// Builds and downloads Excel-friendly UTF-8 BOM CSV exports of HabitPod
/// habits, streaks, and check-in history logs.
abstract final class CsvExportService {
  /// UTF-8 Byte Order Mark so Windows Excel detects Unicode encoding cleanly.
  static const String utf8Bom = '\uFEFF';

  /// RFC-4180 CSV field escaping.
  static String escapeField(String value) {
    final needsQuotes =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  /// Generates a complete UTF-8 BOM CSV string containing habit summary rows
  /// (with current/longest streak and 30-day completion rate) followed by
  /// detailed check-in log rows.
  static String buildCsv(HabitController controller) {
    final buffer = StringBuffer(utf8Bom);
    buffer.writeln(
      'record_type,habit_id,habit_title,category,schedule,target_per_period,'
      'is_archived,current_streak,longest_streak,completion_rate_30d_pct,'
      'total_check_ins,date_key,completed_count,is_frozen,note',
    );

    final habits = controller.allHabits.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    for (final habit in habits) {
      final id = habit.id;
      if (id == null) continue;
      final stats = controller.analyticsFor(habit);
      final ratePct = (stats.completionRate30d * 100).round();

      buffer.writeln(
        <String>[
          'habit_summary',
          id.uuid,
          habit.title,
          habit.category,
          CalendarDateKey.scheduleBadge(habit),
          '${habit.targetPerPeriod}',
          '${habit.isArchived}',
          '${stats.currentStreak}',
          '${stats.longestStreak}',
          '$ratePct',
          '${stats.totalCheckIns}',
          '',
          '',
          '',
          habit.description ?? '',
        ].map(escapeField).join(','),
      );

      final logs = controller.allCheckInsFor(id).toList()
        ..sort((a, b) => b.dateKey.compareTo(a.dateKey));

      for (final entry in logs) {
        buffer.writeln(
          <String>[
            'check_in',
            id.uuid,
            habit.title,
            habit.category,
            CalendarDateKey.scheduleBadge(habit),
            '${habit.targetPerPeriod}',
            '${habit.isArchived}',
            '${stats.currentStreak}',
            '${stats.longestStreak}',
            '$ratePct',
            '${stats.totalCheckIns}',
            entry.dateKey,
            '${entry.completedCount}',
            '${entry.isFrozen}',
            entry.note ?? '',
          ].map(escapeField).join(','),
        );
      }
    }

    return buffer.toString();
  }

  /// Triggers a browser download of `habitpod_export_YYYY-MM-DD.csv`.
  /// Returns `true` when dispatched via the web download API.
  static Future<bool> exportToDownload(HabitController controller) {
    final filename = 'habitpod_export_${controller.todayKey}.csv';
    return downloadCsvFile(
      filename: filename,
      content: buildCsv(controller),
    );
  }
}
