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

/// A synced expense-sharing group (e.g., trip, household, or event).
abstract class ExpenseGroup
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  ExpenseGroup._({
    this.id,
    this.spaceId,
    required this.name,
    String? currencyCode,
    this.iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : currencyCode = currencyCode ?? 'INR',
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory ExpenseGroup({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    String? currencyCode,
    String? iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ExpenseGroupImpl;

  factory ExpenseGroup.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExpenseGroup(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      currencyCode: jsonSerialization['currencyCode'] as String?,
      iconName: jsonSerialization['iconName'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = ExpenseGroupTable();

  static const db = ExpenseGroupRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String name;

  String currencyCode;

  String? iconName;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [ExpenseGroup]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ExpenseGroup copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    String? currencyCode,
    String? iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExpenseGroup',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'currencyCode': currencyCode,
      if (iconName != null) 'iconName': iconName,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExpenseGroup',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'currencyCode': currencyCode,
      if (iconName != null) 'iconName': iconName,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static ExpenseGroupInclude include() {
    return ExpenseGroupInclude._();
  }

  static ExpenseGroupIncludeList includeList({
    _isd.WhereExpressionBuilder<ExpenseGroupTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseGroupTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseGroupTable>? orderByList,
    ExpenseGroupInclude? include,
  }) {
    return ExpenseGroupIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExpenseGroup.t),
      orderByList: orderByList?.call(ExpenseGroup.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseGroupImpl extends ExpenseGroup {
  _ExpenseGroupImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    String? currencyCode,
    String? iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         currencyCode: currencyCode,
         iconName: iconName,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [ExpenseGroup]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ExpenseGroup copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    String? currencyCode,
    Object? iconName = _Undefined,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExpenseGroup(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      currencyCode: currencyCode ?? this.currencyCode,
      iconName: iconName is String? ? iconName : this.iconName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ExpenseGroupUpdateTable extends _isd.UpdateTable<ExpenseGroupTable> {
  ExpenseGroupUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<String, String> currencyCode(String value) =>
      _isd.ColumnValue(
        table.currencyCode,
        value,
      );

  _isd.ColumnValue<String, String> iconName(String? value) => _isd.ColumnValue(
    table.iconName,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _isd.ColumnValue(
        table.createdAt,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class ExpenseGroupTable extends _isd.Table<_isc.UuidValue?> {
  ExpenseGroupTable({super.tableRelation})
    : super(tableName: 'expense_groups') {
    updateTable = ExpenseGroupUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    currencyCode = _isd.ColumnString(
      'currencyCode',
      this,
      hasDefault: true,
    );
    iconName = _isd.ColumnString(
      'iconName',
      this,
    );
    createdAt = _isd.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final ExpenseGroupUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString name;

  late final _isd.ColumnString currencyCode;

  late final _isd.ColumnString iconName;

  late final _isd.ColumnDateTime createdAt;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    currencyCode,
    iconName,
    createdAt,
    updatedAt,
  ];
}

class ExpenseGroupInclude extends _isd.IncludeObject {
  ExpenseGroupInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => ExpenseGroup.t;
}

class ExpenseGroupIncludeList extends _isd.IncludeList {
  ExpenseGroupIncludeList._({
    _isd.WhereExpressionBuilder<ExpenseGroupTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ExpenseGroup.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => ExpenseGroup.t;
}

class ExpenseGroupRepository {
  const ExpenseGroupRepository._();

  /// Returns a list of [ExpenseGroup]s matching the given query parameters.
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
  Future<List<ExpenseGroup>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseGroupTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseGroupTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseGroupTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ExpenseGroup>(
      where: where?.call(ExpenseGroup.t),
      orderBy: orderBy?.call(ExpenseGroup.t),
      orderByList: orderByList?.call(ExpenseGroup.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ExpenseGroup]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ExpenseGroup.t`.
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
  _ida.Stream<List<ExpenseGroup>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseGroupTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseGroupTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseGroupTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ExpenseGroup>(
      where: where?.call(ExpenseGroup.t),
      orderBy: orderBy?.call(ExpenseGroup.t),
      orderByList: orderByList?.call(ExpenseGroup.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ExpenseGroup] matching the given query parameters.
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
  Future<ExpenseGroup?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseGroupTable>? where,
    int? offset,
    _isd.OrderByBuilder<ExpenseGroupTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseGroupTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ExpenseGroup>(
      where: where?.call(ExpenseGroup.t),
      orderBy: orderBy?.call(ExpenseGroup.t),
      orderByList: orderByList?.call(ExpenseGroup.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ExpenseGroup] by its [id] or null if no such row exists.
  Future<ExpenseGroup?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ExpenseGroup>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ExpenseGroup]s in the list and returns the inserted rows.
  ///
  /// The returned [ExpenseGroup]s will have their `id` fields set.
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
  Future<List<ExpenseGroup>> insert(
    _isd.DatabaseSession session,
    List<ExpenseGroup> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ExpenseGroup>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ExpenseGroup] and returns the inserted row.
  ///
  /// The returned [ExpenseGroup] will have its `id` field set.
  Future<ExpenseGroup> insertRow(
    _isd.DatabaseSession session,
    ExpenseGroup row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<ExpenseGroup>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ExpenseGroup]s in the list and returns the resulting rows.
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
  /// The returned [ExpenseGroup]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseGroup>> upsert(
    _isd.DatabaseSession session,
    List<ExpenseGroup> rows, {
    required _isd.ColumnSelections<ExpenseGroupTable> conflictColumns,
    _isd.ColumnSelections<ExpenseGroupTable>? updateColumns,
    _isd.WhereExpressionBuilder<ExpenseGroupTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ExpenseGroup>(
      rows,
      conflictColumns: conflictColumns(ExpenseGroup.t),
      updateColumns: updateColumns?.call(ExpenseGroup.t),
      updateWhere: updateWhere?.call(ExpenseGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ExpenseGroup] and returns the resulting row.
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
  /// The returned [ExpenseGroup] will have its `id` field set.
  Future<ExpenseGroup?> upsertRow(
    _isd.DatabaseSession session,
    ExpenseGroup row, {
    required _isd.ColumnSelections<ExpenseGroupTable> conflictColumns,
    _isd.ColumnSelections<ExpenseGroupTable>? updateColumns,
    _isd.WhereExpressionBuilder<ExpenseGroupTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ExpenseGroup>(
      row,
      conflictColumns: conflictColumns(ExpenseGroup.t),
      updateColumns: updateColumns?.call(ExpenseGroup.t),
      updateWhere: updateWhere?.call(ExpenseGroup.t),
      transaction: transaction,
    );
  }

  /// Updates all [ExpenseGroup]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseGroup>> update(
    _isd.DatabaseSession session,
    List<ExpenseGroup> rows, {
    _isd.ColumnSelections<ExpenseGroupTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ExpenseGroup>(
      rows,
      columns: columns?.call(ExpenseGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ExpenseGroup]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ExpenseGroup> updateRow(
    _isd.DatabaseSession session,
    ExpenseGroup row, {
    _isd.ColumnSelections<ExpenseGroupTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<ExpenseGroup>(
      row,
      columns: columns?.call(ExpenseGroup.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ExpenseGroup] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ExpenseGroup?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<ExpenseGroupUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<ExpenseGroup>(
      id,
      columnValues: columnValues(ExpenseGroup.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ExpenseGroup]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExpenseGroup>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<ExpenseGroupUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<ExpenseGroupTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseGroupTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseGroupTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ExpenseGroup>(
      columnValues: columnValues(ExpenseGroup.t.updateTable),
      where: where(ExpenseGroup.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExpenseGroup.t),
      orderByList: orderByList?.call(ExpenseGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ExpenseGroup]s in the list and returns the deleted rows.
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
  Future<List<ExpenseGroup>> delete(
    _isd.DatabaseSession session,
    List<ExpenseGroup> rows, {
    _isd.OrderByBuilder<ExpenseGroupTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseGroupTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ExpenseGroup>(
      rows,
      orderBy: orderBy?.call(ExpenseGroup.t),
      orderByList: orderByList?.call(ExpenseGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ExpenseGroup].
  Future<ExpenseGroup> deleteRow(
    _isd.DatabaseSession session,
    ExpenseGroup row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ExpenseGroup>(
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
  Future<List<ExpenseGroup>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ExpenseGroupTable> where,
    _isd.OrderByBuilder<ExpenseGroupTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseGroupTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ExpenseGroup>(
      where: where(ExpenseGroup.t),
      orderBy: orderBy?.call(ExpenseGroup.t),
      orderByList: orderByList?.call(ExpenseGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseGroupTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<ExpenseGroup>(
      where: where?.call(ExpenseGroup.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ExpenseGroup] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ExpenseGroupTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ExpenseGroup>(
      where: where(ExpenseGroup.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
