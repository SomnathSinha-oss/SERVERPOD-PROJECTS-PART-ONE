import 'package:recall_pod_server/src/generated/protocol.dart';
import 'package:recall_pod_server/src/services/streak_service.dart';
import 'package:test/test.dart';

void main() {
  group('Given StreakService', () {
    test('when first review is applied then initializes streak to 1', () {
      final now = DateTime.utc(2026, 12, 13, 9, 0);
      final updated = StreakService.applyReview(null, now);

      expect(updated.currentStreak, 1);
      expect(updated.longestStreak, 1);
      expect(updated.totalReviews, 1);
      expect(updated.lastStudyDate, now);
    });

    test('when reviewed again same UTC day then preserves currentStreak', () {
      final morning = DateTime.utc(2026, 12, 13, 8, 0);
      final evening = DateTime.utc(2026, 12, 13, 22, 30);
      final existing = UserStreak(
        currentStreak: 3,
        longestStreak: 5,
        lastStudyDate: morning,
        totalReviews: 12,
      );

      final updated = StreakService.applyReview(existing, evening);
      expect(updated.currentStreak, 3);
      expect(updated.longestStreak, 5);
      expect(updated.totalReviews, 13);
    });

    test('when reviewed on consecutive UTC day then increments streak', () {
      final yesterday = DateTime.utc(2026, 12, 12, 23, 50);
      final today = DateTime.utc(2026, 12, 13, 0, 10);
      final existing = UserStreak(
        currentStreak: 5,
        longestStreak: 5,
        lastStudyDate: yesterday,
        totalReviews: 20,
      );

      final updated = StreakService.applyReview(existing, today);
      expect(updated.currentStreak, 6);
      expect(updated.longestStreak, 6);
      expect(updated.totalReviews, 21);
    });

    test('when gap exceeds 1 UTC day then resets currentStreak to 1', () {
      final twoDaysAgo = DateTime.utc(2026, 12, 11, 18, 0);
      final today = DateTime.utc(2026, 12, 13, 10, 0);
      final existing = UserStreak(
        currentStreak: 7,
        longestStreak: 7,
        lastStudyDate: twoDaysAgo,
        totalReviews: 30,
      );

      final updated = StreakService.applyReview(existing, today);
      expect(updated.currentStreak, 1);
      expect(updated.longestStreak, 7);
      expect(updated.totalReviews, 31);
    });

    test(
      'when checking expiration then expires only if gap > 1 calendar day',
      () {
        final today = DateTime.utc(2026, 12, 13, 12, 0);

        expect(
          StreakService.isStreakExpired(
            UserStreak(
              currentStreak: 4,
              longestStreak: 4,
              lastStudyDate: DateTime.utc(2026, 12, 12, 20, 0),
              totalReviews: 10,
            ),
            today,
          ),
          isFalse,
        );

        expect(
          StreakService.isStreakExpired(
            UserStreak(
              currentStreak: 4,
              longestStreak: 4,
              lastStudyDate: DateTime.utc(2026, 12, 11, 20, 0),
              totalReviews: 10,
            ),
            today,
          ),
          isTrue,
        );
      },
    );
  });
}
