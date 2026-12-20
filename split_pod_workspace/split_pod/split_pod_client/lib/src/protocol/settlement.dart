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

/// A recorded settlement payment between two members in a group.
abstract class Settlement
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Settlement._({
    this.id,
    this.spaceId,
    required this.groupId,
    required this.fromMemberId,
    required this.toMemberId,
    required this.amountCents,
    this.note,
    DateTime? settledAt,
  }) : settledAt = settledAt ?? DateTime.now();

  factory Settlement({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue groupId,
    required _isc.UuidValue fromMemberId,
    required _isc.UuidValue toMemberId,
    required int amountCents,
    String? note,
    DateTime? settledAt,
  }) = _SettlementImpl;

  factory Settlement.fromJson(Map<String, dynamic> jsonSerialization) {
    return Settlement(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      groupId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['groupId'],
      ),
      fromMemberId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['fromMemberId'],
      ),
      toMemberId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['toMemberId'],
      ),
      amountCents: jsonSerialization['amountCents'] as int,
      note: jsonSerialization['note'] as String?,
      settledAt: jsonSerialization['settledAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['settledAt']),
    );
  }

  static final t = SettlementTable();

  static const db = SettlementRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue groupId;

  _isc.UuidValue fromMemberId;

  _isc.UuidValue toMemberId;

  int amountCents;

  String? note;

  DateTime settledAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Settlement]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Settlement copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? groupId,
    _isc.UuidValue? fromMemberId,
    _isc.UuidValue? toMemberId,
    int? amountCents,
    String? note,
    DateTime? settledAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Settlement',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'groupId': groupId.toJson(),
      'fromMemberId': fromMemberId.toJson(),
      'toMemberId': toMemberId.toJson(),
      'amountCents': amountCents,
      if (note != null) 'note': note,
      'settledAt': settledAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Settlement',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'groupId': groupId.toJson(),
      'fromMemberId': fromMemberId.toJson(),
      'toMemberId': toMemberId.toJson(),
      'amountCents': amountCents,
      if (note != null) 'note': note,
      'settledAt': settledAt.toJson(),
    };
  }

  static SettlementInclude include() {
    return SettlementInclude._();
  }

  static SettlementIncludeList includeList({
    _isd.WhereExpressionBuilder<SettlementTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SettlementTable>? orderBy,
    _isd.OrderByListBuilder<SettlementTable>? orderByList,
    SettlementInclude? include,
  }) {
    return SettlementIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SettlementImpl extends Settlement {
  _SettlementImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue groupId,
    required _isc.UuidValue fromMemberId,
    required _isc.UuidValue toMemberId,
    required int amountCents,
    String? note,
    DateTime? settledAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         groupId: groupId,
         fromMemberId: fromMemberId,
         toMemberId: toMemberId,
         amountCents: amountCents,
         note: note,
         settledAt: settledAt,
       );

  /// Returns a shallow copy of this [Settlement]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Settlement copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? groupId,
    _isc.UuidValue? fromMemberId,
    _isc.UuidValue? toMemberId,
    int? amountCents,
    Object? note = _Undefined,
    DateTime? settledAt,
  }) {
    return Settlement(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      groupId: groupId ?? this.groupId,
      fromMemberId: fromMemberId ?? this.fromMemberId,
      toMemberId: toMemberId ?? this.toMemberId,
      amountCents: amountCents ?? this.amountCents,
      note: note is String? ? note : this.note,
      settledAt: settledAt ?? this.settledAt,
    );
  }
}

class SettlementUpdateTable extends _isd.UpdateTable<SettlementTable> {
  SettlementUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> groupId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.groupId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> fromMemberId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.fromMemberId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> toMemberId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.toMemberId,
    value,
  );

  _isd.ColumnValue<int, int> amountCents(int value) => _isd.ColumnValue(
    table.amountCents,
    value,
  );

  _isd.ColumnValue<String, String> note(String? value) => _isd.ColumnValue(
    table.note,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> settledAt(DateTime value) =>
      _isd.ColumnValue(
        table.settledAt,
        value,
      );
}

class SettlementTable extends _isd.Table<_isc.UuidValue?> {
  SettlementTable({super.tableRelation}) : super(tableName: 'settlements') {
    updateTable = SettlementUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    groupId = _isd.ColumnUuid(
      'groupId',
      this,
    );
    fromMemberId = _isd.ColumnUuid(
      'fromMemberId',
      this,
    );
    toMemberId = _isd.ColumnUuid(
      'toMemberId',
      this,
    );
    amountCents = _isd.ColumnInt(
      'amountCents',
      this,
    );
    note = _isd.ColumnString(
      'note',
      this,
    );
    settledAt = _isd.ColumnDateTime(
      'settledAt',
      this,
      hasDefault: true,
    );
  }

  late final SettlementUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid groupId;

  late final _isd.ColumnUuid fromMemberId;

  late final _isd.ColumnUuid toMemberId;

  late final _isd.ColumnInt amountCents;

  late final _isd.ColumnString note;

  late final _isd.ColumnDateTime settledAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    groupId,
    fromMemberId,
    toMemberId,
    amountCents,
    note,
    settledAt,
  ];
}

class SettlementInclude extends _isd.IncludeObject {
  SettlementInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Settlement.t;
}

class SettlementIncludeList extends _isd.IncludeList {
  SettlementIncludeList._({
    _isd.WhereExpressionBuilder<SettlementTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Settlement.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Settlement.t;
}

class SettlementRepository {
  const SettlementRepository._();

  /// Returns a list of [Settlement]s matching the given query parameters.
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
  Future<List<Settlement>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SettlementTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SettlementTable>? orderBy,
    _isd.OrderByListBuilder<SettlementTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Settlement>(
      where: where?.call(Settlement.t),
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Settlement]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Settlement.t`.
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
  _ida.Stream<List<Settlement>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SettlementTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SettlementTable>? orderBy,
    _isd.OrderByListBuilder<SettlementTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Settlement>(
      where: where?.call(Settlement.t),
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Settlement] matching the given query parameters.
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
  Future<Settlement?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SettlementTable>? where,
    int? offset,
    _isd.OrderByBuilder<SettlementTable>? orderBy,
    _isd.OrderByListBuilder<SettlementTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Settlement>(
      where: where?.call(Settlement.t),
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Settlement] by its [id] or null if no such row exists.
  Future<Settlement?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Settlement>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Settlement]s in the list and returns the inserted rows.
  ///
  /// The returned [Settlement]s will have their `id` fields set.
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
  Future<List<Settlement>> insert(
    _isd.DatabaseSession session,
    List<Settlement> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Settlement>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Settlement] and returns the inserted row.
  ///
  /// The returned [Settlement] will have its `id` field set.
  Future<Settlement> insertRow(
    _isd.DatabaseSession session,
    Settlement row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<Settlement>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Settlement]s in the list and returns the resulting rows.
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
  /// The returned [Settlement]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> upsert(
    _isd.DatabaseSession session,
    List<Settlement> rows, {
    required _isd.ColumnSelections<SettlementTable> conflictColumns,
    _isd.ColumnSelections<SettlementTable>? updateColumns,
    _isd.WhereExpressionBuilder<SettlementTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Settlement>(
      rows,
      conflictColumns: conflictColumns(Settlement.t),
      updateColumns: updateColumns?.call(Settlement.t),
      updateWhere: updateWhere?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Settlement] and returns the resulting row.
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
  /// The returned [Settlement] will have its `id` field set.
  Future<Settlement?> upsertRow(
    _isd.DatabaseSession session,
    Settlement row, {
    required _isd.ColumnSelections<SettlementTable> conflictColumns,
    _isd.ColumnSelections<SettlementTable>? updateColumns,
    _isd.WhereExpressionBuilder<SettlementTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Settlement>(
      row,
      conflictColumns: conflictColumns(Settlement.t),
      updateColumns: updateColumns?.call(Settlement.t),
      updateWhere: updateWhere?.call(Settlement.t),
      transaction: transaction,
    );
  }

  /// Updates all [Settlement]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> update(
    _isd.DatabaseSession session,
    List<Settlement> rows, {
    _isd.ColumnSelections<SettlementTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Settlement>(
      rows,
      columns: columns?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Settlement]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Settlement> updateRow(
    _isd.DatabaseSession session,
    Settlement row, {
    _isd.ColumnSelections<SettlementTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Settlement>(
      row,
      columns: columns?.call(Settlement.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Settlement] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Settlement?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<SettlementUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Settlement>(
      id,
      columnValues: columnValues(Settlement.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Settlement]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<SettlementUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<SettlementTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SettlementTable>? orderBy,
    _isd.OrderByListBuilder<SettlementTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Settlement>(
      columnValues: columnValues(Settlement.t.updateTable),
      where: where(Settlement.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Settlement]s in the list and returns the deleted rows.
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
  Future<List<Settlement>> delete(
    _isd.DatabaseSession session,
    List<Settlement> rows, {
    _isd.OrderByBuilder<SettlementTable>? orderBy,
    _isd.OrderByListBuilder<SettlementTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Settlement>(
      rows,
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Settlement].
  Future<Settlement> deleteRow(
    _isd.DatabaseSession session,
    Settlement row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Settlement>(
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
  Future<List<Settlement>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<SettlementTable> where,
    _isd.OrderByBuilder<SettlementTable>? orderBy,
    _isd.OrderByListBuilder<SettlementTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Settlement>(
      where: where(Settlement.t),
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SettlementTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Settlement>(
      where: where?.call(Settlement.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Settlement] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<SettlementTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Settlement>(
      where: where(Settlement.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
