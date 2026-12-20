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

/// Historical log entry for an individual flashcard review.
abstract class ReviewLog
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ReviewLog._({
    this.id,
    required this.flashcardId,
    required this.quality,
    required this.reviewedAt,
  });

  factory ReviewLog({
    int? id,
    required int flashcardId,
    required int quality,
    required DateTime reviewedAt,
  }) = _ReviewLogImpl;

  factory ReviewLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReviewLog(
      id: jsonSerialization['id'] as int?,
      flashcardId: jsonSerialization['flashcardId'] as int,
      quality: jsonSerialization['quality'] as int,
      reviewedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['reviewedAt'],
      ),
    );
  }

  static final t = ReviewLogTable();

  static const db = ReviewLogRepository._();

  @override
  int? id;

  /// Foreign key referencing the reviewed flashcard.
  int flashcardId;

  /// SM-2 recall quality rating (e.g., 1=Again, 2=Hard, 3=Good, 4=Easy or 0-5).
  int quality;

  /// Timestamp when the review was submitted (UTC).
  DateTime reviewedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ReviewLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ReviewLog copyWith({
    int? id,
    int? flashcardId,
    int? quality,
    DateTime? reviewedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReviewLog',
      if (id != null) 'id': id,
      'flashcardId': flashcardId,
      'quality': quality,
      'reviewedAt': reviewedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReviewLog',
      if (id != null) 'id': id,
      'flashcardId': flashcardId,
      'quality': quality,
      'reviewedAt': reviewedAt.toJson(),
    };
  }

  static ReviewLogInclude include() {
    return ReviewLogInclude._();
  }

  static ReviewLogIncludeList includeList({
    _is.WhereExpressionBuilder<ReviewLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReviewLogTable>? orderBy,
    _is.OrderByListBuilder<ReviewLogTable>? orderByList,
    ReviewLogInclude? include,
  }) {
    return ReviewLogIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ReviewLog.t),
      orderByList: orderByList?.call(ReviewLog.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReviewLogImpl extends ReviewLog {
  _ReviewLogImpl({
    int? id,
    required int flashcardId,
    required int quality,
    required DateTime reviewedAt,
  }) : super._(
         id: id,
         flashcardId: flashcardId,
         quality: quality,
         reviewedAt: reviewedAt,
       );

  /// Returns a shallow copy of this [ReviewLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ReviewLog copyWith({
    Object? id = _Undefined,
    int? flashcardId,
    int? quality,
    DateTime? reviewedAt,
  }) {
    return ReviewLog(
      id: id is int? ? id : this.id,
      flashcardId: flashcardId ?? this.flashcardId,
      quality: quality ?? this.quality,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}

class ReviewLogUpdateTable extends _is.UpdateTable<ReviewLogTable> {
  ReviewLogUpdateTable(super.table);

  _is.ColumnValue<int, int> flashcardId(int value) => _is.ColumnValue(
    table.flashcardId,
    value,
  );

  _is.ColumnValue<int, int> quality(int value) => _is.ColumnValue(
    table.quality,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> reviewedAt(DateTime value) =>
      _is.ColumnValue(
        table.reviewedAt,
        value,
      );
}

class ReviewLogTable extends _is.Table<int?> {
  ReviewLogTable({super.tableRelation}) : super(tableName: 'review_logs') {
    updateTable = ReviewLogUpdateTable(this);
    flashcardId = _is.ColumnInt(
      'flashcardId',
      this,
    );
    quality = _is.ColumnInt(
      'quality',
      this,
    );
    reviewedAt = _is.ColumnDateTime(
      'reviewedAt',
      this,
    );
  }

  late final ReviewLogUpdateTable updateTable;

  /// Foreign key referencing the reviewed flashcard.
  late final _is.ColumnInt flashcardId;

  /// SM-2 recall quality rating (e.g., 1=Again, 2=Hard, 3=Good, 4=Easy or 0-5).
  late final _is.ColumnInt quality;

  /// Timestamp when the review was submitted (UTC).
  late final _is.ColumnDateTime reviewedAt;

  @override
  List<_is.Column> get columns => [
    id,
    flashcardId,
    quality,
    reviewedAt,
  ];
}

class ReviewLogInclude extends _is.IncludeObject {
  ReviewLogInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ReviewLog.t;
}

class ReviewLogIncludeList extends _is.IncludeList {
  ReviewLogIncludeList._({
    _is.WhereExpressionBuilder<ReviewLogTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ReviewLog.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ReviewLog.t;
}

class ReviewLogRepository {
  const ReviewLogRepository._();

  /// Returns a list of [ReviewLog]s matching the given query parameters.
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
  Future<List<ReviewLog>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReviewLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReviewLogTable>? orderBy,
    _is.OrderByListBuilder<ReviewLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ReviewLog>(
      where: where?.call(ReviewLog.t),
      orderBy: orderBy?.call(ReviewLog.t),
      orderByList: orderByList?.call(ReviewLog.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ReviewLog]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ReviewLog.t`.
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
  _ida.Stream<List<ReviewLog>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReviewLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReviewLogTable>? orderBy,
    _is.OrderByListBuilder<ReviewLogTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ReviewLog>(
      where: where?.call(ReviewLog.t),
      orderBy: orderBy?.call(ReviewLog.t),
      orderByList: orderByList?.call(ReviewLog.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ReviewLog] matching the given query parameters.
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
  Future<ReviewLog?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReviewLogTable>? where,
    int? offset,
    _is.OrderByBuilder<ReviewLogTable>? orderBy,
    _is.OrderByListBuilder<ReviewLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ReviewLog>(
      where: where?.call(ReviewLog.t),
      orderBy: orderBy?.call(ReviewLog.t),
      orderByList: orderByList?.call(ReviewLog.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ReviewLog] by its [id] or null if no such row exists.
  Future<ReviewLog?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ReviewLog>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ReviewLog]s in the list and returns the inserted rows.
  ///
  /// The returned [ReviewLog]s will have their `id` fields set.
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
  Future<List<ReviewLog>> insert(
    _is.DatabaseSession session,
    List<ReviewLog> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ReviewLog>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ReviewLog] and returns the inserted row.
  ///
  /// The returned [ReviewLog] will have its `id` field set.
  Future<ReviewLog> insertRow(
    _is.DatabaseSession session,
    ReviewLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ReviewLog>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ReviewLog]s in the list and returns the resulting rows.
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
  /// The returned [ReviewLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReviewLog>> upsert(
    _is.DatabaseSession session,
    List<ReviewLog> rows, {
    required _is.ColumnSelections<ReviewLogTable> conflictColumns,
    _is.ColumnSelections<ReviewLogTable>? updateColumns,
    _is.WhereExpressionBuilder<ReviewLogTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ReviewLog>(
      rows,
      conflictColumns: conflictColumns(ReviewLog.t),
      updateColumns: updateColumns?.call(ReviewLog.t),
      updateWhere: updateWhere?.call(ReviewLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ReviewLog] and returns the resulting row.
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
  /// The returned [ReviewLog] will have its `id` field set.
  Future<ReviewLog?> upsertRow(
    _is.DatabaseSession session,
    ReviewLog row, {
    required _is.ColumnSelections<ReviewLogTable> conflictColumns,
    _is.ColumnSelections<ReviewLogTable>? updateColumns,
    _is.WhereExpressionBuilder<ReviewLogTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ReviewLog>(
      row,
      conflictColumns: conflictColumns(ReviewLog.t),
      updateColumns: updateColumns?.call(ReviewLog.t),
      updateWhere: updateWhere?.call(ReviewLog.t),
      transaction: transaction,
    );
  }

  /// Updates all [ReviewLog]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReviewLog>> update(
    _is.DatabaseSession session,
    List<ReviewLog> rows, {
    _is.ColumnSelections<ReviewLogTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ReviewLog>(
      rows,
      columns: columns?.call(ReviewLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ReviewLog]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ReviewLog> updateRow(
    _is.DatabaseSession session,
    ReviewLog row, {
    _is.ColumnSelections<ReviewLogTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ReviewLog>(
      row,
      columns: columns?.call(ReviewLog.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ReviewLog] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ReviewLog?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ReviewLogUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ReviewLog>(
      id,
      columnValues: columnValues(ReviewLog.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ReviewLog]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReviewLog>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ReviewLogUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ReviewLogTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReviewLogTable>? orderBy,
    _is.OrderByListBuilder<ReviewLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ReviewLog>(
      columnValues: columnValues(ReviewLog.t.updateTable),
      where: where(ReviewLog.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ReviewLog.t),
      orderByList: orderByList?.call(ReviewLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ReviewLog]s in the list and returns the deleted rows.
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
  Future<List<ReviewLog>> delete(
    _is.DatabaseSession session,
    List<ReviewLog> rows, {
    _is.OrderByBuilder<ReviewLogTable>? orderBy,
    _is.OrderByListBuilder<ReviewLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ReviewLog>(
      rows,
      orderBy: orderBy?.call(ReviewLog.t),
      orderByList: orderByList?.call(ReviewLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ReviewLog].
  Future<ReviewLog> deleteRow(
    _is.DatabaseSession session,
    ReviewLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ReviewLog>(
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
  Future<List<ReviewLog>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ReviewLogTable> where,
    _is.OrderByBuilder<ReviewLogTable>? orderBy,
    _is.OrderByListBuilder<ReviewLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ReviewLog>(
      where: where(ReviewLog.t),
      orderBy: orderBy?.call(ReviewLog.t),
      orderByList: orderByList?.call(ReviewLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReviewLogTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ReviewLog>(
      where: where?.call(ReviewLog.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ReviewLog] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ReviewLogTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ReviewLog>(
      where: where(ReviewLog.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
