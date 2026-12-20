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

/// An answer to a doubt question inside a StudyPod Q&A space.
abstract class DoubtAnswer
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  DoubtAnswer._({
    this.id,
    this.spaceId,
    required this.questionId,
    required this.authorId,
    required this.bodyMarkdown,
    int? voteScore,
    bool? isAccepted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : voteScore = voteScore ?? 0,
       isAccepted = isAccepted ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory DoubtAnswer({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue questionId,
    required _is.UuidValue authorId,
    required String bodyMarkdown,
    int? voteScore,
    bool? isAccepted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _DoubtAnswerImpl;

  factory DoubtAnswer.fromJson(Map<String, dynamic> jsonSerialization) {
    return DoubtAnswer(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      questionId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['questionId'],
      ),
      authorId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authorId'],
      ),
      bodyMarkdown: jsonSerialization['bodyMarkdown'] as String,
      voteScore: jsonSerialization['voteScore'] as int?,
      isAccepted: jsonSerialization['isAccepted'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isAccepted']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = DoubtAnswerTable();

  static const db = DoubtAnswerRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Parent question this answer responds to.
  _is.UuidValue questionId;

  /// Member who authored the answer.
  _is.UuidValue authorId;

  /// Answer body in Markdown supporting inline ($...$) and block ($$...$$) LaTeX.
  String bodyMarkdown;

  /// Net vote score (upvotes minus downvotes).
  int voteScore;

  /// Whether this answer is currently accepted as the solution.
  bool isAccepted;

  /// Timestamp when the answer was created.
  DateTime createdAt;

  /// Timestamp when the answer was last updated.
  DateTime updatedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [DoubtAnswer]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  DoubtAnswer copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    _is.UuidValue? questionId,
    _is.UuidValue? authorId,
    String? bodyMarkdown,
    int? voteScore,
    bool? isAccepted,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DoubtAnswer',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'questionId': questionId.toJson(),
      'authorId': authorId.toJson(),
      'bodyMarkdown': bodyMarkdown,
      'voteScore': voteScore,
      'isAccepted': isAccepted,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DoubtAnswer',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'questionId': questionId.toJson(),
      'authorId': authorId.toJson(),
      'bodyMarkdown': bodyMarkdown,
      'voteScore': voteScore,
      'isAccepted': isAccepted,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static DoubtAnswerInclude include() {
    return DoubtAnswerInclude._();
  }

  static DoubtAnswerIncludeList includeList({
    _is.WhereExpressionBuilder<DoubtAnswerTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DoubtAnswerTable>? orderBy,
    _is.OrderByListBuilder<DoubtAnswerTable>? orderByList,
    DoubtAnswerInclude? include,
  }) {
    return DoubtAnswerIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DoubtAnswer.t),
      orderByList: orderByList?.call(DoubtAnswer.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DoubtAnswerImpl extends DoubtAnswer {
  _DoubtAnswerImpl({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue questionId,
    required _is.UuidValue authorId,
    required String bodyMarkdown,
    int? voteScore,
    bool? isAccepted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         questionId: questionId,
         authorId: authorId,
         bodyMarkdown: bodyMarkdown,
         voteScore: voteScore,
         isAccepted: isAccepted,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [DoubtAnswer]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  DoubtAnswer copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _is.UuidValue? questionId,
    _is.UuidValue? authorId,
    String? bodyMarkdown,
    int? voteScore,
    bool? isAccepted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DoubtAnswer(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      questionId: questionId ?? this.questionId,
      authorId: authorId ?? this.authorId,
      bodyMarkdown: bodyMarkdown ?? this.bodyMarkdown,
      voteScore: voteScore ?? this.voteScore,
      isAccepted: isAccepted ?? this.isAccepted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DoubtAnswerUpdateTable extends _is.UpdateTable<DoubtAnswerTable> {
  DoubtAnswerUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> questionId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.questionId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authorId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.authorId,
        value,
      );

  _is.ColumnValue<String, String> bodyMarkdown(String value) => _is.ColumnValue(
    table.bodyMarkdown,
    value,
  );

  _is.ColumnValue<int, int> voteScore(int value) => _is.ColumnValue(
    table.voteScore,
    value,
  );

  _is.ColumnValue<bool, bool> isAccepted(bool value) => _is.ColumnValue(
    table.isAccepted,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class DoubtAnswerTable extends _is.Table<_is.UuidValue?> {
  DoubtAnswerTable({super.tableRelation}) : super(tableName: 'doubt_answers') {
    updateTable = DoubtAnswerUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    questionId = _is.ColumnUuid(
      'questionId',
      this,
    );
    authorId = _is.ColumnUuid(
      'authorId',
      this,
    );
    bodyMarkdown = _is.ColumnString(
      'bodyMarkdown',
      this,
    );
    voteScore = _is.ColumnInt(
      'voteScore',
      this,
      hasDefault: true,
    );
    isAccepted = _is.ColumnBool(
      'isAccepted',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final DoubtAnswerUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  /// Parent question this answer responds to.
  late final _is.ColumnUuid questionId;

  /// Member who authored the answer.
  late final _is.ColumnUuid authorId;

  /// Answer body in Markdown supporting inline ($...$) and block ($$...$$) LaTeX.
  late final _is.ColumnString bodyMarkdown;

  /// Net vote score (upvotes minus downvotes).
  late final _is.ColumnInt voteScore;

  /// Whether this answer is currently accepted as the solution.
  late final _is.ColumnBool isAccepted;

  /// Timestamp when the answer was created.
  late final _is.ColumnDateTime createdAt;

  /// Timestamp when the answer was last updated.
  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    questionId,
    authorId,
    bodyMarkdown,
    voteScore,
    isAccepted,
    createdAt,
    updatedAt,
  ];
}

class DoubtAnswerInclude extends _is.IncludeObject {
  DoubtAnswerInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => DoubtAnswer.t;
}

class DoubtAnswerIncludeList extends _is.IncludeList {
  DoubtAnswerIncludeList._({
    _is.WhereExpressionBuilder<DoubtAnswerTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DoubtAnswer.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => DoubtAnswer.t;
}

class DoubtAnswerRepository {
  const DoubtAnswerRepository._();

  /// Returns a list of [DoubtAnswer]s matching the given query parameters.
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
  Future<List<DoubtAnswer>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DoubtAnswerTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DoubtAnswerTable>? orderBy,
    _is.OrderByListBuilder<DoubtAnswerTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DoubtAnswer>(
      where: where?.call(DoubtAnswer.t),
      orderBy: orderBy?.call(DoubtAnswer.t),
      orderByList: orderByList?.call(DoubtAnswer.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DoubtAnswer]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `DoubtAnswer.t`.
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
  _ida.Stream<List<DoubtAnswer>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DoubtAnswerTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DoubtAnswerTable>? orderBy,
    _is.OrderByListBuilder<DoubtAnswerTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DoubtAnswer>(
      where: where?.call(DoubtAnswer.t),
      orderBy: orderBy?.call(DoubtAnswer.t),
      orderByList: orderByList?.call(DoubtAnswer.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DoubtAnswer] matching the given query parameters.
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
  Future<DoubtAnswer?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DoubtAnswerTable>? where,
    int? offset,
    _is.OrderByBuilder<DoubtAnswerTable>? orderBy,
    _is.OrderByListBuilder<DoubtAnswerTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DoubtAnswer>(
      where: where?.call(DoubtAnswer.t),
      orderBy: orderBy?.call(DoubtAnswer.t),
      orderByList: orderByList?.call(DoubtAnswer.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DoubtAnswer] by its [id] or null if no such row exists.
  Future<DoubtAnswer?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DoubtAnswer>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DoubtAnswer]s in the list and returns the inserted rows.
  ///
  /// The returned [DoubtAnswer]s will have their `id` fields set.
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
  Future<List<DoubtAnswer>> insert(
    _is.DatabaseSession session,
    List<DoubtAnswer> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DoubtAnswer>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DoubtAnswer] and returns the inserted row.
  ///
  /// The returned [DoubtAnswer] will have its `id` field set.
  Future<DoubtAnswer> insertRow(
    _is.DatabaseSession session,
    DoubtAnswer row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<DoubtAnswer>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DoubtAnswer]s in the list and returns the resulting rows.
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
  /// The returned [DoubtAnswer]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DoubtAnswer>> upsert(
    _is.DatabaseSession session,
    List<DoubtAnswer> rows, {
    required _is.ColumnSelections<DoubtAnswerTable> conflictColumns,
    _is.ColumnSelections<DoubtAnswerTable>? updateColumns,
    _is.WhereExpressionBuilder<DoubtAnswerTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DoubtAnswer>(
      rows,
      conflictColumns: conflictColumns(DoubtAnswer.t),
      updateColumns: updateColumns?.call(DoubtAnswer.t),
      updateWhere: updateWhere?.call(DoubtAnswer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DoubtAnswer] and returns the resulting row.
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
  /// The returned [DoubtAnswer] will have its `id` field set.
  Future<DoubtAnswer?> upsertRow(
    _is.DatabaseSession session,
    DoubtAnswer row, {
    required _is.ColumnSelections<DoubtAnswerTable> conflictColumns,
    _is.ColumnSelections<DoubtAnswerTable>? updateColumns,
    _is.WhereExpressionBuilder<DoubtAnswerTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DoubtAnswer>(
      row,
      conflictColumns: conflictColumns(DoubtAnswer.t),
      updateColumns: updateColumns?.call(DoubtAnswer.t),
      updateWhere: updateWhere?.call(DoubtAnswer.t),
      transaction: transaction,
    );
  }

  /// Updates all [DoubtAnswer]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DoubtAnswer>> update(
    _is.DatabaseSession session,
    List<DoubtAnswer> rows, {
    _is.ColumnSelections<DoubtAnswerTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DoubtAnswer>(
      rows,
      columns: columns?.call(DoubtAnswer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DoubtAnswer]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DoubtAnswer> updateRow(
    _is.DatabaseSession session,
    DoubtAnswer row, {
    _is.ColumnSelections<DoubtAnswerTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<DoubtAnswer>(
      row,
      columns: columns?.call(DoubtAnswer.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DoubtAnswer] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DoubtAnswer?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<DoubtAnswerUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<DoubtAnswer>(
      id,
      columnValues: columnValues(DoubtAnswer.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DoubtAnswer]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DoubtAnswer>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<DoubtAnswerUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<DoubtAnswerTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DoubtAnswerTable>? orderBy,
    _is.OrderByListBuilder<DoubtAnswerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DoubtAnswer>(
      columnValues: columnValues(DoubtAnswer.t.updateTable),
      where: where(DoubtAnswer.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DoubtAnswer.t),
      orderByList: orderByList?.call(DoubtAnswer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DoubtAnswer]s in the list and returns the deleted rows.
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
  Future<List<DoubtAnswer>> delete(
    _is.DatabaseSession session,
    List<DoubtAnswer> rows, {
    _is.OrderByBuilder<DoubtAnswerTable>? orderBy,
    _is.OrderByListBuilder<DoubtAnswerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DoubtAnswer>(
      rows,
      orderBy: orderBy?.call(DoubtAnswer.t),
      orderByList: orderByList?.call(DoubtAnswer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DoubtAnswer].
  Future<DoubtAnswer> deleteRow(
    _is.DatabaseSession session,
    DoubtAnswer row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DoubtAnswer>(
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
  Future<List<DoubtAnswer>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DoubtAnswerTable> where,
    _is.OrderByBuilder<DoubtAnswerTable>? orderBy,
    _is.OrderByListBuilder<DoubtAnswerTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DoubtAnswer>(
      where: where(DoubtAnswer.t),
      orderBy: orderBy?.call(DoubtAnswer.t),
      orderByList: orderByList?.call(DoubtAnswer.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DoubtAnswerTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<DoubtAnswer>(
      where: where?.call(DoubtAnswer.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DoubtAnswer] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DoubtAnswerTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DoubtAnswer>(
      where: where(DoubtAnswer.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
