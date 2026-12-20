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

/// A member profile inside a StudyPod space.
abstract class StudyMember
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  StudyMember._({
    this.id,
    this.spaceId,
    required this.displayName,
    required this.handle,
    required this.department,
    int? reputationPoints,
    int? acceptedCount,
    int? questionsCount,
    int? answersCount,
    DateTime? createdAt,
  }) : reputationPoints = reputationPoints ?? 0,
       acceptedCount = acceptedCount ?? 0,
       questionsCount = questionsCount ?? 0,
       answersCount = answersCount ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory StudyMember({
    _is.UuidValue? id,
    int? spaceId,
    required String displayName,
    required String handle,
    required String department,
    int? reputationPoints,
    int? acceptedCount,
    int? questionsCount,
    int? answersCount,
    DateTime? createdAt,
  }) = _StudyMemberImpl;

  factory StudyMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return StudyMember(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      displayName: jsonSerialization['displayName'] as String,
      handle: jsonSerialization['handle'] as String,
      department: jsonSerialization['department'] as String,
      reputationPoints: jsonSerialization['reputationPoints'] as int?,
      acceptedCount: jsonSerialization['acceptedCount'] as int?,
      questionsCount: jsonSerialization['questionsCount'] as int?,
      answersCount: jsonSerialization['answersCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = StudyMemberTable();

  static const db = StudyMemberRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Full display name shown on questions, answers, and leaderboards.
  String displayName;

  /// Unique member handle within the space (e.g. `@arjun_ece`).
  String handle;

  /// Academic department: ECE, CSE, Mathematics, Physics, or General.
  String department;

  /// Cumulative reputation points earned in this space.
  int reputationPoints;

  /// Total answers authored by this member marked as accepted.
  int acceptedCount;

  /// Total doubt questions posted by this member.
  int questionsCount;

  /// Total answers posted by this member.
  int answersCount;

  /// Timestamp when the member joined the space.
  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [StudyMember]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  StudyMember copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? displayName,
    String? handle,
    String? department,
    int? reputationPoints,
    int? acceptedCount,
    int? questionsCount,
    int? answersCount,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudyMember',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'displayName': displayName,
      'handle': handle,
      'department': department,
      'reputationPoints': reputationPoints,
      'acceptedCount': acceptedCount,
      'questionsCount': questionsCount,
      'answersCount': answersCount,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudyMember',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'displayName': displayName,
      'handle': handle,
      'department': department,
      'reputationPoints': reputationPoints,
      'acceptedCount': acceptedCount,
      'questionsCount': questionsCount,
      'answersCount': answersCount,
      'createdAt': createdAt.toJson(),
    };
  }

  static StudyMemberInclude include() {
    return StudyMemberInclude._();
  }

  static StudyMemberIncludeList includeList({
    _is.WhereExpressionBuilder<StudyMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StudyMemberTable>? orderBy,
    _is.OrderByListBuilder<StudyMemberTable>? orderByList,
    StudyMemberInclude? include,
  }) {
    return StudyMemberIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StudyMember.t),
      orderByList: orderByList?.call(StudyMember.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StudyMemberImpl extends StudyMember {
  _StudyMemberImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String displayName,
    required String handle,
    required String department,
    int? reputationPoints,
    int? acceptedCount,
    int? questionsCount,
    int? answersCount,
    DateTime? createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         displayName: displayName,
         handle: handle,
         department: department,
         reputationPoints: reputationPoints,
         acceptedCount: acceptedCount,
         questionsCount: questionsCount,
         answersCount: answersCount,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [StudyMember]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  StudyMember copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? displayName,
    String? handle,
    String? department,
    int? reputationPoints,
    int? acceptedCount,
    int? questionsCount,
    int? answersCount,
    DateTime? createdAt,
  }) {
    return StudyMember(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      displayName: displayName ?? this.displayName,
      handle: handle ?? this.handle,
      department: department ?? this.department,
      reputationPoints: reputationPoints ?? this.reputationPoints,
      acceptedCount: acceptedCount ?? this.acceptedCount,
      questionsCount: questionsCount ?? this.questionsCount,
      answersCount: answersCount ?? this.answersCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class StudyMemberUpdateTable extends _is.UpdateTable<StudyMemberTable> {
  StudyMemberUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> displayName(String value) => _is.ColumnValue(
    table.displayName,
    value,
  );

  _is.ColumnValue<String, String> handle(String value) => _is.ColumnValue(
    table.handle,
    value,
  );

  _is.ColumnValue<String, String> department(String value) => _is.ColumnValue(
    table.department,
    value,
  );

  _is.ColumnValue<int, int> reputationPoints(int value) => _is.ColumnValue(
    table.reputationPoints,
    value,
  );

  _is.ColumnValue<int, int> acceptedCount(int value) => _is.ColumnValue(
    table.acceptedCount,
    value,
  );

  _is.ColumnValue<int, int> questionsCount(int value) => _is.ColumnValue(
    table.questionsCount,
    value,
  );

  _is.ColumnValue<int, int> answersCount(int value) => _is.ColumnValue(
    table.answersCount,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class StudyMemberTable extends _is.Table<_is.UuidValue?> {
  StudyMemberTable({super.tableRelation}) : super(tableName: 'study_members') {
    updateTable = StudyMemberUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    displayName = _is.ColumnString(
      'displayName',
      this,
    );
    handle = _is.ColumnString(
      'handle',
      this,
    );
    department = _is.ColumnString(
      'department',
      this,
    );
    reputationPoints = _is.ColumnInt(
      'reputationPoints',
      this,
      hasDefault: true,
    );
    acceptedCount = _is.ColumnInt(
      'acceptedCount',
      this,
      hasDefault: true,
    );
    questionsCount = _is.ColumnInt(
      'questionsCount',
      this,
      hasDefault: true,
    );
    answersCount = _is.ColumnInt(
      'answersCount',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final StudyMemberUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  /// Full display name shown on questions, answers, and leaderboards.
  late final _is.ColumnString displayName;

  /// Unique member handle within the space (e.g. `@arjun_ece`).
  late final _is.ColumnString handle;

  /// Academic department: ECE, CSE, Mathematics, Physics, or General.
  late final _is.ColumnString department;

  /// Cumulative reputation points earned in this space.
  late final _is.ColumnInt reputationPoints;

  /// Total answers authored by this member marked as accepted.
  late final _is.ColumnInt acceptedCount;

  /// Total doubt questions posted by this member.
  late final _is.ColumnInt questionsCount;

  /// Total answers posted by this member.
  late final _is.ColumnInt answersCount;

  /// Timestamp when the member joined the space.
  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    displayName,
    handle,
    department,
    reputationPoints,
    acceptedCount,
    questionsCount,
    answersCount,
    createdAt,
  ];
}

class StudyMemberInclude extends _is.IncludeObject {
  StudyMemberInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => StudyMember.t;
}

class StudyMemberIncludeList extends _is.IncludeList {
  StudyMemberIncludeList._({
    _is.WhereExpressionBuilder<StudyMemberTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StudyMember.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => StudyMember.t;
}

class StudyMemberRepository {
  const StudyMemberRepository._();

  /// Returns a list of [StudyMember]s matching the given query parameters.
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
  Future<List<StudyMember>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StudyMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StudyMemberTable>? orderBy,
    _is.OrderByListBuilder<StudyMemberTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StudyMember>(
      where: where?.call(StudyMember.t),
      orderBy: orderBy?.call(StudyMember.t),
      orderByList: orderByList?.call(StudyMember.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [StudyMember]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `StudyMember.t`.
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
  _ida.Stream<List<StudyMember>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StudyMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StudyMemberTable>? orderBy,
    _is.OrderByListBuilder<StudyMemberTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<StudyMember>(
      where: where?.call(StudyMember.t),
      orderBy: orderBy?.call(StudyMember.t),
      orderByList: orderByList?.call(StudyMember.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [StudyMember] matching the given query parameters.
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
  Future<StudyMember?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StudyMemberTable>? where,
    int? offset,
    _is.OrderByBuilder<StudyMemberTable>? orderBy,
    _is.OrderByListBuilder<StudyMemberTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StudyMember>(
      where: where?.call(StudyMember.t),
      orderBy: orderBy?.call(StudyMember.t),
      orderByList: orderByList?.call(StudyMember.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StudyMember] by its [id] or null if no such row exists.
  Future<StudyMember?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StudyMember>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StudyMember]s in the list and returns the inserted rows.
  ///
  /// The returned [StudyMember]s will have their `id` fields set.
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
  Future<List<StudyMember>> insert(
    _is.DatabaseSession session,
    List<StudyMember> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StudyMember>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StudyMember] and returns the inserted row.
  ///
  /// The returned [StudyMember] will have its `id` field set.
  Future<StudyMember> insertRow(
    _is.DatabaseSession session,
    StudyMember row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<StudyMember>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StudyMember]s in the list and returns the resulting rows.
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
  /// The returned [StudyMember]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StudyMember>> upsert(
    _is.DatabaseSession session,
    List<StudyMember> rows, {
    required _is.ColumnSelections<StudyMemberTable> conflictColumns,
    _is.ColumnSelections<StudyMemberTable>? updateColumns,
    _is.WhereExpressionBuilder<StudyMemberTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StudyMember>(
      rows,
      conflictColumns: conflictColumns(StudyMember.t),
      updateColumns: updateColumns?.call(StudyMember.t),
      updateWhere: updateWhere?.call(StudyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StudyMember] and returns the resulting row.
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
  /// The returned [StudyMember] will have its `id` field set.
  Future<StudyMember?> upsertRow(
    _is.DatabaseSession session,
    StudyMember row, {
    required _is.ColumnSelections<StudyMemberTable> conflictColumns,
    _is.ColumnSelections<StudyMemberTable>? updateColumns,
    _is.WhereExpressionBuilder<StudyMemberTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StudyMember>(
      row,
      conflictColumns: conflictColumns(StudyMember.t),
      updateColumns: updateColumns?.call(StudyMember.t),
      updateWhere: updateWhere?.call(StudyMember.t),
      transaction: transaction,
    );
  }

  /// Updates all [StudyMember]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StudyMember>> update(
    _is.DatabaseSession session,
    List<StudyMember> rows, {
    _is.ColumnSelections<StudyMemberTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StudyMember>(
      rows,
      columns: columns?.call(StudyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StudyMember]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StudyMember> updateRow(
    _is.DatabaseSession session,
    StudyMember row, {
    _is.ColumnSelections<StudyMemberTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<StudyMember>(
      row,
      columns: columns?.call(StudyMember.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StudyMember] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StudyMember?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<StudyMemberUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<StudyMember>(
      id,
      columnValues: columnValues(StudyMember.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StudyMember]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StudyMember>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StudyMemberUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<StudyMemberTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StudyMemberTable>? orderBy,
    _is.OrderByListBuilder<StudyMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StudyMember>(
      columnValues: columnValues(StudyMember.t.updateTable),
      where: where(StudyMember.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StudyMember.t),
      orderByList: orderByList?.call(StudyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StudyMember]s in the list and returns the deleted rows.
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
  Future<List<StudyMember>> delete(
    _is.DatabaseSession session,
    List<StudyMember> rows, {
    _is.OrderByBuilder<StudyMemberTable>? orderBy,
    _is.OrderByListBuilder<StudyMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StudyMember>(
      rows,
      orderBy: orderBy?.call(StudyMember.t),
      orderByList: orderByList?.call(StudyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StudyMember].
  Future<StudyMember> deleteRow(
    _is.DatabaseSession session,
    StudyMember row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StudyMember>(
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
  Future<List<StudyMember>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StudyMemberTable> where,
    _is.OrderByBuilder<StudyMemberTable>? orderBy,
    _is.OrderByListBuilder<StudyMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StudyMember>(
      where: where(StudyMember.t),
      orderBy: orderBy?.call(StudyMember.t),
      orderByList: orderByList?.call(StudyMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StudyMemberTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<StudyMember>(
      where: where?.call(StudyMember.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StudyMember] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StudyMemberTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StudyMember>(
      where: where(StudyMember.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
