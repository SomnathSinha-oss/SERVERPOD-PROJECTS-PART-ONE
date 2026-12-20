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

/// Aggregate study streak and review count statistics.
abstract class UserStreak
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  UserStreak._({
    this.id,
    int? currentStreak,
    int? longestStreak,
    this.lastStudyDate,
    int? totalReviews,
  }) : currentStreak = currentStreak ?? 0,
       longestStreak = longestStreak ?? 0,
       totalReviews = totalReviews ?? 0;

  factory UserStreak({
    int? id,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate,
    int? totalReviews,
  }) = _UserStreakImpl;

  factory UserStreak.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserStreak(
      id: jsonSerialization['id'] as int?,
      currentStreak: jsonSerialization['currentStreak'] as int?,
      longestStreak: jsonSerialization['longestStreak'] as int?,
      lastStudyDate: jsonSerialization['lastStudyDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastStudyDate'],
            ),
      totalReviews: jsonSerialization['totalReviews'] as int?,
    );
  }

  static final t = UserStreakTable();

  static const db = UserStreakRepository._();

  @override
  int? id;

  /// Current consecutive days with at least one completed review.
  int currentStreak;

  /// Highest consecutive-day study streak achieved.
  int longestStreak;

  /// Calendar date (UTC) of the most recent study session.
  DateTime? lastStudyDate;

  /// Lifetime count of flashcard reviews completed.
  int totalReviews;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [UserStreak]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  UserStreak copyWith({
    int? id,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate = const _is.$UndefinedDateTime(),
    int? totalReviews,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserStreak',
      if (id != null) 'id': id,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastStudyDate != null) 'lastStudyDate': lastStudyDate?.toJson(),
      'totalReviews': totalReviews,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserStreak',
      if (id != null) 'id': id,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastStudyDate != null) 'lastStudyDate': lastStudyDate?.toJson(),
      'totalReviews': totalReviews,
    };
  }

  static UserStreakInclude include() {
    return UserStreakInclude._();
  }

  static UserStreakIncludeList includeList({
    _is.WhereExpressionBuilder<UserStreakTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserStreakTable>? orderBy,
    _is.OrderByListBuilder<UserStreakTable>? orderByList,
    UserStreakInclude? include,
  }) {
    return UserStreakIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UserStreak.t),
      orderByList: orderByList?.call(UserStreak.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserStreakImpl extends UserStreak {
  _UserStreakImpl({
    int? id,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate,
    int? totalReviews,
  }) : super._(
         id: id,
         currentStreak: currentStreak,
         longestStreak: longestStreak,
         lastStudyDate: lastStudyDate,
         totalReviews: totalReviews,
       );

  /// Returns a shallow copy of this [UserStreak]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  UserStreak copyWith({
    Object? id = _Undefined,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastStudyDate = const _is.$UndefinedDateTime(),
    int? totalReviews,
  }) {
    return UserStreak(
      id: id is int? ? id : this.id,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastStudyDate: lastStudyDate is _is.UndefinedSentinel
          ? this.lastStudyDate
          : lastStudyDate,
      totalReviews: totalReviews ?? this.totalReviews,
    );
  }
}

class UserStreakUpdateTable extends _is.UpdateTable<UserStreakTable> {
  UserStreakUpdateTable(super.table);

  _is.ColumnValue<int, int> currentStreak(int value) => _is.ColumnValue(
    table.currentStreak,
    value,
  );

  _is.ColumnValue<int, int> longestStreak(int value) => _is.ColumnValue(
    table.longestStreak,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastStudyDate(DateTime? value) =>
      _is.ColumnValue(
        table.lastStudyDate,
        value,
      );

  _is.ColumnValue<int, int> totalReviews(int value) => _is.ColumnValue(
    table.totalReviews,
    value,
  );
}

class UserStreakTable extends _is.Table<int?> {
  UserStreakTable({super.tableRelation}) : super(tableName: 'user_streaks') {
    updateTable = UserStreakUpdateTable(this);
    currentStreak = _is.ColumnInt(
      'currentStreak',
      this,
      hasDefault: true,
    );
    longestStreak = _is.ColumnInt(
      'longestStreak',
      this,
      hasDefault: true,
    );
    lastStudyDate = _is.ColumnDateTime(
      'lastStudyDate',
      this,
    );
    totalReviews = _is.ColumnInt(
      'totalReviews',
      this,
      hasDefault: true,
    );
  }

  late final UserStreakUpdateTable updateTable;

  /// Current consecutive days with at least one completed review.
  late final _is.ColumnInt currentStreak;

  /// Highest consecutive-day study streak achieved.
  late final _is.ColumnInt longestStreak;

  /// Calendar date (UTC) of the most recent study session.
  late final _is.ColumnDateTime lastStudyDate;

  /// Lifetime count of flashcard reviews completed.
  late final _is.ColumnInt totalReviews;

  @override
  List<_is.Column> get columns => [
    id,
    currentStreak,
    longestStreak,
    lastStudyDate,
    totalReviews,
  ];
}

class UserStreakInclude extends _is.IncludeObject {
  UserStreakInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => UserStreak.t;
}

class UserStreakIncludeList extends _is.IncludeList {
  UserStreakIncludeList._({
    _is.WhereExpressionBuilder<UserStreakTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(UserStreak.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => UserStreak.t;
}

class UserStreakRepository {
  const UserStreakRepository._();

  /// Returns a list of [UserStreak]s matching the given query parameters.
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
  Future<List<UserStreak>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserStreakTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserStreakTable>? orderBy,
    _is.OrderByListBuilder<UserStreakTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<UserStreak>(
      where: where?.call(UserStreak.t),
      orderBy: orderBy?.call(UserStreak.t),
      orderByList: orderByList?.call(UserStreak.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [UserStreak]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `UserStreak.t`.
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
  _ida.Stream<List<UserStreak>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserStreakTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserStreakTable>? orderBy,
    _is.OrderByListBuilder<UserStreakTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<UserStreak>(
      where: where?.call(UserStreak.t),
      orderBy: orderBy?.call(UserStreak.t),
      orderByList: orderByList?.call(UserStreak.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [UserStreak] matching the given query parameters.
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
  Future<UserStreak?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserStreakTable>? where,
    int? offset,
    _is.OrderByBuilder<UserStreakTable>? orderBy,
    _is.OrderByListBuilder<UserStreakTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<UserStreak>(
      where: where?.call(UserStreak.t),
      orderBy: orderBy?.call(UserStreak.t),
      orderByList: orderByList?.call(UserStreak.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [UserStreak] by its [id] or null if no such row exists.
  Future<UserStreak?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<UserStreak>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [UserStreak]s in the list and returns the inserted rows.
  ///
  /// The returned [UserStreak]s will have their `id` fields set.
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
  Future<List<UserStreak>> insert(
    _is.DatabaseSession session,
    List<UserStreak> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<UserStreak>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [UserStreak] and returns the inserted row.
  ///
  /// The returned [UserStreak] will have its `id` field set.
  Future<UserStreak> insertRow(
    _is.DatabaseSession session,
    UserStreak row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<UserStreak>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [UserStreak]s in the list and returns the resulting rows.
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
  /// The returned [UserStreak]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserStreak>> upsert(
    _is.DatabaseSession session,
    List<UserStreak> rows, {
    required _is.ColumnSelections<UserStreakTable> conflictColumns,
    _is.ColumnSelections<UserStreakTable>? updateColumns,
    _is.WhereExpressionBuilder<UserStreakTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<UserStreak>(
      rows,
      conflictColumns: conflictColumns(UserStreak.t),
      updateColumns: updateColumns?.call(UserStreak.t),
      updateWhere: updateWhere?.call(UserStreak.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [UserStreak] and returns the resulting row.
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
  /// The returned [UserStreak] will have its `id` field set.
  Future<UserStreak?> upsertRow(
    _is.DatabaseSession session,
    UserStreak row, {
    required _is.ColumnSelections<UserStreakTable> conflictColumns,
    _is.ColumnSelections<UserStreakTable>? updateColumns,
    _is.WhereExpressionBuilder<UserStreakTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<UserStreak>(
      row,
      conflictColumns: conflictColumns(UserStreak.t),
      updateColumns: updateColumns?.call(UserStreak.t),
      updateWhere: updateWhere?.call(UserStreak.t),
      transaction: transaction,
    );
  }

  /// Updates all [UserStreak]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserStreak>> update(
    _is.DatabaseSession session,
    List<UserStreak> rows, {
    _is.ColumnSelections<UserStreakTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<UserStreak>(
      rows,
      columns: columns?.call(UserStreak.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [UserStreak]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<UserStreak> updateRow(
    _is.DatabaseSession session,
    UserStreak row, {
    _is.ColumnSelections<UserStreakTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<UserStreak>(
      row,
      columns: columns?.call(UserStreak.t),
      transaction: transaction,
    );
  }

  /// Updates a single [UserStreak] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<UserStreak?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<UserStreakUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<UserStreak>(
      id,
      columnValues: columnValues(UserStreak.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [UserStreak]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserStreak>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<UserStreakUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<UserStreakTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserStreakTable>? orderBy,
    _is.OrderByListBuilder<UserStreakTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<UserStreak>(
      columnValues: columnValues(UserStreak.t.updateTable),
      where: where(UserStreak.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UserStreak.t),
      orderByList: orderByList?.call(UserStreak.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [UserStreak]s in the list and returns the deleted rows.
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
  Future<List<UserStreak>> delete(
    _is.DatabaseSession session,
    List<UserStreak> rows, {
    _is.OrderByBuilder<UserStreakTable>? orderBy,
    _is.OrderByListBuilder<UserStreakTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<UserStreak>(
      rows,
      orderBy: orderBy?.call(UserStreak.t),
      orderByList: orderByList?.call(UserStreak.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [UserStreak].
  Future<UserStreak> deleteRow(
    _is.DatabaseSession session,
    UserStreak row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<UserStreak>(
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
  Future<List<UserStreak>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UserStreakTable> where,
    _is.OrderByBuilder<UserStreakTable>? orderBy,
    _is.OrderByListBuilder<UserStreakTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<UserStreak>(
      where: where(UserStreak.t),
      orderBy: orderBy?.call(UserStreak.t),
      orderByList: orderByList?.call(UserStreak.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserStreakTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<UserStreak>(
      where: where?.call(UserStreak.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [UserStreak] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UserStreakTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<UserStreak>(
      where: where(UserStreak.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
