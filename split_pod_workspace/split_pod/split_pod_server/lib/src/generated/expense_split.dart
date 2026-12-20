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

/// A single member's share of an expense.
/// Note: In Serverpod 4.2 offline sync, unique indexes cannot consist solely of
/// non-nullable foreign keys + spaceId (no renameable column for conflict repair).
/// Use a non-unique index for lookups and derive the row `id` via UUIDv5
/// (e.g. `Uuid().v5obj(expenseId.uuid, 'member:${memberId.uuid}')`) to deduplicate.
abstract class ExpenseSplit
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  ExpenseSplit._({
    this.id,
    this.spaceId,
    required this.expenseId,
    required this.memberId,
    required this.owedCents,
    this.shareValue,
  });

  factory ExpenseSplit({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue expenseId,
    required _is.UuidValue memberId,
    required int owedCents,
    double? shareValue,
  }) = _ExpenseSplitImpl;

  factory ExpenseSplit.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExpenseSplit(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      expenseId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['expenseId'],
      ),
      memberId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['memberId'],
      ),
      owedCents: jsonSerialization['owedCents'] as int,
      shareValue: (jsonSerialization['shareValue'] as num?)?.toDouble(),
    );
  }

  static final t = ExpenseSplitTable();

  static const db = ExpenseSplitRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _is.UuidValue expenseId;

  _is.UuidValue memberId;

  int owedCents;

  double? shareValue;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [ExpenseSplit]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ExpenseSplit copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    _is.UuidValue? expenseId,
    _is.UuidValue? memberId,
    int? owedCents,
    double? shareValue,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExpenseSplit',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'expenseId': expenseId.toJson(),
      'memberId': memberId.toJson(),
      'owedCents': owedCents,
      if (shareValue != null) 'shareValue': shareValue,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExpenseSplit',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'expenseId': expenseId.toJson(),
      'memberId': memberId.toJson(),
      'owedCents': owedCents,
      if (shareValue != null) 'shareValue': shareValue,
    };
  }

  static ExpenseSplitInclude include() {
    return ExpenseSplitInclude._();
  }

  static ExpenseSplitIncludeList includeList({
    _is.WhereExpressionBuilder<ExpenseSplitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExpenseSplitTable>? orderBy,
    _is.OrderByListBuilder<ExpenseSplitTable>? orderByList,
    ExpenseSplitInclude? include,
  }) {
    return ExpenseSplitIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExpenseSplit.t),
      orderByList: orderByList?.call(ExpenseSplit.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseSplitImpl extends ExpenseSplit {
  _ExpenseSplitImpl({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue expenseId,
    required _is.UuidValue memberId,
    required int owedCents,
    double? shareValue,
  }) : super._(
         id: id,
         spaceId: spaceId,
         expenseId: expenseId,
         memberId: memberId,
         owedCents: owedCents,
         shareValue: shareValue,
       );

  /// Returns a shallow copy of this [ExpenseSplit]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ExpenseSplit copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _is.UuidValue? expenseId,
    _is.UuidValue? memberId,
    int? owedCents,
    Object? shareValue = _Undefined,
  }) {
    return ExpenseSplit(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      expenseId: expenseId ?? this.expenseId,
      memberId: memberId ?? this.memberId,
      owedCents: owedCents ?? this.owedCents,
      shareValue: shareValue is double? ? shareValue : this.shareValue,
    );
  }
}

class ExpenseSplitUpdateTable extends _is.UpdateTable<ExpenseSplitTable> {
  ExpenseSplitUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> expenseId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.expenseId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> memberId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.memberId,
        value,
      );

  _is.ColumnValue<int, int> owedCents(int value) => _is.ColumnValue(
    table.owedCents,
    value,
  );

  _is.ColumnValue<double, double> shareValue(double? value) => _is.ColumnValue(
    table.shareValue,
    value,
  );
}

class ExpenseSplitTable extends _is.Table<_is.UuidValue?> {
  ExpenseSplitTable({super.tableRelation})
    : super(tableName: 'expense_splits') {
    updateTable = ExpenseSplitUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    expenseId = _is.ColumnUuid(
      'expenseId',
      this,
    );
    memberId = _is.ColumnUuid(
      'memberId',
      this,
    );
    owedCents = _is.ColumnInt(
      'owedCents',
      this,
    );
    shareValue = _is.ColumnDouble(
      'shareValue',
      this,
    );
  }

  late final ExpenseSplitUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnUuid expenseId;

  late final _is.ColumnUuid memberId;

  late final _is.ColumnInt owedCents;

  late final _is.ColumnDouble shareValue;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    expenseId,
    memberId,
    owedCents,
    shareValue,
  ];
}

class ExpenseSplitInclude extends _is.IncludeObject {
  ExpenseSplitInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => ExpenseSplit.t;
}

class ExpenseSplitIncludeList extends _is.IncludeList {
  ExpenseSplitIncludeList._({
    _is.WhereExpressionBuilder<ExpenseSplitTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ExpenseSplit.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => ExpenseSplit.t;
}

class ExpenseSplitRepository {
  const ExpenseSplitRepository._();

  /// Returns a list of [ExpenseSplit]s matching the given query parameters.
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
  Future<List<ExpenseSplit>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExpenseSplitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExpenseSplitTable>? orderBy,
    _is.OrderByListBuilder<ExpenseSplitTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ExpenseSplit>(
      where: where?.call(ExpenseSplit.t),
      orderBy: orderBy?.call(ExpenseSplit.t),
      orderByList: orderByList?.call(ExpenseSplit.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ExpenseSplit]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ExpenseSplit.t`.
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
  _ida.Stream<List<ExpenseSplit>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExpenseSplitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExpenseSplitTable>? orderBy,
    _is.OrderByListBuilder<ExpenseSplitTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ExpenseSplit>(
      where: where?.call(ExpenseSplit.t),
      orderBy: orderBy?.call(ExpenseSplit.t),
      orderByList: orderByList?.call(ExpenseSplit.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ExpenseSplit] matching the given query parameters.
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
  Future<ExpenseSplit?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExpenseSplitTable>? where,
    int? offset,
    _is.OrderByBuilder<ExpenseSplitTable>? orderBy,
    _is.OrderByListBuilder<ExpenseSplitTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ExpenseSplit>(
      where: where?.call(ExpenseSplit.t),
      orderBy: orderBy?.call(ExpenseSplit.t),
      orderByList: orderByList?.call(ExpenseSplit.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ExpenseSplit] by its [id] or null if no such row exists.
  Future<ExpenseSplit?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ExpenseSplit>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ExpenseSplit]s in the list and returns the inserted rows.
  ///
  /// The returned [ExpenseSplit]s will have their `id` fields set.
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
  Future<List<ExpenseSplit>> insert(
    _is.DatabaseSession session,
    List<ExpenseSplit> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ExpenseSplit>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ExpenseSplit] and returns the inserted row.
  ///
  /// The returned [ExpenseSplit] will have its `id` field set.
  Future<ExpenseSplit> insertRow(
    _is.DatabaseSession session,
    ExpenseSplit row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ExpenseSplit>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ExpenseSplit]s in the list and returns the resulting rows.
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
  /// The returned [ExpenseSplit]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseSplit>> upsert(
    _is.DatabaseSession session,
    List<ExpenseSplit> rows, {
    required _is.ColumnSelections<ExpenseSplitTable> conflictColumns,
    _is.ColumnSelections<ExpenseSplitTable>? updateColumns,
    _is.WhereExpressionBuilder<ExpenseSplitTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ExpenseSplit>(
      rows,
      conflictColumns: conflictColumns(ExpenseSplit.t),
      updateColumns: updateColumns?.call(ExpenseSplit.t),
      updateWhere: updateWhere?.call(ExpenseSplit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ExpenseSplit] and returns the resulting row.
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
  /// The returned [ExpenseSplit] will have its `id` field set.
  Future<ExpenseSplit?> upsertRow(
    _is.DatabaseSession session,
    ExpenseSplit row, {
    required _is.ColumnSelections<ExpenseSplitTable> conflictColumns,
    _is.ColumnSelections<ExpenseSplitTable>? updateColumns,
    _is.WhereExpressionBuilder<ExpenseSplitTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ExpenseSplit>(
      row,
      conflictColumns: conflictColumns(ExpenseSplit.t),
      updateColumns: updateColumns?.call(ExpenseSplit.t),
      updateWhere: updateWhere?.call(ExpenseSplit.t),
      transaction: transaction,
    );
  }

  /// Updates all [ExpenseSplit]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseSplit>> update(
    _is.DatabaseSession session,
    List<ExpenseSplit> rows, {
    _is.ColumnSelections<ExpenseSplitTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ExpenseSplit>(
      rows,
      columns: columns?.call(ExpenseSplit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ExpenseSplit]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ExpenseSplit> updateRow(
    _is.DatabaseSession session,
    ExpenseSplit row, {
    _is.ColumnSelections<ExpenseSplitTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ExpenseSplit>(
      row,
      columns: columns?.call(ExpenseSplit.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ExpenseSplit] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ExpenseSplit?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<ExpenseSplitUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ExpenseSplit>(
      id,
      columnValues: columnValues(ExpenseSplit.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ExpenseSplit]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseSplit>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ExpenseSplitUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ExpenseSplitTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExpenseSplitTable>? orderBy,
    _is.OrderByListBuilder<ExpenseSplitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ExpenseSplit>(
      columnValues: columnValues(ExpenseSplit.t.updateTable),
      where: where(ExpenseSplit.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExpenseSplit.t),
      orderByList: orderByList?.call(ExpenseSplit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ExpenseSplit]s in the list and returns the deleted rows.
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
  Future<List<ExpenseSplit>> delete(
    _is.DatabaseSession session,
    List<ExpenseSplit> rows, {
    _is.OrderByBuilder<ExpenseSplitTable>? orderBy,
    _is.OrderByListBuilder<ExpenseSplitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ExpenseSplit>(
      rows,
      orderBy: orderBy?.call(ExpenseSplit.t),
      orderByList: orderByList?.call(ExpenseSplit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ExpenseSplit].
  Future<ExpenseSplit> deleteRow(
    _is.DatabaseSession session,
    ExpenseSplit row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ExpenseSplit>(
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
  Future<List<ExpenseSplit>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExpenseSplitTable> where,
    _is.OrderByBuilder<ExpenseSplitTable>? orderBy,
    _is.OrderByListBuilder<ExpenseSplitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ExpenseSplit>(
      where: where(ExpenseSplit.t),
      orderBy: orderBy?.call(ExpenseSplit.t),
      orderByList: orderByList?.call(ExpenseSplit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExpenseSplitTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ExpenseSplit>(
      where: where?.call(ExpenseSplit.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ExpenseSplit] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExpenseSplitTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ExpenseSplit>(
      where: where(ExpenseSplit.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
