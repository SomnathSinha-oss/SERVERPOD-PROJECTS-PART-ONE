import 'dart:math' as math;

import '../generated/protocol.dart';

/// Pure domain helper for UTC calendar-day study streak calculations.
abstract final class StreakService {
  /// Returns the UTC midnight date for [dateTime].
  static DateTime toUtcDate(DateTime dateTime) {
    final utc = dateTime.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  /// Formats [dateTime] as an ISO-8601 calendar key (`YYYY-MM-DD`) in UTC.
  static String formatDateKey(DateTime dateTime) {
    final utc = dateTime.toUtc();
    final month = utc.month.toString().padLeft(2, '0');
    final day = utc.day.toString().padLeft(2, '0');
    return '${utc.year}-$month-$day';
  }

  /// Returns an updated [UserStreak] after recording a single review at [now].
  static UserStreak applyReview(UserStreak? existing, DateTime now) {
    final nowUtc = now.toUtc();
    final today = toUtcDate(nowUtc);

    if (existing == null) {
      return UserStreak(
        currentStreak: 1,
        longestStreak: 1,
        lastStudyDate: nowUtc,
        totalReviews: 1,
      );
    }

    final int nextCurrentStreak;
    final lastStudyDate = existing.lastStudyDate;

    if (lastStudyDate == null) {
      nextCurrentStreak = 1;
    } else {
      final lastDate = toUtcDate(lastStudyDate);
      final dayDiff = today.difference(lastDate).inDays;

      if (dayDiff == 0) {
        // Already studied today; preserve streak (at least 1 if previously 0).
        nextCurrentStreak = math.max(1, existing.currentStreak);
      } else if (dayDiff == 1) {
        // Consecutive day following yesterday's study session.
        nextCurrentStreak = existing.currentStreak + 1;
      } else if (dayDiff > 1) {
        // Missed at least one full calendar day; restart streak at 1.
        nextCurrentStreak = 1;
      } else {
        nextCurrentStreak = existing.currentStreak;
      }
    }

    return existing.copyWith(
      currentStreak: nextCurrentStreak,
      longestStreak: math.max(existing.longestStreak, nextCurrentStreak),
      lastStudyDate: nowUtc,
      totalReviews: existing.totalReviews + 1,
    );
  }

  /// Returns `true` when [streak] has an active streak whose `lastStudyDate`
  /// is older than 1 calendar day relative to [now].
  static bool isStreakExpired(UserStreak streak, DateTime now) {
    final lastStudyDate = streak.lastStudyDate;
    if (lastStudyDate == null || streak.currentStreak == 0) {
      return false;
    }

    final today = toUtcDate(now);
    final lastDate = toUtcDate(lastStudyDate);
    return today.difference(lastDate).inDays > 1;
  }
}
