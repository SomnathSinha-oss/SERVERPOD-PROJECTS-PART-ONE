/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A single spaced-repetition flashcard scheduled via the SM-2 algorithm.
abstract class Flashcard
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Flashcard._({
    this.id,
    required this.deckId,
    required this.front,
    required this.back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    required this.nextReviewAt,
  }) : easeFactor = easeFactor ?? 2.5,
       intervalDays = intervalDays ?? 0,
       repetitions = repetitions ?? 0;

  factory Flashcard({
    int? id,
    required int deckId,
    required String front,
    required String back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    required DateTime nextReviewAt,
  }) = _FlashcardImpl;

  factory Flashcard.fromJson(Map<String, dynamic> jsonSerialization) {
    return Flashcard(
      id: jsonSerialization['id'] as int?,
      deckId: jsonSerialization['deckId'] as int,
      front: jsonSerialization['front'] as String,
      back: jsonSerialization['back'] as String,
      easeFactor: (jsonSerialization['easeFactor'] as num?)?.toDouble(),
      intervalDays: jsonSerialization['intervalDays'] as int?,
      repetitions: jsonSerialization['repetitions'] as int?,
      nextReviewAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['nextReviewAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Foreign key referencing the parent deck.
  int deckId;

  /// The question or prompt shown on the front of the card.
  String front;

  /// The answer or explanation shown on the back of the card.
  String back;

  /// SM-2 easiness factor (minimum 1.3, starts at 2.5).
  double easeFactor;

  /// Current review interval in days.
  int intervalDays;

  /// Consecutive successful recall count.
  int repetitions;

  /// Next scheduled review timestamp (UTC).
  DateTime nextReviewAt;

  /// Returns a shallow copy of this [Flashcard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Flashcard copyWith({
    int? id,
    int? deckId,
    String? front,
    String? back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    DateTime? nextReviewAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Flashcard',
      if (id != null) 'id': id,
      'deckId': deckId,
      'front': front,
      'back': back,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'repetitions': repetitions,
      'nextReviewAt': nextReviewAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Flashcard',
      if (id != null) 'id': id,
      'deckId': deckId,
      'front': front,
      'back': back,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'repetitions': repetitions,
      'nextReviewAt': nextReviewAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FlashcardImpl extends Flashcard {
  _FlashcardImpl({
    int? id,
    required int deckId,
    required String front,
    required String back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    required DateTime nextReviewAt,
  }) : super._(
         id: id,
         deckId: deckId,
         front: front,
         back: back,
         easeFactor: easeFactor,
         intervalDays: intervalDays,
         repetitions: repetitions,
         nextReviewAt: nextReviewAt,
       );

  /// Returns a shallow copy of this [Flashcard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Flashcard copyWith({
    Object? id = _Undefined,
    int? deckId,
    String? front,
    String? back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    DateTime? nextReviewAt,
  }) {
    return Flashcard(
      id: id is int? ? id : this.id,
      deckId: deckId ?? this.deckId,
      front: front ?? this.front,
      back: back ?? this.back,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      repetitions: repetitions ?? this.repetitions,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    );
  }
}
