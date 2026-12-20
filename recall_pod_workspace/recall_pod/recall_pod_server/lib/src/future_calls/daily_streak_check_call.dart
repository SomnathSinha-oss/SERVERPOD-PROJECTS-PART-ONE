import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/streak_service.dart';

/// Recurring Serverpod [FutureCall] that expires stale study streaks every 24 hours.
class DailyStreakCheckCall extends FutureCall {
  /// Stable identifier used to deduplicate the scheduled daily streak job.
  static const String jobIdentifier = 'recall_pod_daily_streak_check';

  /// Interval between consecutive streak expiration checks.
  static const Duration checkInterval = Duration(hours: 24);

  /// Evaluates whether [UserStreak.lastStudyDate] is older than 1 calendar day
  /// (UTC), resets `currentStreak` to `0` if expired, and re-schedules itself
  /// for 24 hours later.
  Future<void> checkDailyStreak(Session session) async {
    final now = DateTime.now().toUtc();

    final streak = await UserStreak.db.findFirstRow(
      session,
      orderBy: (t) => t.id.asc(),
    );

    if (streak != null && StreakService.isStreakExpired(streak, now)) {
      await UserStreak.db.updateRow(
        session,
        streak.copyWith(currentStreak: 0),
      );
      session.log(
        'Reset expired study streak (lastStudyDate=${streak.lastStudyDate}).',
        level: LogLevel.info,
      );
    }

    await scheduleDailyStreakCheck(session.serverpod);
  }
}

/// Cancels any pending daily streak check and schedules the next run in 24h.
Future<void> scheduleDailyStreakCheck(Serverpod serverpod) async {
  final futureCalls = serverpod.endpoints.futureCalls;
  if (futureCalls == null || !serverpod.config.futureCall.enabled) {
    return;
  }

  await futureCalls.cancel(DailyStreakCheckCall.jobIdentifier);
  final ref = futureCalls.callWithDelay(
    DailyStreakCheckCall.checkInterval,
    identifier: DailyStreakCheckCall.jobIdentifier,
  );
  await (ref as dynamic).dailyStreakCheckCall.checkDailyStreak();
}
