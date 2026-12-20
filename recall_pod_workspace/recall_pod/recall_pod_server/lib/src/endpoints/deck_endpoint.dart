import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint managing flashcard decks, cards, and JSON import/export.
class DeckEndpoint extends Endpoint {
  /// Returns all decks ordered by newest first.
  Future<List<Deck>> getDecks(Session session) async {
    return Deck.db.find(
      session,
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
  }

  /// Returns a single deck by [deckId], or throws [RecallException] if missing.
  Future<Deck> getDeck(Session session, int deckId) async {
    return _requireDeck(session, deckId);
  }

  /// Creates a new deck with a trimmed [title] and optional [description].
  Future<Deck> createDeck(
    Session session,
    String title,
    String? description,
  ) async {
    final cleanTitle = _requireNonEmpty(title, 'Deck title');
    final cleanDescription = _normalizeOptionalText(description);

    return Deck.db.insertRow(
      session,
      Deck(
        title: cleanTitle,
        description: cleanDescription,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Updates the [title] and [description] of an existing deck.
  Future<Deck> updateDeck(
    Session session,
    int deckId,
    String title,
    String? description,
  ) async {
    final existing = await _requireDeck(session, deckId);
    final cleanTitle = _requireNonEmpty(title, 'Deck title');
    final cleanDescription = _normalizeOptionalText(description);

    return Deck.db.updateRow(
      session,
      existing.copyWith(
        title: cleanTitle,
        description: cleanDescription,
      ),
    );
  }

  /// Deletes a deck and all cascading flashcards and review logs.
  Future<bool> deleteDeck(Session session, int deckId) async {
    final existing = await _requireDeck(session, deckId);
    await Deck.db.deleteRow(session, existing);
    return true;
  }

  /// Returns all flashcards belonging to [deckId], ordered by creation id.
  Future<List<Flashcard>> getFlashcards(Session session, int deckId) async {
    await _requireDeck(session, deckId);
    return Flashcard.db.find(
      session,
      where: (t) => t.deckId.equals(deckId),
      orderBy: (t) => t.id.asc(),
    );
  }

  /// Creates a new flashcard inside [deckId] due immediately for initial study.
  Future<Flashcard> createFlashcard(
    Session session,
    int deckId,
    String front,
    String back,
  ) async {
    await _requireDeck(session, deckId);
    final cleanFront = _requireNonEmpty(front, 'Card front');
    final cleanBack = _requireNonEmpty(back, 'Card back');

    return Flashcard.db.insertRow(
      session,
      Flashcard(
        deckId: deckId,
        front: cleanFront,
        back: cleanBack,
        nextReviewAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Updates the [front] and [back] content of an existing flashcard.
  Future<Flashcard> updateFlashcard(
    Session session,
    int flashcardId,
    String front,
    String back,
  ) async {
    final existing = await _requireFlashcard(session, flashcardId);
    final cleanFront = _requireNonEmpty(front, 'Card front');
    final cleanBack = _requireNonEmpty(back, 'Card back');

    return Flashcard.db.updateRow(
      session,
      existing.copyWith(
        front: cleanFront,
        back: cleanBack,
      ),
    );
  }

  /// Deletes a flashcard by [flashcardId].
  Future<bool> deleteFlashcard(Session session, int flashcardId) async {
    final existing = await _requireFlashcard(session, flashcardId);
    await Flashcard.db.deleteRow(session, existing);
    return true;
  }

  /// Returns every deck paired with its total flashcard count and due card count.
  Future<List<DeckSummary>> getDecksWithDueCounts(Session session) async {
    final decks = await getDecks(session);
    if (decks.isEmpty) {
      return const [];
    }

    final now = DateTime.now().toUtc();
    final rows = await session.db.unsafeQuery(
      '''
      SELECT "deckId",
             COUNT(*)::int AS total_cards,
             SUM(CASE WHEN "nextReviewAt" <= @now THEN 1 ELSE 0 END)::int AS due_cards
      FROM "flashcards"
      GROUP BY "deckId"
      ''',
      parameters: QueryParameters.named({'now': now}),
    );

    final countsByDeckId = <int, ({int total, int due})>{};
    for (final row in rows) {
      final map = row.toColumnMap();
      final deckId = (map['deckId'] as num).toInt();
      final total = (map['total_cards'] as num?)?.toInt() ?? 0;
      final due = (map['due_cards'] as num?)?.toInt() ?? 0;
      countsByDeckId[deckId] = (total: total, due: due);
    }

    return decks.map((deck) {
      final counts = countsByDeckId[deck.id] ?? (total: 0, due: 0);
      return DeckSummary(
        deck: deck,
        totalCards: counts.total,
        dueCards: counts.due,
      );
    }).toList();
  }

  /// Serializes a deck and its flashcards into a structured JSON string.
  Future<String> exportDeckToJson(Session session, int deckId) async {
    final deck = await _requireDeck(session, deckId);
    final cards = await Flashcard.db.find(
      session,
      where: (t) => t.deckId.equals(deckId),
      orderBy: (t) => t.id.asc(),
    );

    final payload = <String, dynamic>{
      'version': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'deck': <String, dynamic>{
        'title': deck.title,
        'description': deck.description,
      },
      'cards': cards
          .map(
            (card) => <String, dynamic>{
              'front': card.front,
              'back': card.back,
              'easeFactor': card.easeFactor,
              'intervalDays': card.intervalDays,
              'repetitions': card.repetitions,
              'nextReviewAt': card.nextReviewAt.toUtc().toIso8601String(),
            },
          )
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates [jsonString] and imports a deck and its cards atomically inside
  /// a database transaction.
  Future<Deck> importDeckFromJson(Session session, String jsonString) async {
    final parsed = _parseImportPayload(jsonString);
    final now = DateTime.now().toUtc();

    return session.db.transaction((transaction) async {
      final insertedDeck = await Deck.db.insertRow(
        session,
        Deck(
          title: parsed.title,
          description: parsed.description,
          createdAt: now,
        ),
        transaction: transaction,
      );

      final deckId = insertedDeck.id;
      if (deckId == null) {
        throw RecallException(
          message: 'Failed to persist imported deck identifier.',
        );
      }

      if (parsed.cards.isNotEmpty) {
        final flashcards = parsed.cards
            .map(
              (card) => Flashcard(
                deckId: deckId,
                front: card.front,
                back: card.back,
                easeFactor: card.easeFactor,
                intervalDays: card.intervalDays,
                repetitions: card.repetitions,
                nextReviewAt: card.nextReviewAt ?? now,
              ),
            )
            .toList();

        await Flashcard.db.insert(
          session,
          flashcards,
          transaction: transaction,
        );
      }

      return insertedDeck;
    });
  }

  Future<Deck> _requireDeck(
    Session session,
    int deckId, {
    Transaction? transaction,
  }) async {
    final deck = await Deck.db.findById(
      session,
      deckId,
      transaction: transaction,
    );
    if (deck == null) {
      throw RecallException(message: 'Deck $deckId was not found.');
    }
    return deck;
  }

  Future<Flashcard> _requireFlashcard(
    Session session,
    int flashcardId, {
    Transaction? transaction,
  }) async {
    final card = await Flashcard.db.findById(
      session,
      flashcardId,
      transaction: transaction,
    );
    if (card == null) {
      throw RecallException(message: 'Flashcard $flashcardId was not found.');
    }
    return card;
  }

  String _requireNonEmpty(String value, String fieldLabel) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw RecallException(message: '$fieldLabel cannot be empty.');
    }
    return trimmed;
  }

  String? _normalizeOptionalText(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  _ParsedImportDeck _parseImportPayload(String jsonString) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonString);
    } on FormatException catch (error) {
      throw RecallException(message: 'Invalid JSON syntax: ${error.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw RecallException(
        message: 'Deck JSON root must be a JSON object.',
      );
    }

    final rawDeck = decoded['deck'];
    if (rawDeck is! Map<String, dynamic>) {
      throw RecallException(
        message: 'Missing or invalid "deck" object in JSON payload.',
      );
    }

    final rawTitle = rawDeck['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw RecallException(
        message: 'Deck "title" must be a non-empty string.',
      );
    }

    final rawDescription = rawDeck['description'];
    if (rawDescription != null && rawDescription is! String) {
      throw RecallException(
        message: 'Deck "description" must be a string or null.',
      );
    }

    final rawCards = decoded['cards'];
    if (rawCards is! List) {
      throw RecallException(
        message: 'Missing or invalid "cards" array in JSON payload.',
      );
    }

    final parsedCards = <_ParsedImportCard>[];
    for (var i = 0; i < rawCards.length; i++) {
      final entry = rawCards[i];
      if (entry is! Map<String, dynamic>) {
        throw RecallException(
          message: 'Card at index $i must be a JSON object.',
        );
      }

      final front = entry['front'];
      final back = entry['back'];
      if (front is! String || front.trim().isEmpty) {
        throw RecallException(
          message: 'Card at index $i must have a non-empty "front" string.',
        );
      }
      if (back is! String || back.trim().isEmpty) {
        throw RecallException(
          message: 'Card at index $i must have a non-empty "back" string.',
        );
      }

      double easeFactor = 2.5;
      final rawEase = entry['easeFactor'];
      if (rawEase != null) {
        if (rawEase is! num || rawEase < 1.3) {
          throw RecallException(
            message:
                'Card at index $i has invalid "easeFactor" (must be >= 1.3).',
          );
        }
        easeFactor = rawEase.toDouble();
      }

      int intervalDays = 0;
      final rawInterval = entry['intervalDays'];
      if (rawInterval != null) {
        if (rawInterval is! int || rawInterval < 0) {
          throw RecallException(
            message:
                'Card at index $i has invalid "intervalDays" (must be >= 0).',
          );
        }
        intervalDays = rawInterval;
      }

      int repetitions = 0;
      final rawReps = entry['repetitions'];
      if (rawReps != null) {
        if (rawReps is! int || rawReps < 0) {
          throw RecallException(
            message:
                'Card at index $i has invalid "repetitions" (must be >= 0).',
          );
        }
        repetitions = rawReps;
      }

      DateTime? nextReviewAt;
      final rawNextReview = entry['nextReviewAt'];
      if (rawNextReview != null) {
        if (rawNextReview is! String) {
          throw RecallException(
            message: 'Card at index $i has invalid "nextReviewAt" timestamp.',
          );
        }
        nextReviewAt = DateTime.tryParse(rawNextReview)?.toUtc();
        if (nextReviewAt == null) {
          throw RecallException(
            message: 'Card at index $i has unparseable "nextReviewAt" date.',
          );
        }
      }

      parsedCards.add(
        _ParsedImportCard(
          front: front.trim(),
          back: back.trim(),
          easeFactor: easeFactor,
          intervalDays: intervalDays,
          repetitions: repetitions,
          nextReviewAt: nextReviewAt,
        ),
      );
    }

    return _ParsedImportDeck(
      title: rawTitle.trim(),
      description: _normalizeOptionalText(rawDescription as String?),
      cards: parsedCards,
    );
  }
}

class _ParsedImportDeck {
  const _ParsedImportDeck({
    required this.title,
    required this.description,
    required this.cards,
  });

  final String title;
  final String? description;
  final List<_ParsedImportCard> cards;
}

class _ParsedImportCard {
  const _ParsedImportCard({
    required this.front,
    required this.back,
    required this.easeFactor,
    required this.intervalDays,
    required this.repetitions,
    required this.nextReviewAt,
  });

  final String front;
  final String back;
  final double easeFactor;
  final int intervalDays;
  final int repetitions;
  final DateTime? nextReviewAt;
}
