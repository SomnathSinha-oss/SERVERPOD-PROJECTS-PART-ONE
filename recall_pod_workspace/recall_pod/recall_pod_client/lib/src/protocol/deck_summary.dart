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
import 'package:recall_pod_client/src/protocol/protocol.dart' as _i8887zvv;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'deck.dart' as _ix4y9oll;

/// Summary projection pairing a deck with its total and due card counts.
abstract class DeckSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DeckSummary._({
    required this.deck,
    required this.totalCards,
    required this.dueCards,
  });

  factory DeckSummary({
    required _ix4y9oll.Deck deck,
    required int totalCards,
    required int dueCards,
  }) = _DeckSummaryImpl;

  factory DeckSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return DeckSummary(
      deck: _i8887zvv.Protocol().deserialize<_ix4y9oll.Deck>(
        jsonSerialization['deck'],
      ),
      totalCards: jsonSerialization['totalCards'] as int,
      dueCards: jsonSerialization['dueCards'] as int,
    );
  }

  /// The underlying deck record.
  _ix4y9oll.Deck deck;

  /// Total number of flashcards belonging to the deck.
  int totalCards;

  /// Number of flashcards currently due for review.
  int dueCards;

  /// Returns a shallow copy of this [DeckSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DeckSummary copyWith({
    _ix4y9oll.Deck? deck,
    int? totalCards,
    int? dueCards,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DeckSummary',
      'deck': deck.toJson(),
      'totalCards': totalCards,
      'dueCards': dueCards,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DeckSummary',
      'deck': deck.toJsonForProtocol(),
      'totalCards': totalCards,
      'dueCards': dueCards,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DeckSummaryImpl extends DeckSummary {
  _DeckSummaryImpl({
    required _ix4y9oll.Deck deck,
    required int totalCards,
    required int dueCards,
  }) : super._(
         deck: deck,
         totalCards: totalCards,
         dueCards: dueCards,
       );

  /// Returns a shallow copy of this [DeckSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DeckSummary copyWith({
    _ix4y9oll.Deck? deck,
    int? totalCards,
    int? dueCards,
  }) {
    return DeckSummary(
      deck: deck ?? this.deck.copyWith(),
      totalCards: totalCards ?? this.totalCards,
      dueCards: dueCards ?? this.dueCards,
    );
  }
}
