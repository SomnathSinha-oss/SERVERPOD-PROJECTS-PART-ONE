import 'dart:convert';

import 'package:recall_pod_server/src/generated/protocol.dart';
import 'package:recall_pod_server/src/utils/db_seeder.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Given DeckEndpoint and DbSeeder',
    (sessionBuilder, endpoints) {
      late var session = sessionBuilder.build();

      tearDown(() async {
        session = sessionBuilder.build();
        await ReviewLog.db.deleteWhere(session, where: (t) => t.id > 0);
        await Flashcard.db.deleteWhere(session, where: (t) => t.id > 0);
        await Deck.db.deleteWhere(session, where: (t) => t.id > 0);
      });

      test(
        'when DbSeeder runs on empty DB then seeds 1 deck and 5 cards',
        () async {
          await DbSeeder.seedIfEmpty(session);
          await DbSeeder.seedIfEmpty(session); // Verify idempotency.

          final summaries = await endpoints.deck.getDecksWithDueCounts(
            sessionBuilder,
          );
          expect(summaries, hasLength(1));
          expect(summaries.first.deck.title, 'Computer Science Fundamentals');
          expect(summaries.first.totalCards, 5);
          expect(summaries.first.dueCards, 5);
        },
      );

      test(
        'when performing full Deck and Flashcard CRUD then persists and cascades',
        () async {
          final createdDeck = await endpoints.deck.createDeck(
            sessionBuilder,
            '  Algorithms  ',
            '  Sorting & Graphs  ',
          );
          expect(createdDeck.title, 'Algorithms');
          expect(createdDeck.description, 'Sorting & Graphs');

          final updatedDeck = await endpoints.deck.updateDeck(
            sessionBuilder,
            createdDeck.id!,
            'Algorithms v2',
            null,
          );
          expect(updatedDeck.title, 'Algorithms v2');
          expect(updatedDeck.description, isNull);

          final card = await endpoints.deck.createFlashcard(
            sessionBuilder,
            createdDeck.id!,
            'BFS time complexity?',
            'O(V + E)',
          );
          expect(card.deckId, createdDeck.id);
          expect(card.easeFactor, 2.5);

          final updatedCard = await endpoints.deck.updateFlashcard(
            sessionBuilder,
            card.id!,
            'BFS complexity?',
            'O(V + E) with adjacency list',
          );
          expect(updatedCard.front, 'BFS complexity?');

          final cards = await endpoints.deck.getFlashcards(
            sessionBuilder,
            createdDeck.id!,
          );
          expect(cards, hasLength(1));

          await endpoints.deck.deleteFlashcard(sessionBuilder, card.id!);
          expect(
            await endpoints.deck.getFlashcards(sessionBuilder, createdDeck.id!),
            isEmpty,
          );

          await endpoints.deck.deleteDeck(sessionBuilder, createdDeck.id!);
          expect(await endpoints.deck.getDecks(sessionBuilder), isEmpty);
        },
      );

      test(
        'when exporting and importing JSON then round-trips deck atomically',
        () async {
          final deck = await endpoints.deck.createDeck(
            sessionBuilder,
            'Distributed Systems',
            'Consensus & Replication',
          );
          await endpoints.deck.createFlashcard(
            sessionBuilder,
            deck.id!,
            'What does Raft elect?',
            'A single leader per term.',
          );
          await endpoints.deck.createFlashcard(
            sessionBuilder,
            deck.id!,
            'What is Paxos?',
            'A fault-tolerant consensus protocol.',
          );

          final exported = await endpoints.deck.exportDeckToJson(
            sessionBuilder,
            deck.id!,
          );
          final decoded = jsonDecode(exported) as Map<String, dynamic>;
          expect(decoded['version'], 1);
          expect((decoded['cards'] as List), hasLength(2));

          final importedDeck = await endpoints.deck.importDeckFromJson(
            sessionBuilder,
            exported,
          );
          expect(importedDeck.id, isNot(deck.id));
          expect(importedDeck.title, 'Distributed Systems');

          final importedCards = await endpoints.deck.getFlashcards(
            sessionBuilder,
            importedDeck.id!,
          );
          expect(importedCards, hasLength(2));
        },
      );

      test(
        'when importing malformed or incomplete JSON then rejects cleanly without writes',
        () async {
          await expectLater(
            endpoints.deck.importDeckFromJson(
              sessionBuilder,
              '{not valid json',
            ),
            throwsA(isA<RecallException>()),
          );

          await expectLater(
            endpoints.deck.importDeckFromJson(
              sessionBuilder,
              jsonEncode({
                'deck': {'title': 'Missing Cards'},
              }),
            ),
            throwsA(isA<RecallException>()),
          );

          final invalidPayload = jsonEncode({
            'deck': {'title': 'Valid Title'},
            'cards': [
              {'front': 'Q1', 'back': 'A1'},
              {'front': '', 'back': 'Missing front'},
            ],
          });

          await expectLater(
            endpoints.deck.importDeckFromJson(sessionBuilder, invalidPayload),
            throwsA(isA<RecallException>()),
          );

          expect(await endpoints.deck.getDecks(sessionBuilder), isEmpty);
          expect(
            await Flashcard.db.count(session),
            0,
          );
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
