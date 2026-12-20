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

/// An alert raised when GPS spoofing is detected for a vessel or aircraft.
abstract class SpoofingAlert
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SpoofingAlert._({
    this.id,
    required this.vesselId,
    required this.detectedAt,
    required this.severity,
    required this.reason,
    required this.calculatedSpeedKnots,
    required this.driftMeters,
    required this.latitude,
    required this.longitude,
  });

  factory SpoofingAlert({
    int? id,
    required String vesselId,
    required DateTime detectedAt,
    required String severity,
    required String reason,
    required double calculatedSpeedKnots,
    required double driftMeters,
    required double latitude,
    required double longitude,
  }) = _SpoofingAlertImpl;

  factory SpoofingAlert.fromJson(Map<String, dynamic> jsonSerialization) {
    return SpoofingAlert(
      id: jsonSerialization['id'] as int?,
      vesselId: jsonSerialization['vesselId'] as String,
      detectedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['detectedAt'],
      ),
      severity: jsonSerialization['severity'] as String,
      reason: jsonSerialization['reason'] as String,
      calculatedSpeedKnots: (jsonSerialization['calculatedSpeedKnots'] as num)
          .toDouble(),
      driftMeters: (jsonSerialization['driftMeters'] as num).toDouble(),
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Unique identifier for the vessel or aircraft.
  String vesselId;

  /// UTC timestamp when the spoofing event was detected.
  DateTime detectedAt;

  /// Alert severity level: LOW, MEDIUM, or CRITICAL.
  String severity;

  /// Human-readable explanation of why spoofing was flagged.
  String reason;

  /// Implied speed between consecutive points in knots.
  double calculatedSpeedKnots;

  /// Dead-reckoning drift distance in meters.
  double driftMeters;

  /// Reported latitude associated with the alert.
  double latitude;

  /// Reported longitude associated with the alert.
  double longitude;

  /// Returns a shallow copy of this [SpoofingAlert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SpoofingAlert copyWith({
    int? id,
    String? vesselId,
    DateTime? detectedAt,
    String? severity,
    String? reason,
    double? calculatedSpeedKnots,
    double? driftMeters,
    double? latitude,
    double? longitude,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SpoofingAlert',
      if (id != null) 'id': id,
      'vesselId': vesselId,
      'detectedAt': detectedAt.toJson(),
      'severity': severity,
      'reason': reason,
      'calculatedSpeedKnots': calculatedSpeedKnots,
      'driftMeters': driftMeters,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SpoofingAlert',
      if (id != null) 'id': id,
      'vesselId': vesselId,
      'detectedAt': detectedAt.toJson(),
      'severity': severity,
      'reason': reason,
      'calculatedSpeedKnots': calculatedSpeedKnots,
      'driftMeters': driftMeters,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SpoofingAlertImpl extends SpoofingAlert {
  _SpoofingAlertImpl({
    int? id,
    required String vesselId,
    required DateTime detectedAt,
    required String severity,
    required String reason,
    required double calculatedSpeedKnots,
    required double driftMeters,
    required double latitude,
    required double longitude,
  }) : super._(
         id: id,
         vesselId: vesselId,
         detectedAt: detectedAt,
         severity: severity,
         reason: reason,
         calculatedSpeedKnots: calculatedSpeedKnots,
         driftMeters: driftMeters,
         latitude: latitude,
         longitude: longitude,
       );

  /// Returns a shallow copy of this [SpoofingAlert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SpoofingAlert copyWith({
    Object? id = _Undefined,
    String? vesselId,
    DateTime? detectedAt,
    String? severity,
    String? reason,
    double? calculatedSpeedKnots,
    double? driftMeters,
    double? latitude,
    double? longitude,
  }) {
    return SpoofingAlert(
      id: id is int? ? id : this.id,
      vesselId: vesselId ?? this.vesselId,
      detectedAt: detectedAt ?? this.detectedAt,
      severity: severity ?? this.severity,
      reason: reason ?? this.reason,
      calculatedSpeedKnots: calculatedSpeedKnots ?? this.calculatedSpeedKnots,
      driftMeters: driftMeters ?? this.driftMeters,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
