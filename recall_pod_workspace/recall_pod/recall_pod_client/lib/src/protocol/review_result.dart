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
import 'flashcard.dart' as _ivjgw864;
import 'user_streak.dart' as _iwxvfy2q;

/// Response returned after submitting a flashcard review.
abstract class ReviewResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReviewResult._({
    required this.flashcard,
    required this.streak,
  });

  factory ReviewResult({
    required _ivjgw864.Flashcard flashcard,
    required _iwxvfy2q.UserStreak streak,
  }) = _ReviewResultImpl;

  factory ReviewResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReviewResult(
      flashcard: _i8887zvv.Protocol().deserialize<_ivjgw864.Flashcard>(
        jsonSerialization['flashcard'],
      ),
      streak: _i8887zvv.Protocol().deserialize<_iwxvfy2q.UserStreak>(
        jsonSerialization['streak'],
      ),
    );
  }

  /// Updated flashcard with recalculated SM-2 scheduling fields.
  _ivjgw864.Flashcard flashcard;

  /// Updated user study streak after recording the review.
  _iwxvfy2q.UserStreak streak;

  /// Returns a shallow copy of this [ReviewResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReviewResult copyWith({
    _ivjgw864.Flashcard? flashcard,
    _iwxvfy2q.UserStreak? streak,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReviewResult',
      'flashcard': flashcard.toJson(),
      'streak': streak.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReviewResult',
      'flashcard': flashcard.toJsonForProtocol(),
      'streak': streak.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ReviewResultImpl extends ReviewResult {
  _ReviewResultImpl({
    required _ivjgw864.Flashcard flashcard,
    required _iwxvfy2q.UserStreak streak,
  }) : super._(
         flashcard: flashcard,
         streak: streak,
       );

  /// Returns a shallow copy of this [ReviewResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReviewResult copyWith({
    _ivjgw864.Flashcard? flashcard,
    _iwxvfy2q.UserStreak? streak,
  }) {
    return ReviewResult(
      flashcard: flashcard ?? this.flashcard.copyWith(),
      streak: streak ?? this.streak.copyWith(),
    );
  }
}
