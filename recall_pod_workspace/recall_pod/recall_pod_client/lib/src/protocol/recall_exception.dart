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

/// Domain exception returned to clients on invalid input or missing entities.
abstract class RecallException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  RecallException._({required this.message});

  factory RecallException({required String message}) = _RecallExceptionImpl;

  factory RecallException.fromJson(Map<String, dynamic> jsonSerialization) {
    return RecallException(message: jsonSerialization['message'] as String);
  }

  /// Human-readable description of the error.
  String message;

  /// Returns a shallow copy of this [RecallException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RecallException copyWith({String? message});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RecallException',
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RecallException',
      'message': message,
    };
  }

  @override
  String toString() {
    return 'RecallException(message: $message)';
  }
}

class _RecallExceptionImpl extends RecallException {
  _RecallExceptionImpl({required String message}) : super._(message: message);

  /// Returns a shallow copy of this [RecallException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RecallException copyWith({String? message}) {
    return RecallException(message: message ?? this.message);
  }
}
