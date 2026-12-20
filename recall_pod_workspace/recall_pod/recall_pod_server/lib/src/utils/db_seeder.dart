import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Seeds initial sample study data when the database is empty.
abstract final class DbSeeder {
  /// Inserts the default "Computer Science Fundamentals" deck with 5 sample
  /// flashcards if the `decks` table currently has no rows.
  static Future<void> seedIfEmpty(Session session) async {
    await session.db.transaction((transaction) async {
      final existingDeckCount = await Deck.db.count(
        session,
        transaction: transaction,
      );
      if (existingDeckCount > 0) {
        return;
      }

      final now = DateTime.now().toUtc();
      final deck = await Deck.db.insertRow(
        session,
        Deck(
          title: 'Computer Science Fundamentals',
          description:
              'Core algorithms, data structures, complexity bounds, and systems concepts.',
          createdAt: now,
        ),
        transaction: transaction,
      );

      final deckId = deck.id;
      if (deckId == null) {
        throw StateError('Inserted seed deck did not return an id.');
      }

      final cards = <Flashcard>[
        Flashcard(
          deckId: deckId,
          front:
              'What is the worst-case time complexity of Quicksort, and when does it occur?',
          back:
              'O(n²). It occurs when the pivot consistently partitions the array into '
              'extremely unbalanced subarrays (for example, already sorted input when '
              'choosing the first or last element as pivot).',
          nextReviewAt: now,
        ),
        Flashcard(
          deckId: deckId,
          front:
              'How does a Hash Table handle collisions using separate chaining vs. open addressing?',
          back:
              'Separate chaining stores a bucket (e.g., linked list or balanced tree) at each '
              'slot, whereas open addressing probes alternative slots within the array itself '
              '(linear, quadratic, or double hashing).',
          nextReviewAt: now,
        ),
        Flashcard(
          deckId: deckId,
          front:
              'What are the four Coffman conditions required for a deadlock to occur?',
          back:
              '1. Mutual exclusion\n'
              '2. Hold and wait\n'
              '3. No preemption\n'
              '4. Circular wait',
          nextReviewAt: now,
        ),
        Flashcard(
          deckId: deckId,
          front:
              'Explain the difference between a Process and a Thread in an operating system.',
          back:
              'A process has an isolated virtual address space and OS resources, while threads '
              'within the same process share heap memory and file descriptors but maintain '
              'separate registers and call stacks.',
          nextReviewAt: now,
        ),
        Flashcard(
          deckId: deckId,
          front:
              'What guarantees does the CAP theorem state for a distributed data store?',
          back:
              'During a network partition (P), a distributed system can guarantee either '
              'linearizable Consistency (C) or full Availability (A), but not both simultaneously.',
          nextReviewAt: now,
        ),
      ];

      await Flashcard.db.insert(
        session,
        cards,
        transaction: transaction,
      );
    });
  }
}
