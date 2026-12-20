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

abstract class HabitCheckIn
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  HabitCheckIn._({
    this.id,
    this.spaceId,
    required this.habitId,
    required this.dateKey,
    int? completedCount,
    bool? isFrozen,
    this.note,
    DateTime? loggedAt,
  }) : completedCount = completedCount ?? 1,
       isFrozen = isFrozen ?? false,
       loggedAt = loggedAt ?? DateTime.now();

  factory HabitCheckIn({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue habitId,
    required String dateKey,
    int? completedCount,
    bool? isFrozen,
    String? note,
    DateTime? loggedAt,
  }) = _HabitCheckInImpl;

  factory HabitCheckIn.fromJson(Map<String, dynamic> jsonSerialization) {
    return HabitCheckIn(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      habitId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['habitId'],
      ),
      dateKey: jsonSerialization['dateKey'] as String,
      completedCount: jsonSerialization['completedCount'] as int?,
      isFrozen: jsonSerialization['isFrozen'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isFrozen']),
      note: jsonSerialization['note'] as String?,
      loggedAt: jsonSerialization['loggedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['loggedAt']),
    );
  }

  static final t = HabitCheckInTable();

  static const db = HabitCheckInRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue habitId;

  String dateKey;

  int completedCount;

  bool isFrozen;

  String? note;

  DateTime loggedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [HabitCheckIn]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HabitCheckIn copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? habitId,
    String? dateKey,
    int? completedCount,
    bool? isFrozen,
    String? note,
    DateTime? loggedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HabitCheckIn',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'habitId': habitId.toJson(),
      'dateKey': dateKey,
      'completedCount': completedCount,
      'isFrozen': isFrozen,
      if (note != null) 'note': note,
      'loggedAt': loggedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HabitCheckIn',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'habitId': habitId.toJson(),
      'dateKey': dateKey,
      'completedCount': completedCount,
      'isFrozen': isFrozen,
      if (note != null) 'note': note,
      'loggedAt': loggedAt.toJson(),
    };
  }

  static HabitCheckInInclude include() {
    return HabitCheckInInclude._();
  }

  static HabitCheckInIncludeList includeList({
    _isd.WhereExpressionBuilder<HabitCheckInTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitCheckInTable>? orderBy,
    _isd.OrderByListBuilder<HabitCheckInTable>? orderByList,
    HabitCheckInInclude? include,
  }) {
    return HabitCheckInIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HabitCheckIn.t),
      orderByList: orderByList?.call(HabitCheckIn.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HabitCheckInImpl extends HabitCheckIn {
  _HabitCheckInImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue habitId,
    required String dateKey,
    int? completedCount,
    bool? isFrozen,
    String? note,
    DateTime? loggedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         habitId: habitId,
         dateKey: dateKey,
         completedCount: completedCount,
         isFrozen: isFrozen,
         note: note,
         loggedAt: loggedAt,
       );

  /// Returns a shallow copy of this [HabitCheckIn]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HabitCheckIn copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? habitId,
    String? dateKey,
    int? completedCount,
    bool? isFrozen,
    Object? note = _Undefined,
    DateTime? loggedAt,
  }) {
    return HabitCheckIn(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      habitId: habitId ?? this.habitId,
      dateKey: dateKey ?? this.dateKey,
      completedCount: completedCount ?? this.completedCount,
      isFrozen: isFrozen ?? this.isFrozen,
      note: note is String? ? note : this.note,
      loggedAt: loggedAt ?? this.loggedAt,
    );
  }
}

class HabitCheckInUpdateTable extends _isd.UpdateTable<HabitCheckInTable> {
  HabitCheckInUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> habitId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.habitId,
    value,
  );

  _isd.ColumnValue<String, String> dateKey(String value) => _isd.ColumnValue(
    table.dateKey,
    value,
  );

  _isd.ColumnValue<int, int> completedCount(int value) => _isd.ColumnValue(
    table.completedCount,
    value,
  );

  _isd.ColumnValue<bool, bool> isFrozen(bool value) => _isd.ColumnValue(
    table.isFrozen,
    value,
  );

  _isd.ColumnValue<String, String> note(String? value) => _isd.ColumnValue(
    table.note,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> loggedAt(DateTime value) =>
      _isd.ColumnValue(
        table.loggedAt,
        value,
      );
}

class HabitCheckInTable extends _isd.Table<_isc.UuidValue?> {
  HabitCheckInTable({super.tableRelation})
    : super(tableName: 'habit_check_ins') {
    updateTable = HabitCheckInUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    habitId = _isd.ColumnUuid(
      'habitId',
      this,
    );
    dateKey = _isd.ColumnString(
      'dateKey',
      this,
    );
    completedCount = _isd.ColumnInt(
      'completedCount',
      this,
      hasDefault: true,
    );
    isFrozen = _isd.ColumnBool(
      'isFrozen',
      this,
      hasDefault: true,
    );
    note = _isd.ColumnString(
      'note',
      this,
    );
    loggedAt = _isd.ColumnDateTime(
      'loggedAt',
      this,
      hasDefault: true,
    );
  }

  late final HabitCheckInUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid habitId;

  late final _isd.ColumnString dateKey;

  late final _isd.ColumnInt completedCount;

  late final _isd.ColumnBool isFrozen;

  late final _isd.ColumnString note;

  late final _isd.ColumnDateTime loggedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    habitId,
    dateKey,
    completedCount,
    isFrozen,
    note,
    loggedAt,
  ];
}

class HabitCheckInInclude extends _isd.IncludeObject {
  HabitCheckInInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => HabitCheckIn.t;
}

class HabitCheckInIncludeList extends _isd.IncludeList {
  HabitCheckInIncludeList._({
    _isd.WhereExpressionBuilder<HabitCheckInTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HabitCheckIn.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => HabitCheckIn.t;
}

class HabitCheckInRepository {
  const HabitCheckInRepository._();

  /// Returns a list of [HabitCheckIn]s matching the given query parameters.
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
  Future<List<HabitCheckIn>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitCheckInTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitCheckInTable>? orderBy,
    _isd.OrderByListBuilder<HabitCheckInTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HabitCheckIn>(
      where: where?.call(HabitCheckIn.t),
      orderBy: orderBy?.call(HabitCheckIn.t),
      orderByList: orderByList?.call(HabitCheckIn.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [HabitCheckIn]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `HabitCheckIn.t`.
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
  _ida.Stream<List<HabitCheckIn>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitCheckInTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitCheckInTable>? orderBy,
    _isd.OrderByListBuilder<HabitCheckInTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<HabitCheckIn>(
      where: where?.call(HabitCheckIn.t),
      orderBy: orderBy?.call(HabitCheckIn.t),
      orderByList: orderByList?.call(HabitCheckIn.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [HabitCheckIn] matching the given query parameters.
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
  Future<HabitCheckIn?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitCheckInTable>? where,
    int? offset,
    _isd.OrderByBuilder<HabitCheckInTable>? orderBy,
    _isd.OrderByListBuilder<HabitCheckInTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HabitCheckIn>(
      where: where?.call(HabitCheckIn.t),
      orderBy: orderBy?.call(HabitCheckIn.t),
      orderByList: orderByList?.call(HabitCheckIn.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HabitCheckIn] by its [id] or null if no such row exists.
  Future<HabitCheckIn?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HabitCheckIn>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HabitCheckIn]s in the list and returns the inserted rows.
  ///
  /// The returned [HabitCheckIn]s will have their `id` fields set.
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
  Future<List<HabitCheckIn>> insert(
    _isd.DatabaseSession session,
    List<HabitCheckIn> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<HabitCheckIn>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [HabitCheckIn] and returns the inserted row.
  ///
  /// The returned [HabitCheckIn] will have its `id` field set.
  Future<HabitCheckIn> insertRow(
    _isd.DatabaseSession session,
    HabitCheckIn row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<HabitCheckIn>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [HabitCheckIn]s in the list and returns the resulting rows.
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
  /// The returned [HabitCheckIn]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HabitCheckIn>> upsert(
    _isd.DatabaseSession session,
    List<HabitCheckIn> rows, {
    required _isd.ColumnSelections<HabitCheckInTable> conflictColumns,
    _isd.ColumnSelections<HabitCheckInTable>? updateColumns,
    _isd.WhereExpressionBuilder<HabitCheckInTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<HabitCheckIn>(
      rows,
      conflictColumns: conflictColumns(HabitCheckIn.t),
      updateColumns: updateColumns?.call(HabitCheckIn.t),
      updateWhere: updateWhere?.call(HabitCheckIn.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [HabitCheckIn] and returns the resulting row.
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
  /// The returned [HabitCheckIn] will have its `id` field set.
  Future<HabitCheckIn?> upsertRow(
    _isd.DatabaseSession session,
    HabitCheckIn row, {
    required _isd.ColumnSelections<HabitCheckInTable> conflictColumns,
    _isd.ColumnSelections<HabitCheckInTable>? updateColumns,
    _isd.WhereExpressionBuilder<HabitCheckInTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<HabitCheckIn>(
      row,
      conflictColumns: conflictColumns(HabitCheckIn.t),
      updateColumns: updateColumns?.call(HabitCheckIn.t),
      updateWhere: updateWhere?.call(HabitCheckIn.t),
      transaction: transaction,
    );
  }

  /// Updates all [HabitCheckIn]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HabitCheckIn>> update(
    _isd.DatabaseSession session,
    List<HabitCheckIn> rows, {
    _isd.ColumnSelections<HabitCheckInTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<HabitCheckIn>(
      rows,
      columns: columns?.call(HabitCheckIn.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [HabitCheckIn]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HabitCheckIn> updateRow(
    _isd.DatabaseSession session,
    HabitCheckIn row, {
    _isd.ColumnSelections<HabitCheckInTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<HabitCheckIn>(
      row,
      columns: columns?.call(HabitCheckIn.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HabitCheckIn] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HabitCheckIn?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<HabitCheckInUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<HabitCheckIn>(
      id,
      columnValues: columnValues(HabitCheckIn.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HabitCheckIn]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HabitCheckIn>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<HabitCheckInUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<HabitCheckInTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitCheckInTable>? orderBy,
    _isd.OrderByListBuilder<HabitCheckInTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<HabitCheckIn>(
      columnValues: columnValues(HabitCheckIn.t.updateTable),
      where: where(HabitCheckIn.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HabitCheckIn.t),
      orderByList: orderByList?.call(HabitCheckIn.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [HabitCheckIn]s in the list and returns the deleted rows.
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
  Future<List<HabitCheckIn>> delete(
    _isd.DatabaseSession session,
    List<HabitCheckIn> rows, {
    _isd.OrderByBuilder<HabitCheckInTable>? orderBy,
    _isd.OrderByListBuilder<HabitCheckInTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<HabitCheckIn>(
      rows,
      orderBy: orderBy?.call(HabitCheckIn.t),
      orderByList: orderByList?.call(HabitCheckIn.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [HabitCheckIn].
  Future<HabitCheckIn> deleteRow(
    _isd.DatabaseSession session,
    HabitCheckIn row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HabitCheckIn>(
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
  Future<List<HabitCheckIn>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<HabitCheckInTable> where,
    _isd.OrderByBuilder<HabitCheckInTable>? orderBy,
    _isd.OrderByListBuilder<HabitCheckInTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<HabitCheckIn>(
      where: where(HabitCheckIn.t),
      orderBy: orderBy?.call(HabitCheckIn.t),
      orderByList: orderByList?.call(HabitCheckIn.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitCheckInTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<HabitCheckIn>(
      where: where?.call(HabitCheckIn.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HabitCheckIn] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<HabitCheckInTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HabitCheckIn>(
      where: where(HabitCheckIn.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
