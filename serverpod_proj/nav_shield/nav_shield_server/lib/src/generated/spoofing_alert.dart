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

/// An alert raised when GPS spoofing is detected for a vessel or aircraft.
abstract class SpoofingAlert
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      detectedAt: _is.DateTimeJsonExtension.fromJson(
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

  static final t = SpoofingAlertTable();

  static const db = SpoofingAlertRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SpoofingAlert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static SpoofingAlertInclude include() {
    return SpoofingAlertInclude._();
  }

  static SpoofingAlertIncludeList includeList({
    _is.WhereExpressionBuilder<SpoofingAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SpoofingAlertTable>? orderBy,
    _is.OrderByListBuilder<SpoofingAlertTable>? orderByList,
    SpoofingAlertInclude? include,
  }) {
    return SpoofingAlertIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SpoofingAlert.t),
      orderByList: orderByList?.call(SpoofingAlert.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class SpoofingAlertUpdateTable extends _is.UpdateTable<SpoofingAlertTable> {
  SpoofingAlertUpdateTable(super.table);

  _is.ColumnValue<String, String> vesselId(String value) => _is.ColumnValue(
    table.vesselId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> detectedAt(DateTime value) =>
      _is.ColumnValue(
        table.detectedAt,
        value,
      );

  _is.ColumnValue<String, String> severity(String value) => _is.ColumnValue(
    table.severity,
    value,
  );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<double, double> calculatedSpeedKnots(double value) =>
      _is.ColumnValue(
        table.calculatedSpeedKnots,
        value,
      );

  _is.ColumnValue<double, double> driftMeters(double value) => _is.ColumnValue(
    table.driftMeters,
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
}

class SpoofingAlertTable extends _is.Table<int?> {
  SpoofingAlertTable({super.tableRelation})
    : super(tableName: 'spoofing_alerts') {
    updateTable = SpoofingAlertUpdateTable(this);
    vesselId = _is.ColumnString(
      'vesselId',
      this,
    );
    detectedAt = _is.ColumnDateTime(
      'detectedAt',
      this,
    );
    severity = _is.ColumnString(
      'severity',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    calculatedSpeedKnots = _is.ColumnDouble(
      'calculatedSpeedKnots',
      this,
    );
    driftMeters = _is.ColumnDouble(
      'driftMeters',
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
  }

  late final SpoofingAlertUpdateTable updateTable;

  /// Unique identifier for the vessel or aircraft.
  late final _is.ColumnString vesselId;

  /// UTC timestamp when the spoofing event was detected.
  late final _is.ColumnDateTime detectedAt;

  /// Alert severity level: LOW, MEDIUM, or CRITICAL.
  late final _is.ColumnString severity;

  /// Human-readable explanation of why spoofing was flagged.
  late final _is.ColumnString reason;

  /// Implied speed between consecutive points in knots.
  late final _is.ColumnDouble calculatedSpeedKnots;

  /// Dead-reckoning drift distance in meters.
  late final _is.ColumnDouble driftMeters;

  /// Reported latitude associated with the alert.
  late final _is.ColumnDouble latitude;

  /// Reported longitude associated with the alert.
  late final _is.ColumnDouble longitude;

  @override
  List<_is.Column> get columns => [
    id,
    vesselId,
    detectedAt,
    severity,
    reason,
    calculatedSpeedKnots,
    driftMeters,
    latitude,
    longitude,
  ];
}

class SpoofingAlertInclude extends _is.IncludeObject {
  SpoofingAlertInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => SpoofingAlert.t;
}

class SpoofingAlertIncludeList extends _is.IncludeList {
  SpoofingAlertIncludeList._({
    _is.WhereExpressionBuilder<SpoofingAlertTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SpoofingAlert.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SpoofingAlert.t;
}

class SpoofingAlertRepository {
  const SpoofingAlertRepository._();

  /// Returns a list of [SpoofingAlert]s matching the given query parameters.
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
  Future<List<SpoofingAlert>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SpoofingAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SpoofingAlertTable>? orderBy,
    _is.OrderByListBuilder<SpoofingAlertTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SpoofingAlert>(
      where: where?.call(SpoofingAlert.t),
      orderBy: orderBy?.call(SpoofingAlert.t),
      orderByList: orderByList?.call(SpoofingAlert.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SpoofingAlert]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SpoofingAlert.t`.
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
  _ida.Stream<List<SpoofingAlert>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SpoofingAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SpoofingAlertTable>? orderBy,
    _is.OrderByListBuilder<SpoofingAlertTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SpoofingAlert>(
      where: where?.call(SpoofingAlert.t),
      orderBy: orderBy?.call(SpoofingAlert.t),
      orderByList: orderByList?.call(SpoofingAlert.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SpoofingAlert] matching the given query parameters.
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
  Future<SpoofingAlert?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SpoofingAlertTable>? where,
    int? offset,
    _is.OrderByBuilder<SpoofingAlertTable>? orderBy,
    _is.OrderByListBuilder<SpoofingAlertTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SpoofingAlert>(
      where: where?.call(SpoofingAlert.t),
      orderBy: orderBy?.call(SpoofingAlert.t),
      orderByList: orderByList?.call(SpoofingAlert.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SpoofingAlert] by its [id] or null if no such row exists.
  Future<SpoofingAlert?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SpoofingAlert>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SpoofingAlert]s in the list and returns the inserted rows.
  ///
  /// The returned [SpoofingAlert]s will have their `id` fields set.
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
  Future<List<SpoofingAlert>> insert(
    _is.DatabaseSession session,
    List<SpoofingAlert> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SpoofingAlert>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SpoofingAlert] and returns the inserted row.
  ///
  /// The returned [SpoofingAlert] will have its `id` field set.
  Future<SpoofingAlert> insertRow(
    _is.DatabaseSession session,
    SpoofingAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SpoofingAlert>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SpoofingAlert]s in the list and returns the resulting rows.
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
  /// The returned [SpoofingAlert]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SpoofingAlert>> upsert(
    _is.DatabaseSession session,
    List<SpoofingAlert> rows, {
    required _is.ColumnSelections<SpoofingAlertTable> conflictColumns,
    _is.ColumnSelections<SpoofingAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<SpoofingAlertTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SpoofingAlert>(
      rows,
      conflictColumns: conflictColumns(SpoofingAlert.t),
      updateColumns: updateColumns?.call(SpoofingAlert.t),
      updateWhere: updateWhere?.call(SpoofingAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SpoofingAlert] and returns the resulting row.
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
  /// The returned [SpoofingAlert] will have its `id` field set.
  Future<SpoofingAlert?> upsertRow(
    _is.DatabaseSession session,
    SpoofingAlert row, {
    required _is.ColumnSelections<SpoofingAlertTable> conflictColumns,
    _is.ColumnSelections<SpoofingAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<SpoofingAlertTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SpoofingAlert>(
      row,
      conflictColumns: conflictColumns(SpoofingAlert.t),
      updateColumns: updateColumns?.call(SpoofingAlert.t),
      updateWhere: updateWhere?.call(SpoofingAlert.t),
      transaction: transaction,
    );
  }

  /// Updates all [SpoofingAlert]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SpoofingAlert>> update(
    _is.DatabaseSession session,
    List<SpoofingAlert> rows, {
    _is.ColumnSelections<SpoofingAlertTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SpoofingAlert>(
      rows,
      columns: columns?.call(SpoofingAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SpoofingAlert]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SpoofingAlert> updateRow(
    _is.DatabaseSession session,
    SpoofingAlert row, {
    _is.ColumnSelections<SpoofingAlertTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SpoofingAlert>(
      row,
      columns: columns?.call(SpoofingAlert.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SpoofingAlert] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SpoofingAlert?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SpoofingAlertUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SpoofingAlert>(
      id,
      columnValues: columnValues(SpoofingAlert.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SpoofingAlert]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SpoofingAlert>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SpoofingAlertUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SpoofingAlertTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SpoofingAlertTable>? orderBy,
    _is.OrderByListBuilder<SpoofingAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SpoofingAlert>(
      columnValues: columnValues(SpoofingAlert.t.updateTable),
      where: where(SpoofingAlert.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SpoofingAlert.t),
      orderByList: orderByList?.call(SpoofingAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SpoofingAlert]s in the list and returns the deleted rows.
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
  Future<List<SpoofingAlert>> delete(
    _is.DatabaseSession session,
    List<SpoofingAlert> rows, {
    _is.OrderByBuilder<SpoofingAlertTable>? orderBy,
    _is.OrderByListBuilder<SpoofingAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SpoofingAlert>(
      rows,
      orderBy: orderBy?.call(SpoofingAlert.t),
      orderByList: orderByList?.call(SpoofingAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SpoofingAlert].
  Future<SpoofingAlert> deleteRow(
    _is.DatabaseSession session,
    SpoofingAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SpoofingAlert>(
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
  Future<List<SpoofingAlert>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SpoofingAlertTable> where,
    _is.OrderByBuilder<SpoofingAlertTable>? orderBy,
    _is.OrderByListBuilder<SpoofingAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SpoofingAlert>(
      where: where(SpoofingAlert.t),
      orderBy: orderBy?.call(SpoofingAlert.t),
      orderByList: orderByList?.call(SpoofingAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SpoofingAlertTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SpoofingAlert>(
      where: where?.call(SpoofingAlert.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SpoofingAlert] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SpoofingAlertTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SpoofingAlert>(
      where: where(SpoofingAlert.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
