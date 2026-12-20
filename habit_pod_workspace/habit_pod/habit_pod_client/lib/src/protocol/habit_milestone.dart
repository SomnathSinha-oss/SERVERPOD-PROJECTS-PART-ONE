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

abstract class HabitMilestone
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  HabitMilestone._({
    this.id,
    this.spaceId,
    required this.habitId,
    required this.milestoneType,
    DateTime? achievedAt,
  }) : achievedAt = achievedAt ?? DateTime.now();

  factory HabitMilestone({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue habitId,
    required String milestoneType,
    DateTime? achievedAt,
  }) = _HabitMilestoneImpl;

  factory HabitMilestone.fromJson(Map<String, dynamic> jsonSerialization) {
    return HabitMilestone(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      habitId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['habitId'],
      ),
      milestoneType: jsonSerialization['milestoneType'] as String,
      achievedAt: jsonSerialization['achievedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['achievedAt'],
            ),
    );
  }

  static final t = HabitMilestoneTable();

  static const db = HabitMilestoneRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue habitId;

  String milestoneType;

  DateTime achievedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [HabitMilestone]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HabitMilestone copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? habitId,
    String? milestoneType,
    DateTime? achievedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HabitMilestone',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'habitId': habitId.toJson(),
      'milestoneType': milestoneType,
      'achievedAt': achievedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HabitMilestone',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'habitId': habitId.toJson(),
      'milestoneType': milestoneType,
      'achievedAt': achievedAt.toJson(),
    };
  }

  static HabitMilestoneInclude include() {
    return HabitMilestoneInclude._();
  }

  static HabitMilestoneIncludeList includeList({
    _isd.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _isd.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    HabitMilestoneInclude? include,
  }) {
    return HabitMilestoneIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HabitMilestone.t),
      orderByList: orderByList?.call(HabitMilestone.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HabitMilestoneImpl extends HabitMilestone {
  _HabitMilestoneImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue habitId,
    required String milestoneType,
    DateTime? achievedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         habitId: habitId,
         milestoneType: milestoneType,
         achievedAt: achievedAt,
       );

  /// Returns a shallow copy of this [HabitMilestone]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HabitMilestone copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? habitId,
    String? milestoneType,
    DateTime? achievedAt,
  }) {
    return HabitMilestone(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      habitId: habitId ?? this.habitId,
      milestoneType: milestoneType ?? this.milestoneType,
      achievedAt: achievedAt ?? this.achievedAt,
    );
  }
}

class HabitMilestoneUpdateTable extends _isd.UpdateTable<HabitMilestoneTable> {
  HabitMilestoneUpdateTable(super.table);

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

  _isd.ColumnValue<String, String> milestoneType(String value) =>
      _isd.ColumnValue(
        table.milestoneType,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> achievedAt(DateTime value) =>
      _isd.ColumnValue(
        table.achievedAt,
        value,
      );
}

class HabitMilestoneTable extends _isd.Table<_isc.UuidValue?> {
  HabitMilestoneTable({super.tableRelation})
    : super(tableName: 'habit_milestones') {
    updateTable = HabitMilestoneUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    habitId = _isd.ColumnUuid(
      'habitId',
      this,
    );
    milestoneType = _isd.ColumnString(
      'milestoneType',
      this,
    );
    achievedAt = _isd.ColumnDateTime(
      'achievedAt',
      this,
      hasDefault: true,
    );
  }

  late final HabitMilestoneUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid habitId;

  late final _isd.ColumnString milestoneType;

  late final _isd.ColumnDateTime achievedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    habitId,
    milestoneType,
    achievedAt,
  ];
}

class HabitMilestoneInclude extends _isd.IncludeObject {
  HabitMilestoneInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => HabitMilestone.t;
}

class HabitMilestoneIncludeList extends _isd.IncludeList {
  HabitMilestoneIncludeList._({
    _isd.WhereExpressionBuilder<HabitMilestoneTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HabitMilestone.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => HabitMilestone.t;
}

class HabitMilestoneRepository {
  const HabitMilestoneRepository._();

  /// Returns a list of [HabitMilestone]s matching the given query parameters.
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
  Future<List<HabitMilestone>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _isd.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HabitMilestone>(
      where: where?.call(HabitMilestone.t),
      orderBy: orderBy?.call(HabitMilestone.t),
      orderByList: orderByList?.call(HabitMilestone.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [HabitMilestone]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `HabitMilestone.t`.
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
  _ida.Stream<List<HabitMilestone>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _isd.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<HabitMilestone>(
      where: where?.call(HabitMilestone.t),
      orderBy: orderBy?.call(HabitMilestone.t),
      orderByList: orderByList?.call(HabitMilestone.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [HabitMilestone] matching the given query parameters.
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
  Future<HabitMilestone?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? offset,
    _isd.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _isd.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HabitMilestone>(
      where: where?.call(HabitMilestone.t),
      orderBy: orderBy?.call(HabitMilestone.t),
      orderByList: orderByList?.call(HabitMilestone.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HabitMilestone] by its [id] or null if no such row exists.
  Future<HabitMilestone?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HabitMilestone>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HabitMilestone]s in the list and returns the inserted rows.
  ///
  /// The returned [HabitMilestone]s will have their `id` fields set.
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
  Future<List<HabitMilestone>> insert(
    _isd.DatabaseSession session,
    List<HabitMilestone> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<HabitMilestone>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [HabitMilestone] and returns the inserted row.
  ///
  /// The returned [HabitMilestone] will have its `id` field set.
  Future<HabitMilestone> insertRow(
    _isd.DatabaseSession session,
    HabitMilestone row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<HabitMilestone>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [HabitMilestone]s in the list and returns the resulting rows.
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
  /// The returned [HabitMilestone]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HabitMilestone>> upsert(
    _isd.DatabaseSession session,
    List<HabitMilestone> rows, {
    required _isd.ColumnSelections<HabitMilestoneTable> conflictColumns,
    _isd.ColumnSelections<HabitMilestoneTable>? updateColumns,
    _isd.WhereExpressionBuilder<HabitMilestoneTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<HabitMilestone>(
      rows,
      conflictColumns: conflictColumns(HabitMilestone.t),
      updateColumns: updateColumns?.call(HabitMilestone.t),
      updateWhere: updateWhere?.call(HabitMilestone.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [HabitMilestone] and returns the resulting row.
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
  /// The returned [HabitMilestone] will have its `id` field set.
  Future<HabitMilestone?> upsertRow(
    _isd.DatabaseSession session,
    HabitMilestone row, {
    required _isd.ColumnSelections<HabitMilestoneTable> conflictColumns,
    _isd.ColumnSelections<HabitMilestoneTable>? updateColumns,
    _isd.WhereExpressionBuilder<HabitMilestoneTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<HabitMilestone>(
      row,
      conflictColumns: conflictColumns(HabitMilestone.t),
      updateColumns: updateColumns?.call(HabitMilestone.t),
      updateWhere: updateWhere?.call(HabitMilestone.t),
      transaction: transaction,
    );
  }

  /// Updates all [HabitMilestone]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HabitMilestone>> update(
    _isd.DatabaseSession session,
    List<HabitMilestone> rows, {
    _isd.ColumnSelections<HabitMilestoneTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<HabitMilestone>(
      rows,
      columns: columns?.call(HabitMilestone.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [HabitMilestone]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HabitMilestone> updateRow(
    _isd.DatabaseSession session,
    HabitMilestone row, {
    _isd.ColumnSelections<HabitMilestoneTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<HabitMilestone>(
      row,
      columns: columns?.call(HabitMilestone.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HabitMilestone] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HabitMilestone?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<HabitMilestoneUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<HabitMilestone>(
      id,
      columnValues: columnValues(HabitMilestone.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HabitMilestone]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HabitMilestone>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<HabitMilestoneUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<HabitMilestoneTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _isd.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<HabitMilestone>(
      columnValues: columnValues(HabitMilestone.t.updateTable),
      where: where(HabitMilestone.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HabitMilestone.t),
      orderByList: orderByList?.call(HabitMilestone.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [HabitMilestone]s in the list and returns the deleted rows.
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
  Future<List<HabitMilestone>> delete(
    _isd.DatabaseSession session,
    List<HabitMilestone> rows, {
    _isd.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _isd.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<HabitMilestone>(
      rows,
      orderBy: orderBy?.call(HabitMilestone.t),
      orderByList: orderByList?.call(HabitMilestone.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [HabitMilestone].
  Future<HabitMilestone> deleteRow(
    _isd.DatabaseSession session,
    HabitMilestone row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HabitMilestone>(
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
  Future<List<HabitMilestone>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<HabitMilestoneTable> where,
    _isd.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _isd.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<HabitMilestone>(
      where: where(HabitMilestone.t),
      orderBy: orderBy?.call(HabitMilestone.t),
      orderByList: orderByList?.call(HabitMilestone.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<HabitMilestone>(
      where: where?.call(HabitMilestone.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HabitMilestone] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<HabitMilestoneTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HabitMilestone>(
      where: where(HabitMilestone.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
