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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

/// A vessel or aircraft GPS telemetry observation point.
abstract class TelemetryPoint
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      timestamp: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      reportedSpeedKnots: (jsonSerialization['reportedSpeedKnots'] as num)
          .toDouble(),
      headingDegrees: (jsonSerialization['headingDegrees'] as num).toDouble(),
      isSpoofed: _is.BoolJsonExtension.fromJson(jsonSerialization['isSpoofed']),
      driftMeters: (jsonSerialization['driftMeters'] as num).toDouble(),
    );
  }

  static final t = TelemetryPointTable();

  static const db = TelemetryPointRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [TelemetryPoint]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static TelemetryPointInclude include() {
    return TelemetryPointInclude._();
  }

  static TelemetryPointIncludeList includeList({
    _is.WhereExpressionBuilder<TelemetryPointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TelemetryPointTable>? orderBy,
    _is.OrderByListBuilder<TelemetryPointTable>? orderByList,
    TelemetryPointInclude? include,
  }) {
    return TelemetryPointIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TelemetryPoint.t),
      orderByList: orderByList?.call(TelemetryPoint.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class TelemetryPointUpdateTable extends _is.UpdateTable<TelemetryPointTable> {
  TelemetryPointUpdateTable(super.table);

  _is.ColumnValue<String, String> vesselId(String value) => _is.ColumnValue(
    table.vesselId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> timestamp(DateTime value) =>
      _is.ColumnValue(
        table.timestamp,
        value,
      );

  _is.ColumnValue<double, double> latitude(double value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<double, double> reportedSpeedKnots(double value) =>
      _is.ColumnValue(
        table.reportedSpeedKnots,
        value,
      );

  _is.ColumnValue<double, double> headingDegrees(double value) =>
      _is.ColumnValue(
        table.headingDegrees,
        value,
      );

  _is.ColumnValue<bool, bool> isSpoofed(bool value) => _is.ColumnValue(
    table.isSpoofed,
    value,
  );

  _is.ColumnValue<double, double> driftMeters(double value) => _is.ColumnValue(
    table.driftMeters,
    value,
  );
}

class TelemetryPointTable extends _is.Table<int?> {
  TelemetryPointTable({super.tableRelation})
    : super(tableName: 'telemetry_points') {
    updateTable = TelemetryPointUpdateTable(this);
    vesselId = _is.ColumnString(
      'vesselId',
      this,
    );
    timestamp = _is.ColumnDateTime(
      'timestamp',
      this,
    );
    latitude = _is.ColumnDouble(
      'latitude',
      this,
    );
    longitude = _is.ColumnDouble(
      'longitude',
      this,
    );
    reportedSpeedKnots = _is.ColumnDouble(
      'reportedSpeedKnots',
      this,
    );
    headingDegrees = _is.ColumnDouble(
      'headingDegrees',
      this,
    );
    isSpoofed = _is.ColumnBool(
      'isSpoofed',
      this,
    );
    driftMeters = _is.ColumnDouble(
      'driftMeters',
      this,
    );
  }

  late final TelemetryPointUpdateTable updateTable;

  /// Unique identifier for the vessel or aircraft.
  late final _is.ColumnString vesselId;

  /// UTC timestamp when the telemetry point was recorded.
  late final _is.ColumnDateTime timestamp;

  /// Reported latitude in decimal degrees.
  late final _is.ColumnDouble latitude;

  /// Reported longitude in decimal degrees.
  late final _is.ColumnDouble longitude;

  /// Speed reported by the vessel or aircraft in knots.
  late final _is.ColumnDouble reportedSpeedKnots;

  /// Heading reported in degrees clockwise from true north (0-360).
  late final _is.ColumnDouble headingDegrees;

  /// Whether this telemetry point was flagged as spoofed.
  late final _is.ColumnBool isSpoofed;

  /// Dead-reckoning drift distance in meters from expected position.
  late final _is.ColumnDouble driftMeters;

  @override
  List<_is.Column> get columns => [
    id,
    vesselId,
    timestamp,
    latitude,
    longitude,
    reportedSpeedKnots,
    headingDegrees,
    isSpoofed,
    driftMeters,
  ];
}

class TelemetryPointInclude extends _is.IncludeObject {
  TelemetryPointInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => TelemetryPoint.t;
}

class TelemetryPointIncludeList extends _is.IncludeList {
  TelemetryPointIncludeList._({
    _is.WhereExpressionBuilder<TelemetryPointTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TelemetryPoint.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => TelemetryPoint.t;
}

class TelemetryPointRepository {
  const TelemetryPointRepository._();

  /// Returns a list of [TelemetryPoint]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<TelemetryPoint>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TelemetryPointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TelemetryPointTable>? orderBy,
    _is.OrderByListBuilder<TelemetryPointTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TelemetryPoint>(
      where: where?.call(TelemetryPoint.t),
      orderBy: orderBy?.call(TelemetryPoint.t),
      orderByList: orderByList?.call(TelemetryPoint.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [TelemetryPoint]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `TelemetryPoint.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<TelemetryPoint>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TelemetryPointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TelemetryPointTable>? orderBy,
    _is.OrderByListBuilder<TelemetryPointTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<TelemetryPoint>(
      where: where?.call(TelemetryPoint.t),
      orderBy: orderBy?.call(TelemetryPoint.t),
      orderByList: orderByList?.call(TelemetryPoint.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [TelemetryPoint] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<TelemetryPoint?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TelemetryPointTable>? where,
    int? offset,
    _is.OrderByBuilder<TelemetryPointTable>? orderBy,
    _is.OrderByListBuilder<TelemetryPointTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TelemetryPoint>(
      where: where?.call(TelemetryPoint.t),
      orderBy: orderBy?.call(TelemetryPoint.t),
      orderByList: orderByList?.call(TelemetryPoint.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TelemetryPoint] by its [id] or null if no such row exists.
  Future<TelemetryPoint?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TelemetryPoint>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TelemetryPoint]s in the list and returns the inserted rows.
  ///
  /// The returned [TelemetryPoint]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TelemetryPoint>> insert(
    _is.DatabaseSession session,
    List<TelemetryPoint> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<TelemetryPoint>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [TelemetryPoint] and returns the inserted row.
  ///
  /// The returned [TelemetryPoint] will have its `id` field set.
  Future<TelemetryPoint> insertRow(
    _is.DatabaseSession session,
    TelemetryPoint row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<TelemetryPoint>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [TelemetryPoint]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [TelemetryPoint]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TelemetryPoint>> upsert(
    _is.DatabaseSession session,
    List<TelemetryPoint> rows, {
    required _is.ColumnSelections<TelemetryPointTable> conflictColumns,
    _is.ColumnSelections<TelemetryPointTable>? updateColumns,
    _is.WhereExpressionBuilder<TelemetryPointTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<TelemetryPoint>(
      rows,
      conflictColumns: conflictColumns(TelemetryPoint.t),
      updateColumns: updateColumns?.call(TelemetryPoint.t),
      updateWhere: updateWhere?.call(TelemetryPoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [TelemetryPoint] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [TelemetryPoint] will have its `id` field set.
  Future<TelemetryPoint?> upsertRow(
    _is.DatabaseSession session,
    TelemetryPoint row, {
    required _is.ColumnSelections<TelemetryPointTable> conflictColumns,
    _is.ColumnSelections<TelemetryPointTable>? updateColumns,
    _is.WhereExpressionBuilder<TelemetryPointTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<TelemetryPoint>(
      row,
      conflictColumns: conflictColumns(TelemetryPoint.t),
      updateColumns: updateColumns?.call(TelemetryPoint.t),
      updateWhere: updateWhere?.call(TelemetryPoint.t),
      transaction: transaction,
    );
  }

  /// Updates all [TelemetryPoint]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TelemetryPoint>> update(
    _is.DatabaseSession session,
    List<TelemetryPoint> rows, {
    _is.ColumnSelections<TelemetryPointTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<TelemetryPoint>(
      rows,
      columns: columns?.call(TelemetryPoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [TelemetryPoint]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TelemetryPoint> updateRow(
    _is.DatabaseSession session,
    TelemetryPoint row, {
    _is.ColumnSelections<TelemetryPointTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<TelemetryPoint>(
      row,
      columns: columns?.call(TelemetryPoint.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TelemetryPoint] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TelemetryPoint?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TelemetryPointUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<TelemetryPoint>(
      id,
      columnValues: columnValues(TelemetryPoint.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TelemetryPoint]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TelemetryPoint>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TelemetryPointUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TelemetryPointTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TelemetryPointTable>? orderBy,
    _is.OrderByListBuilder<TelemetryPointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<TelemetryPoint>(
      columnValues: columnValues(TelemetryPoint.t.updateTable),
      where: where(TelemetryPoint.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TelemetryPoint.t),
      orderByList: orderByList?.call(TelemetryPoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [TelemetryPoint]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TelemetryPoint>> delete(
    _is.DatabaseSession session,
    List<TelemetryPoint> rows, {
    _is.OrderByBuilder<TelemetryPointTable>? orderBy,
    _is.OrderByListBuilder<TelemetryPointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<TelemetryPoint>(
      rows,
      orderBy: orderBy?.call(TelemetryPoint.t),
      orderByList: orderByList?.call(TelemetryPoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [TelemetryPoint].
  Future<TelemetryPoint> deleteRow(
    _is.DatabaseSession session,
    TelemetryPoint row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TelemetryPoint>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TelemetryPoint>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TelemetryPointTable> where,
    _is.OrderByBuilder<TelemetryPointTable>? orderBy,
    _is.OrderByListBuilder<TelemetryPointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<TelemetryPoint>(
      where: where(TelemetryPoint.t),
      orderBy: orderBy?.call(TelemetryPoint.t),
      orderByList: orderByList?.call(TelemetryPoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TelemetryPointTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<TelemetryPoint>(
      where: where?.call(TelemetryPoint.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TelemetryPoint] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TelemetryPointTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TelemetryPoint>(
      where: where(TelemetryPoint.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
