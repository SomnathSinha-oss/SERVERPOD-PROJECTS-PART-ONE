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

/// Aggregate study streak and review count statistics.
abstract class UserStreak
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UserStreak._({
    this.id,
    int? currentStreak,
    int? longestStreak,
    this.lastStudyDate,
    int? totalReviews,
  }) : currentStreak = currentStreak ?? 0,
       longestStreak = longestStreak ?? 0,
       totalReviews = totalReviews ?? 0;

  factory UserStreak({
    int? id,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate,
    int? totalReviews,
  }) = _UserStreakImpl;

  factory UserStreak.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserStreak(
      id: jsonSerialization['id'] as int?,
      currentStreak: jsonSerialization['currentStreak'] as int?,
      longestStreak: jsonSerialization['longestStreak'] as int?,
      lastStudyDate: jsonSerialization['lastStudyDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastStudyDate'],
            ),
      totalReviews: jsonSerialization['totalReviews'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Current consecutive days with at least one completed review.
  int currentStreak;

  /// Highest consecutive-day study streak achieved.
  int longestStreak;

  /// Calendar date (UTC) of the most recent study session.
  DateTime? lastStudyDate;

  /// Lifetime count of flashcard reviews completed.
  int totalReviews;

  /// Returns a shallow copy of this [UserStreak]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserStreak copyWith({
    int? id,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate = const _isc.$UndefinedDateTime(),
    int? totalReviews,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserStreak',
      if (id != null) 'id': id,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastStudyDate != null) 'lastStudyDate': lastStudyDate?.toJson(),
      'totalReviews': totalReviews,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserStreak',
      if (id != null) 'id': id,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastStudyDate != null) 'lastStudyDate': lastStudyDate?.toJson(),
      'totalReviews': totalReviews,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserStreakImpl extends UserStreak {
  _UserStreakImpl({
    int? id,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate,
    int? totalReviews,
  }) : super._(
         id: id,
         currentStreak: currentStreak,
         longestStreak: longestStreak,
         lastStudyDate: lastStudyDate,
         totalReviews: totalReviews,
       );

  /// Returns a shallow copy of this [UserStreak]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UserStreak copyWith({
    Object? id = _Undefined,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate = const _isc.$UndefinedDateTime(),
    int? totalReviews,
  }) {
    return UserStreak(
      id: id is int? ? id : this.id,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastStudyDate: lastStudyDate is _isc.UndefinedSentinel
          ? this.lastStudyDate
          : lastStudyDate,
      totalReviews: totalReviews ?? this.totalReviews,
    );
  }
}
