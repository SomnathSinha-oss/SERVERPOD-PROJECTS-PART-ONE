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
import 'user_streak.dart' as _iwxvfy2q;

/// Study analytics payload combining streak stats with a 7-day review histogram.
abstract class StudyAnalytics
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  StudyAnalytics._({
    required this.streak,
    required this.dailyReviewCounts,
  });

  factory StudyAnalytics({
    required _iwxvfy2q.UserStreak streak,
    required Map<String, int> dailyReviewCounts,
  }) = _StudyAnalyticsImpl;

  factory StudyAnalytics.fromJson(Map<String, dynamic> jsonSerialization) {
    return StudyAnalytics(
      streak: _i8887zvv.Protocol().deserialize<_iwxvfy2q.UserStreak>(
        jsonSerialization['streak'],
      ),
      dailyReviewCounts: _i8887zvv.Protocol().deserialize<Map<String, int>>(
        jsonSerialization['dailyReviewCounts'],
      ),
    );
  }

  /// Current and longest streak along with lifetime review count.
  _iwxvfy2q.UserStreak streak;

  /// Map of UTC date keys ('YYYY-MM-DD') to review counts over the last 7 days.
  Map<String, int> dailyReviewCounts;

  /// Returns a shallow copy of this [StudyAnalytics]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  StudyAnalytics copyWith({
    _iwxvfy2q.UserStreak? streak,
    Map<String, int>? dailyReviewCounts,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudyAnalytics',
      'streak': streak.toJson(),
      'dailyReviewCounts': dailyReviewCounts.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudyAnalytics',
      'streak': streak.toJsonForProtocol(),
      'dailyReviewCounts': dailyReviewCounts.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _StudyAnalyticsImpl extends StudyAnalytics {
  _StudyAnalyticsImpl({
    required _iwxvfy2q.UserStreak streak,
    required Map<String, int> dailyReviewCounts,
  }) : super._(
         streak: streak,
         dailyReviewCounts: dailyReviewCounts,
       );

  /// Returns a shallow copy of this [StudyAnalytics]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  StudyAnalytics copyWith({
    _iwxvfy2q.UserStreak? streak,
    Map<String, int>? dailyReviewCounts,
  }) {
    return StudyAnalytics(
      streak: streak ?? this.streak.copyWith(),
      dailyReviewCounts:
          dailyReviewCounts ??
          this.dailyReviewCounts.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
    );
  }
}
