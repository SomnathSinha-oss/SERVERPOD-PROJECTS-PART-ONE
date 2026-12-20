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

/// A flashcard deck grouping related study cards.
abstract class Deck
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Deck._({
    this.id,
    required this.title,
    this.description,
    required this.createdAt,
  });

  factory Deck({
    int? id,
    required String title,
    String? description,
    required DateTime createdAt,
  }) = _DeckImpl;

  factory Deck.fromJson(Map<String, dynamic> jsonSerialization) {
    return Deck(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// The display title of the deck.
  String title;

  /// An optional summary describing the deck's topic.
  String? description;

  /// Timestamp when the deck was created (UTC).
  DateTime createdAt;

  /// Returns a shallow copy of this [Deck]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Deck copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Deck',
      if (id != null) 'id': id,
      'title': title,
      if (description != null) 'description': description,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Deck',
      if (id != null) 'id': id,
      'title': title,
      if (description != null) 'description': description,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeckImpl extends Deck {
  _DeckImpl({
    int? id,
    required String title,
    String? description,
    required DateTime createdAt,
  }) : super._(
         id: id,
         title: title,
         description: description,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Deck]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Deck copyWith({
    Object? id = _Undefined,
    String? title,
    Object? description = _Undefined,
    DateTime? createdAt,
  }) {
    return Deck(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description is String? ? description : this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
