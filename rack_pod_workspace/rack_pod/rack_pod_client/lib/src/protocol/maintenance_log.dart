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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;

abstract class MaintenanceLog
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  MaintenanceLog._({
    this.id,
    this.spaceId,
    required this.nodeId,
    required this.logType,
    required this.timestamp,
    int? downtimeMinutes,
    required this.actor,
    required this.details,
  }) : downtimeMinutes = downtimeMinutes ?? 0;

  factory MaintenanceLog({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue nodeId,
    required String logType,
    required DateTime timestamp,
    int? downtimeMinutes,
    required String actor,
    required String details,
  }) = _MaintenanceLogImpl;

  factory MaintenanceLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return MaintenanceLog(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      nodeId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['nodeId']),
      logType: jsonSerialization['logType'] as String,
      timestamp: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
      downtimeMinutes: jsonSerialization['downtimeMinutes'] as int?,
      actor: jsonSerialization['actor'] as String,
      details: jsonSerialization['details'] as String,
    );
  }

  static final t = MaintenanceLogTable();

  static const db = MaintenanceLogRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue nodeId;

  String logType;

  DateTime timestamp;

  int downtimeMinutes;

  String actor;

  String details;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [MaintenanceLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MaintenanceLog copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? nodeId,
    String? logType,
    DateTime? timestamp,
    int? downtimeMinutes,
    String? actor,
    String? details,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MaintenanceLog',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'nodeId': nodeId.toJson(),
      'logType': logType,
      'timestamp': timestamp.toJson(),
      'downtimeMinutes': downtimeMinutes,
      'actor': actor,
      'details': details,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MaintenanceLog',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'nodeId': nodeId.toJson(),
      'logType': logType,
      'timestamp': timestamp.toJson(),
      'downtimeMinutes': downtimeMinutes,
      'actor': actor,
      'details': details,
    };
  }

  static MaintenanceLogInclude include() {
    return MaintenanceLogInclude._();
  }

  static MaintenanceLogIncludeList includeList({
    _isd.WhereExpressionBuilder<MaintenanceLogTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MaintenanceLogTable>? orderBy,
    _isd.OrderByListBuilder<MaintenanceLogTable>? orderByList,
    MaintenanceLogInclude? include,
  }) {
    return MaintenanceLogIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MaintenanceLog.t),
      orderByList: orderByList?.call(MaintenanceLog.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MaintenanceLogImpl extends MaintenanceLog {
  _MaintenanceLogImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue nodeId,
    required String logType,
    required DateTime timestamp,
    int? downtimeMinutes,
    required String actor,
    required String details,
  }) : super._(
         id: id,
         spaceId: spaceId,
         nodeId: nodeId,
         logType: logType,
         timestamp: timestamp,
         downtimeMinutes: downtimeMinutes,
         actor: actor,
         details: details,
       );

  /// Returns a shallow copy of this [MaintenanceLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MaintenanceLog copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? nodeId,
    String? logType,
    DateTime? timestamp,
    int? downtimeMinutes,
    String? actor,
    String? details,
  }) {
    return MaintenanceLog(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      nodeId: nodeId ?? this.nodeId,
      logType: logType ?? this.logType,
      timestamp: timestamp ?? this.timestamp,
      downtimeMinutes: downtimeMinutes ?? this.downtimeMinutes,
      actor: actor ?? this.actor,
      details: details ?? this.details,
    );
  }
}

class MaintenanceLogUpdateTable extends _isd.UpdateTable<MaintenanceLogTable> {
  MaintenanceLogUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> nodeId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.nodeId,
    value,
  );

  _isd.ColumnValue<String, String> logType(String value) => _isd.ColumnValue(
    table.logType,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> timestamp(DateTime value) =>
      _isd.ColumnValue(
        table.timestamp,
        value,
      );

  _isd.ColumnValue<int, int> downtimeMinutes(int value) => _isd.ColumnValue(
    table.downtimeMinutes,
    value,
  );

  _isd.ColumnValue<String, String> actor(String value) => _isd.ColumnValue(
    table.actor,
    value,
  );

  _isd.ColumnValue<String, String> details(String value) => _isd.ColumnValue(
    table.details,
    value,
  );
}

class MaintenanceLogTable extends _isd.Table<_isc.UuidValue?> {
  MaintenanceLogTable({super.tableRelation})
    : super(tableName: 'maintenance_logs') {
    updateTable = MaintenanceLogUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    nodeId = _isd.ColumnUuid(
      'nodeId',
      this,
    );
    logType = _isd.ColumnString(
      'logType',
      this,
    );
    timestamp = _isd.ColumnDateTime(
      'timestamp',
      this,
    );
    downtimeMinutes = _isd.ColumnInt(
      'downtimeMinutes',
      this,
      hasDefault: true,
    );
    actor = _isd.ColumnString(
      'actor',
      this,
    );
    details = _isd.ColumnString(
      'details',
      this,
    );
  }

  late final MaintenanceLogUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid nodeId;

  late final _isd.ColumnString logType;

  late final _isd.ColumnDateTime timestamp;

  late final _isd.ColumnInt downtimeMinutes;

  late final _isd.ColumnString actor;

  late final _isd.ColumnString details;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    nodeId,
    logType,
    timestamp,
    downtimeMinutes,
    actor,
    details,
  ];
}

class MaintenanceLogInclude extends _isd.IncludeObject {
  MaintenanceLogInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => MaintenanceLog.t;
}

class MaintenanceLogIncludeList extends _isd.IncludeList {
  MaintenanceLogIncludeList._({
    _isd.WhereExpressionBuilder<MaintenanceLogTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MaintenanceLog.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => MaintenanceLog.t;
}

class MaintenanceLogRepository {
  const MaintenanceLogRepository._();

  /// Returns a list of [MaintenanceLog]s matching the given query parameters.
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
  Future<List<MaintenanceLog>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MaintenanceLogTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MaintenanceLogTable>? orderBy,
    _isd.OrderByListBuilder<MaintenanceLogTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MaintenanceLog>(
      where: where?.call(MaintenanceLog.t),
      orderBy: orderBy?.call(MaintenanceLog.t),
      orderByList: orderByList?.call(MaintenanceLog.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MaintenanceLog]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MaintenanceLog.t`.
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
  _ida.Stream<List<MaintenanceLog>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MaintenanceLogTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MaintenanceLogTable>? orderBy,
    _isd.OrderByListBuilder<MaintenanceLogTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MaintenanceLog>(
      where: where?.call(MaintenanceLog.t),
      orderBy: orderBy?.call(MaintenanceLog.t),
      orderByList: orderByList?.call(MaintenanceLog.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MaintenanceLog] matching the given query parameters.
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
  Future<MaintenanceLog?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MaintenanceLogTable>? where,
    int? offset,
    _isd.OrderByBuilder<MaintenanceLogTable>? orderBy,
    _isd.OrderByListBuilder<MaintenanceLogTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MaintenanceLog>(
      where: where?.call(MaintenanceLog.t),
      orderBy: orderBy?.call(MaintenanceLog.t),
      orderByList: orderByList?.call(MaintenanceLog.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MaintenanceLog] by its [id] or null if no such row exists.
  Future<MaintenanceLog?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MaintenanceLog>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MaintenanceLog]s in the list and returns the inserted rows.
  ///
  /// The returned [MaintenanceLog]s will have their `id` fields set.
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
  Future<List<MaintenanceLog>> insert(
    _isd.DatabaseSession session,
    List<MaintenanceLog> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MaintenanceLog>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MaintenanceLog] and returns the inserted row.
  ///
  /// The returned [MaintenanceLog] will have its `id` field set.
  Future<MaintenanceLog> insertRow(
    _isd.DatabaseSession session,
    MaintenanceLog row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<MaintenanceLog>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MaintenanceLog]s in the list and returns the resulting rows.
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
  /// The returned [MaintenanceLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MaintenanceLog>> upsert(
    _isd.DatabaseSession session,
    List<MaintenanceLog> rows, {
    required _isd.ColumnSelections<MaintenanceLogTable> conflictColumns,
    _isd.ColumnSelections<MaintenanceLogTable>? updateColumns,
    _isd.WhereExpressionBuilder<MaintenanceLogTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MaintenanceLog>(
      rows,
      conflictColumns: conflictColumns(MaintenanceLog.t),
      updateColumns: updateColumns?.call(MaintenanceLog.t),
      updateWhere: updateWhere?.call(MaintenanceLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MaintenanceLog] and returns the resulting row.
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
  /// The returned [MaintenanceLog] will have its `id` field set.
  Future<MaintenanceLog?> upsertRow(
    _isd.DatabaseSession session,
    MaintenanceLog row, {
    required _isd.ColumnSelections<MaintenanceLogTable> conflictColumns,
    _isd.ColumnSelections<MaintenanceLogTable>? updateColumns,
    _isd.WhereExpressionBuilder<MaintenanceLogTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MaintenanceLog>(
      row,
      conflictColumns: conflictColumns(MaintenanceLog.t),
      updateColumns: updateColumns?.call(MaintenanceLog.t),
      updateWhere: updateWhere?.call(MaintenanceLog.t),
      transaction: transaction,
    );
  }

  /// Updates all [MaintenanceLog]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MaintenanceLog>> update(
    _isd.DatabaseSession session,
    List<MaintenanceLog> rows, {
    _isd.ColumnSelections<MaintenanceLogTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MaintenanceLog>(
      rows,
      columns: columns?.call(MaintenanceLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MaintenanceLog]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MaintenanceLog> updateRow(
    _isd.DatabaseSession session,
    MaintenanceLog row, {
    _isd.ColumnSelections<MaintenanceLogTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<MaintenanceLog>(
      row,
      columns: columns?.call(MaintenanceLog.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MaintenanceLog] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MaintenanceLog?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<MaintenanceLogUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<MaintenanceLog>(
      id,
      columnValues: columnValues(MaintenanceLog.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MaintenanceLog]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MaintenanceLog>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<MaintenanceLogUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<MaintenanceLogTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MaintenanceLogTable>? orderBy,
    _isd.OrderByListBuilder<MaintenanceLogTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MaintenanceLog>(
      columnValues: columnValues(MaintenanceLog.t.updateTable),
      where: where(MaintenanceLog.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MaintenanceLog.t),
      orderByList: orderByList?.call(MaintenanceLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MaintenanceLog]s in the list and returns the deleted rows.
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
  Future<List<MaintenanceLog>> delete(
    _isd.DatabaseSession session,
    List<MaintenanceLog> rows, {
    _isd.OrderByBuilder<MaintenanceLogTable>? orderBy,
    _isd.OrderByListBuilder<MaintenanceLogTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MaintenanceLog>(
      rows,
      orderBy: orderBy?.call(MaintenanceLog.t),
      orderByList: orderByList?.call(MaintenanceLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MaintenanceLog].
  Future<MaintenanceLog> deleteRow(
    _isd.DatabaseSession session,
    MaintenanceLog row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MaintenanceLog>(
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
  Future<List<MaintenanceLog>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<MaintenanceLogTable> where,
    _isd.OrderByBuilder<MaintenanceLogTable>? orderBy,
    _isd.OrderByListBuilder<MaintenanceLogTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MaintenanceLog>(
      where: where(MaintenanceLog.t),
      orderBy: orderBy?.call(MaintenanceLog.t),
      orderByList: orderByList?.call(MaintenanceLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MaintenanceLogTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<MaintenanceLog>(
      where: where?.call(MaintenanceLog.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MaintenanceLog] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<MaintenanceLogTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MaintenanceLog>(
      where: where(MaintenanceLog.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
