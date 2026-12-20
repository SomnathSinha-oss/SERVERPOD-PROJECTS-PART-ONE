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

/// A vessel or aircraft GPS telemetry observation point.
abstract class TelemetryPoint
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TelemetryPoint._({
    this.id,
    required this.vesselId,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.reportedSpeedKnots,
    required this.headingDegrees,
    required this.isSpoofed,
    required this.driftMeters,
  });

  factory TelemetryPoint({
    int? id,
    required String vesselId,
    required DateTime timestamp,
    required double latitude,
    required double longitude,
    required double reportedSpeedKnots,
    required double headingDegrees,
    required bool isSpoofed,
    required double driftMeters,
  }) = _TelemetryPointImpl;

  factory TelemetryPoint.fromJson(Map<String, dynamic> jsonSerialization) {
    return TelemetryPoint(
      id: jsonSerialization['id'] as int?,
      vesselId: jsonSerialization['vesselId'] as String,
      timestamp: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      reportedSpeedKnots: (jsonSerialization['reportedSpeedKnots'] as num)
          .toDouble(),
      headingDegrees: (jsonSerialization['headingDegrees'] as num).toDouble(),
      isSpoofed: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isSpoofed'],
      ),
      driftMeters: (jsonSerialization['driftMeters'] as num).toDouble(),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Unique identifier for the vessel or aircraft.
  String vesselId;

  /// UTC timestamp when the telemetry point was recorded.
  DateTime timestamp;

  /// Reported latitude in decimal degrees.
  double latitude;

  /// Reported longitude in decimal degrees.
  double longitude;

  /// Speed reported by the vessel or aircraft in knots.
  double reportedSpeedKnots;

  /// Heading reported in degrees clockwise from true north (0-360).
  double headingDegrees;

  /// Whether this telemetry point was flagged as spoofed.
  bool isSpoofed;

  /// Dead-reckoning drift distance in meters from expected position.
  double driftMeters;

  /// Returns a shallow copy of this [TelemetryPoint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TelemetryPoint copyWith({
    int? id,
    String? vesselId,
    DateTime? timestamp,
    double? latitude,
    double? longitude,
    double? reportedSpeedKnots,
    double? headingDegrees,
    bool? isSpoofed,
    double? driftMeters,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TelemetryPoint',
      if (id != null) 'id': id,
      'vesselId': vesselId,
      'timestamp': timestamp.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'reportedSpeedKnots': reportedSpeedKnots,
      'headingDegrees': headingDegrees,
      'isSpoofed': isSpoofed,
      'driftMeters': driftMeters,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TelemetryPoint',
      if (id != null) 'id': id,
      'vesselId': vesselId,
      'timestamp': timestamp.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'reportedSpeedKnots': reportedSpeedKnots,
      'headingDegrees': headingDegrees,
      'isSpoofed': isSpoofed,
      'driftMeters': driftMeters,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TelemetryPointImpl extends TelemetryPoint {
  _TelemetryPointImpl({
    int? id,
    required String vesselId,
    required DateTime timestamp,
    required double latitude,
    required double longitude,
    required double reportedSpeedKnots,
    required double headingDegrees,
    required bool isSpoofed,
    required double driftMeters,
  }) : super._(
         id: id,
         vesselId: vesselId,
         timestamp: timestamp,
         latitude: latitude,
         longitude: longitude,
         reportedSpeedKnots: reportedSpeedKnots,
         headingDegrees: headingDegrees,
         isSpoofed: isSpoofed,
         driftMeters: driftMeters,
       );

  /// Returns a shallow copy of this [TelemetryPoint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TelemetryPoint copyWith({
    Object? id = _Undefined,
    String? vesselId,
    DateTime? timestamp,
    double? latitude,
    double? longitude,
    double? reportedSpeedKnots,
    double? headingDegrees,
    bool? isSpoofed,
    double? driftMeters,
  }) {
    return TelemetryPoint(
      id: id is int? ? id : this.id,
      vesselId: vesselId ?? this.vesselId,
      timestamp: timestamp ?? this.timestamp,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      reportedSpeedKnots: reportedSpeedKnots ?? this.reportedSpeedKnots,
      headingDegrees: headingDegrees ?? this.headingDegrees,
      isSpoofed: isSpoofed ?? this.isSpoofed,
      driftMeters: driftMeters ?? this.driftMeters,
    );
  }
}
