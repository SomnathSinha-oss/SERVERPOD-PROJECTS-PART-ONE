import 'package:recall_pod_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Given StudyEndpoint and DailyStreakCheckCall',
    (sessionBuilder, endpoints) {
      late var session = sessionBuilder.build();

      tearDown(() async {
        session = sessionBuilder.build();
        await UserStreak.db.deleteWhere(session, where: (t) => t.id > 0);
        await ReviewLog.db.deleteWhere(session, where: (t) => t.id > 0);
        await Flashcard.db.deleteWhere(session, where: (t) => t.id > 0);
        await Deck.db.deleteWhere(session, where: (t) => t.id > 0);
      });

      test(
        'when fetching due cards then returns only due cards oldest first',
        () async {
          final deck = await endpoints.deck.createDeck(
            sessionBuilder,
            'OS Internals',
            null,
          );
          final now = DateTime.now().toUtc();
          final olderDue = await Flashcard.db.insertRow(
            session,
            Flashcard(
              deckId: deck.id!,
              front: 'Oldest due',
              back: 'Answer 1',
              nextReviewAt: now.subtract(const Duration(hours: 4)),
            ),
          );
          final newerDue = await Flashcard.db.insertRow(
            session,
            Flashcard(
              deckId: deck.id!,
              front: 'Newer due',
              back: 'Answer 2',
              nextReviewAt: now.subtract(const Duration(minutes: 10)),
            ),
          );
          await Flashcard.db.insertRow(
            session,
            Flashcard(
              deckId: deck.id!,
              front: 'Future card',
              back: 'Answer 3',
              nextReviewAt: now.add(const Duration(days: 2)),
            ),
          );

          final dueCards = await endpoints.study.getDueCards(
            sessionBuilder,
            deck.id!,
          );
          expect(dueCards.map((c) => c.id).toList(), [
            olderDue.id,
            newerDue.id,
          ]);
        },
      );

      test(
        'when submitting reviews then updates SM-2 schedule, logs, streak, and analytics',
        () async {
          final deck = await endpoints.deck.createDeck(
            sessionBuilder,
            'Databases',
            null,
          );
          final card = await endpoints.deck.createFlashcard(
            sessionBuilder,
            deck.id!,
            'What is MVCC?',
            'Multi-Version Concurrency Control.',
          );

          // Seed yesterday's study streak to verify consecutive-day increment.
          final yesterday = DateTime.now().toUtc().subtract(
            const Duration(days: 1),
          );
          await UserStreak.db.insertRow(
            session,
            UserStreak(
              currentStreak: 2,
              longestStreak: 2,
              lastStudyDate: yesterday,
              totalReviews: 5,
            ),
          );

          final result = await endpoints.study.submitReview(
            sessionBuilder,
            card.id!,
            4,
          );

          expect(result.flashcard.repetitions, 1);
          expect(result.flashcard.intervalDays, 1);
          expect(result.streak.currentStreak, 3);
          expect(result.streak.longestStreak, 3);
          expect(result.streak.totalReviews, 6);

          final analytics = await endpoints.study.getAnalytics(sessionBuilder);
          expect(analytics.streak.currentStreak, 3);
          expect(analytics.streak.totalReviews, 6);
          expect(analytics.dailyReviewCounts, hasLength(7));
          expect(
            analytics.dailyReviewCounts.values.reduce((a, b) => a + b),
            1,
          );
        },
      );

      test(
        'when DailyStreakCheckCall runs with expired lastStudyDate then resets currentStreak to 0',
        () async {
          final twoDaysAgo = DateTime.now().toUtc().subtract(
            const Duration(days: 2),
          );
          await UserStreak.db.insertRow(
            session,
            UserStreak(
              currentStreak: 9,
              longestStreak: 9,
              lastStudyDate: twoDaysAgo,
              totalReviews: 40,
            ),
          );

          await endpoints.futureCalls.dailyStreakCheckCall.checkDailyStreak(
            sessionBuilder,
          );

          final analytics = await endpoints.study.getAnalytics(sessionBuilder);
          expect(analytics.streak.currentStreak, 0);
          expect(analytics.streak.longestStreak, 9);
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
