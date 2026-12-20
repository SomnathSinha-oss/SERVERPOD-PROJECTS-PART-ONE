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

abstract class HabitMilestone
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  HabitMilestone._({
    this.id,
    this.spaceId,
    required this.habitId,
    required this.milestoneType,
    DateTime? achievedAt,
  }) : achievedAt = achievedAt ?? DateTime.now();

  factory HabitMilestone({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue habitId,
    required String milestoneType,
    DateTime? achievedAt,
  }) = _HabitMilestoneImpl;

  factory HabitMilestone.fromJson(Map<String, dynamic> jsonSerialization) {
    return HabitMilestone(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      habitId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['habitId'],
      ),
      milestoneType: jsonSerialization['milestoneType'] as String,
      achievedAt: jsonSerialization['achievedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['achievedAt']),
    );
  }

  static final t = HabitMilestoneTable();

  static const db = HabitMilestoneRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _is.UuidValue habitId;

  String milestoneType;

  DateTime achievedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [HabitMilestone]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  HabitMilestone copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    _is.UuidValue? habitId,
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
    _is.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _is.OrderByListBuilder<HabitMilestoneTable>? orderByList,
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
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HabitMilestoneImpl extends HabitMilestone {
  _HabitMilestoneImpl({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue habitId,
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
  @_is.useResult
  @override
  HabitMilestone copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _is.UuidValue? habitId,
    String? milestoneType,
    DateTime? achievedAt,
  }) {
    return HabitMilestone(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      habitId: habitId ?? this.habitId,
      milestoneType: milestoneType ?? this.milestoneType,
      achievedAt: achievedAt ?? this.achievedAt,
    );
  }
}

class HabitMilestoneUpdateTable extends _is.UpdateTable<HabitMilestoneTable> {
  HabitMilestoneUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> habitId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.habitId,
        value,
      );

  _is.ColumnValue<String, String> milestoneType(String value) =>
      _is.ColumnValue(
        table.milestoneType,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> achievedAt(DateTime value) =>
      _is.ColumnValue(
        table.achievedAt,
        value,
      );
}

class HabitMilestoneTable extends _is.Table<_is.UuidValue?> {
  HabitMilestoneTable({super.tableRelation})
    : super(tableName: 'habit_milestones') {
    updateTable = HabitMilestoneUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    habitId = _is.ColumnUuid(
      'habitId',
      this,
    );
    milestoneType = _is.ColumnString(
      'milestoneType',
      this,
    );
    achievedAt = _is.ColumnDateTime(
      'achievedAt',
      this,
      hasDefault: true,
    );
  }

  late final HabitMilestoneUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnUuid habitId;

  late final _is.ColumnString milestoneType;

  late final _is.ColumnDateTime achievedAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    habitId,
    milestoneType,
    achievedAt,
  ];
}

class HabitMilestoneInclude extends _is.IncludeObject {
  HabitMilestoneInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => HabitMilestone.t;
}

class HabitMilestoneIncludeList extends _is.IncludeList {
  HabitMilestoneIncludeList._({
    _is.WhereExpressionBuilder<HabitMilestoneTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HabitMilestone.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => HabitMilestone.t;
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _is.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _is.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? offset,
    _is.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _is.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session,
    List<HabitMilestone> rows, {
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    HabitMilestone row, {
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    List<HabitMilestone> rows, {
    required _is.ColumnSelections<HabitMilestoneTable> conflictColumns,
    _is.ColumnSelections<HabitMilestoneTable>? updateColumns,
    _is.WhereExpressionBuilder<HabitMilestoneTable>? updateWhere,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    HabitMilestone row, {
    required _is.ColumnSelections<HabitMilestoneTable> conflictColumns,
    _is.ColumnSelections<HabitMilestoneTable>? updateColumns,
    _is.WhereExpressionBuilder<HabitMilestoneTable>? updateWhere,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    List<HabitMilestone> rows, {
    _is.ColumnSelections<HabitMilestoneTable>? columns,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    HabitMilestone row, {
    _is.ColumnSelections<HabitMilestoneTable>? columns,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<HabitMilestoneUpdateTable> columnValues,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<HabitMilestoneUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<HabitMilestoneTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _is.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    List<HabitMilestone> rows, {
    _is.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _is.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    HabitMilestone row, {
    _is.Transaction? transaction,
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
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HabitMilestoneTable> where,
    _is.OrderByBuilder<HabitMilestoneTable>? orderBy,
    _is.OrderByListBuilder<HabitMilestoneTable>? orderByList,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HabitMilestoneTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<HabitMilestone>(
      where: where?.call(HabitMilestone.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HabitMilestone] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HabitMilestoneTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HabitMilestone>(
      where: where(HabitMilestone.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
