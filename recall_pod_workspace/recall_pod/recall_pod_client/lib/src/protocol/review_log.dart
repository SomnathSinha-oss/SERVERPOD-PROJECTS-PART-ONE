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

/// Historical log entry for an individual flashcard review.
abstract class ReviewLog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReviewLog._({
    this.id,
    required this.flashcardId,
    required this.quality,
    required this.reviewedAt,
  });

  factory ReviewLog({
    int? id,
    required int flashcardId,
    required int quality,
    required DateTime reviewedAt,
  }) = _ReviewLogImpl;

  factory ReviewLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReviewLog(
      id: jsonSerialization['id'] as int?,
      flashcardId: jsonSerialization['flashcardId'] as int,
      quality: jsonSerialization['quality'] as int,
      reviewedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['reviewedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Foreign key referencing the reviewed flashcard.
  int flashcardId;

  /// SM-2 recall quality rating (e.g., 1=Again, 2=Hard, 3=Good, 4=Easy or 0-5).
  int quality;

  /// Timestamp when the review was submitted (UTC).
  DateTime reviewedAt;

  /// Returns a shallow copy of this [ReviewLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReviewLog copyWith({
    int? id,
    int? flashcardId,
    int? quality,
    DateTime? reviewedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReviewLog',
      if (id != null) 'id': id,
      'flashcardId': flashcardId,
      'quality': quality,
      'reviewedAt': reviewedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReviewLog',
      if (id != null) 'id': id,
      'flashcardId': flashcardId,
      'quality': quality,
      'reviewedAt': reviewedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReviewLogImpl extends ReviewLog {
  _ReviewLogImpl({
    int? id,
    required int flashcardId,
    required int quality,
    required DateTime reviewedAt,
  }) : super._(
         id: id,
         flashcardId: flashcardId,
         quality: quality,
         reviewedAt: reviewedAt,
       );

  /// Returns a shallow copy of this [ReviewLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReviewLog copyWith({
    Object? id = _Undefined,
    int? flashcardId,
    int? quality,
    DateTime? reviewedAt,
  }) {
    return ReviewLog(
      id: id is int? ? id : this.id,
      flashcardId: flashcardId ?? this.flashcardId,
      quality: quality ?? this.quality,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}
