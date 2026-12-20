import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/sm2_service.dart';
import '../services/streak_service.dart';

/// Endpoint handling spaced-repetition study sessions, reviews, and analytics.
class StudyEndpoint extends Endpoint {
  /// Returns all flashcards in [deckId] due at or before now, ordered by
  /// oldest due timestamp first.
  Future<List<Flashcard>> getDueCards(Session session, int deckId) async {
    final deck = await Deck.db.findById(session, deckId);
    if (deck == null) {
      throw RecallException(message: 'Deck $deckId was not found.');
    }

    final now = DateTime.now().toUtc();
    return Flashcard.db.find(
      session,
      where: (t) => t.deckId.equals(deckId) & (t.nextReviewAt <= now),
      orderByList: (t) => [t.nextReviewAt.asc(), t.id.asc()],
    );
  }

  /// Submits an SM-2 review rating ([quality] in `0..5`) for [flashcardId],
  /// persists the updated schedule, records a [ReviewLog], and updates
  /// [UserStreak].
  Future<ReviewResult> submitReview(
    Session session,
    int flashcardId,
    int quality,
  ) async {
    if (quality < 0 || quality > 5) {
      throw RecallException(
        message: 'Quality rating must be between 0 and 5.',
      );
    }

    final now = DateTime.now().toUtc();

    return session.db.transaction((transaction) async {
      final card = await Flashcard.db.findById(
        session,
        flashcardId,
        transaction: transaction,
      );
      if (card == null) {
        throw RecallException(
          message: 'Flashcard $flashcardId was not found.',
        );
      }

      final sm2 = Sm2Service.calculate(
        easeFactor: card.easeFactor,
        intervalDays: card.intervalDays,
        repetitions: card.repetitions,
        quality: quality,
        now: now,
      );

      final updatedCard = await Flashcard.db.updateRow(
        session,
        card.copyWith(
          easeFactor: sm2.easeFactor,
          intervalDays: sm2.intervalDays,
          repetitions: sm2.repetitions,
          nextReviewAt: sm2.nextReviewAt,
        ),
        transaction: transaction,
      );

      await ReviewLog.db.insertRow(
        session,
        ReviewLog(
          flashcardId: flashcardId,
          quality: quality,
          reviewedAt: now,
        ),
        transaction: transaction,
      );

      final existingStreak = await UserStreak.db.findFirstRow(
        session,
        orderBy: (t) => t.id.asc(),
        transaction: transaction,
      );

      final nextStreakState = StreakService.applyReview(existingStreak, now);
      final UserStreak savedStreak;
      if (existingStreak == null) {
        savedStreak = await UserStreak.db.insertRow(
          session,
          nextStreakState,
          transaction: transaction,
        );
      } else {
        savedStreak = await UserStreak.db.updateRow(
          session,
          nextStreakState,
          transaction: transaction,
        );
      }

      return ReviewResult(
        flashcard: updatedCard,
        streak: savedStreak,
      );
    });
  }

  /// Returns current [UserStreak] statistics and a 7-day UTC daily review count
  /// map keyed by `YYYY-MM-DD`.
  Future<StudyAnalytics> getAnalytics(Session session) async {
    final now = DateTime.now().toUtc();
    final today = StreakService.toUtcDate(now);
    final windowStart = today.subtract(const Duration(days: 6));

    final existingStreak = await UserStreak.db.findFirstRow(
      session,
      orderBy: (t) => t.id.asc(),
    );

    final streak =
        existingStreak ??
        UserStreak(
          currentStreak: 0,
          longestStreak: 0,
          lastStudyDate: null,
          totalReviews: 0,
        );

    final dailyReviewCounts = <String, int>{};
    for (var offset = 0; offset < 7; offset++) {
      final date = windowStart.add(Duration(days: offset));
      dailyReviewCounts[StreakService.formatDateKey(date)] = 0;
    }

    final logs = await ReviewLog.db.find(
      session,
      where: (t) => t.reviewedAt >= windowStart,
    );

    for (final log in logs) {
      final key = StreakService.formatDateKey(log.reviewedAt);
      if (dailyReviewCounts.containsKey(key)) {
        dailyReviewCounts[key] = dailyReviewCounts[key]! + 1;
      }
    }

    return StudyAnalytics(
      streak: streak,
      dailyReviewCounts: dailyReviewCounts,
    );
  }
}
