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

/// Immutable reputation delta event recorded for a StudyPod member.
abstract class ReputationEvent
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  ReputationEvent._({
    this.id,
    this.spaceId,
    required this.memberId,
    required this.delta,
    required this.reason,
    required this.targetId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ReputationEvent({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue memberId,
    required int delta,
    required String reason,
    required _is.UuidValue targetId,
    DateTime? createdAt,
  }) = _ReputationEventImpl;

  factory ReputationEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReputationEvent(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      memberId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['memberId'],
      ),
      delta: jsonSerialization['delta'] as int,
      reason: jsonSerialization['reason'] as String,
      targetId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['targetId'],
      ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = ReputationEventTable();

  static const db = ReputationEventRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Member whose reputation changed.
  _is.UuidValue memberId;

  /// Signed reputation point change (positive for awards, negative for downvotes).
  int delta;

  /// Reason code: question_upvote, answer_upvote, answer_accepted, accepted_bonus, or downvote.
  String reason;

  /// Target question or answer ID associated with this event.
  _is.UuidValue targetId;

  /// Timestamp when the reputation event occurred.
  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [ReputationEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ReputationEvent copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    _is.UuidValue? memberId,
    int? delta,
    String? reason,
    _is.UuidValue? targetId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReputationEvent',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'memberId': memberId.toJson(),
      'delta': delta,
      'reason': reason,
      'targetId': targetId.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReputationEvent',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'memberId': memberId.toJson(),
      'delta': delta,
      'reason': reason,
      'targetId': targetId.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static ReputationEventInclude include() {
    return ReputationEventInclude._();
  }

  static ReputationEventIncludeList includeList({
    _is.WhereExpressionBuilder<ReputationEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReputationEventTable>? orderBy,
    _is.OrderByListBuilder<ReputationEventTable>? orderByList,
    ReputationEventInclude? include,
  }) {
    return ReputationEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ReputationEvent.t),
      orderByList: orderByList?.call(ReputationEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReputationEventImpl extends ReputationEvent {
  _ReputationEventImpl({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue memberId,
    required int delta,
    required String reason,
    required _is.UuidValue targetId,
    DateTime? createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         memberId: memberId,
         delta: delta,
         reason: reason,
         targetId: targetId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ReputationEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ReputationEvent copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _is.UuidValue? memberId,
    int? delta,
    String? reason,
    _is.UuidValue? targetId,
    DateTime? createdAt,
  }) {
    return ReputationEvent(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      memberId: memberId ?? this.memberId,
      delta: delta ?? this.delta,
      reason: reason ?? this.reason,
      targetId: targetId ?? this.targetId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ReputationEventUpdateTable extends _is.UpdateTable<ReputationEventTable> {
  ReputationEventUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> memberId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.memberId,
        value,
      );

  _is.ColumnValue<int, int> delta(int value) => _is.ColumnValue(
    table.delta,
    value,
  );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> targetId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.targetId,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class ReputationEventTable extends _is.Table<_is.UuidValue?> {
  ReputationEventTable({super.tableRelation})
    : super(tableName: 'reputation_events') {
    updateTable = ReputationEventUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    memberId = _is.ColumnUuid(
      'memberId',
      this,
    );
    delta = _is.ColumnInt(
      'delta',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    targetId = _is.ColumnUuid(
      'targetId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final ReputationEventUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  /// Member whose reputation changed.
  late final _is.ColumnUuid memberId;

  /// Signed reputation point change (positive for awards, negative for downvotes).
  late final _is.ColumnInt delta;

  /// Reason code: question_upvote, answer_upvote, answer_accepted, accepted_bonus, or downvote.
  late final _is.ColumnString reason;

  /// Target question or answer ID associated with this event.
  late final _is.ColumnUuid targetId;

  /// Timestamp when the reputation event occurred.
  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    memberId,
    delta,
    reason,
    targetId,
    createdAt,
  ];
}

class ReputationEventInclude extends _is.IncludeObject {
  ReputationEventInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => ReputationEvent.t;
}

class ReputationEventIncludeList extends _is.IncludeList {
  ReputationEventIncludeList._({
    _is.WhereExpressionBuilder<ReputationEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ReputationEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => ReputationEvent.t;
}

class ReputationEventRepository {
  const ReputationEventRepository._();

  /// Returns a list of [ReputationEvent]s matching the given query parameters.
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
  Future<List<ReputationEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReputationEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReputationEventTable>? orderBy,
    _is.OrderByListBuilder<ReputationEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ReputationEvent>(
      where: where?.call(ReputationEvent.t),
      orderBy: orderBy?.call(ReputationEvent.t),
      orderByList: orderByList?.call(ReputationEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ReputationEvent]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ReputationEvent.t`.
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
  _ida.Stream<List<ReputationEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReputationEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReputationEventTable>? orderBy,
    _is.OrderByListBuilder<ReputationEventTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ReputationEvent>(
      where: where?.call(ReputationEvent.t),
      orderBy: orderBy?.call(ReputationEvent.t),
      orderByList: orderByList?.call(ReputationEvent.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ReputationEvent] matching the given query parameters.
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
  Future<ReputationEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReputationEventTable>? where,
    int? offset,
    _is.OrderByBuilder<ReputationEventTable>? orderBy,
    _is.OrderByListBuilder<ReputationEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ReputationEvent>(
      where: where?.call(ReputationEvent.t),
      orderBy: orderBy?.call(ReputationEvent.t),
      orderByList: orderByList?.call(ReputationEvent.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ReputationEvent] by its [id] or null if no such row exists.
  Future<ReputationEvent?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ReputationEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ReputationEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [ReputationEvent]s will have their `id` fields set.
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
  Future<List<ReputationEvent>> insert(
    _is.DatabaseSession session,
    List<ReputationEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ReputationEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ReputationEvent] and returns the inserted row.
  ///
  /// The returned [ReputationEvent] will have its `id` field set.
  Future<ReputationEvent> insertRow(
    _is.DatabaseSession session,
    ReputationEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ReputationEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ReputationEvent]s in the list and returns the resulting rows.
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
  /// The returned [ReputationEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReputationEvent>> upsert(
    _is.DatabaseSession session,
    List<ReputationEvent> rows, {
    required _is.ColumnSelections<ReputationEventTable> conflictColumns,
    _is.ColumnSelections<ReputationEventTable>? updateColumns,
    _is.WhereExpressionBuilder<ReputationEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ReputationEvent>(
      rows,
      conflictColumns: conflictColumns(ReputationEvent.t),
      updateColumns: updateColumns?.call(ReputationEvent.t),
      updateWhere: updateWhere?.call(ReputationEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ReputationEvent] and returns the resulting row.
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
  /// The returned [ReputationEvent] will have its `id` field set.
  Future<ReputationEvent?> upsertRow(
    _is.DatabaseSession session,
    ReputationEvent row, {
    required _is.ColumnSelections<ReputationEventTable> conflictColumns,
    _is.ColumnSelections<ReputationEventTable>? updateColumns,
    _is.WhereExpressionBuilder<ReputationEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ReputationEvent>(
      row,
      conflictColumns: conflictColumns(ReputationEvent.t),
      updateColumns: updateColumns?.call(ReputationEvent.t),
      updateWhere: updateWhere?.call(ReputationEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [ReputationEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReputationEvent>> update(
    _is.DatabaseSession session,
    List<ReputationEvent> rows, {
    _is.ColumnSelections<ReputationEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ReputationEvent>(
      rows,
      columns: columns?.call(ReputationEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ReputationEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ReputationEvent> updateRow(
    _is.DatabaseSession session,
    ReputationEvent row, {
    _is.ColumnSelections<ReputationEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ReputationEvent>(
      row,
      columns: columns?.call(ReputationEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ReputationEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ReputationEvent?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<ReputationEventUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ReputationEvent>(
      id,
      columnValues: columnValues(ReputationEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ReputationEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReputationEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ReputationEventUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ReputationEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReputationEventTable>? orderBy,
    _is.OrderByListBuilder<ReputationEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ReputationEvent>(
      columnValues: columnValues(ReputationEvent.t.updateTable),
      where: where(ReputationEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ReputationEvent.t),
      orderByList: orderByList?.call(ReputationEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ReputationEvent]s in the list and returns the deleted rows.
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
  Future<List<ReputationEvent>> delete(
    _is.DatabaseSession session,
    List<ReputationEvent> rows, {
    _is.OrderByBuilder<ReputationEventTable>? orderBy,
    _is.OrderByListBuilder<ReputationEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ReputationEvent>(
      rows,
      orderBy: orderBy?.call(ReputationEvent.t),
      orderByList: orderByList?.call(ReputationEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ReputationEvent].
  Future<ReputationEvent> deleteRow(
    _is.DatabaseSession session,
    ReputationEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ReputationEvent>(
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
  Future<List<ReputationEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ReputationEventTable> where,
    _is.OrderByBuilder<ReputationEventTable>? orderBy,
    _is.OrderByListBuilder<ReputationEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ReputationEvent>(
      where: where(ReputationEvent.t),
      orderBy: orderBy?.call(ReputationEvent.t),
      orderByList: orderByList?.call(ReputationEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReputationEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ReputationEvent>(
      where: where?.call(ReputationEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ReputationEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ReputationEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ReputationEvent>(
      where: where(ReputationEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
