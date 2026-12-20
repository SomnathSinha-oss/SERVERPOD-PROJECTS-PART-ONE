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

/// A doubt question posted in a StudyPod Q&A space.
abstract class DoubtQuestion
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  DoubtQuestion._({
    this.id,
    this.spaceId,
    required this.authorId,
    required this.title,
    required this.bodyMarkdown,
    required this.subjectTag,
    required this.tags,
    int? voteScore,
    this.acceptedAnswerId,
    bool? isResolved,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : voteScore = voteScore ?? 0,
       isResolved = isResolved ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory DoubtQuestion({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue authorId,
    required String title,
    required String bodyMarkdown,
    required String subjectTag,
    required String tags,
    int? voteScore,
    _isc.UuidValue? acceptedAnswerId,
    bool? isResolved,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _DoubtQuestionImpl;

  factory DoubtQuestion.fromJson(Map<String, dynamic> jsonSerialization) {
    return DoubtQuestion(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      authorId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authorId'],
      ),
      title: jsonSerialization['title'] as String,
      bodyMarkdown: jsonSerialization['bodyMarkdown'] as String,
      subjectTag: jsonSerialization['subjectTag'] as String,
      tags: jsonSerialization['tags'] as String,
      voteScore: jsonSerialization['voteScore'] as int?,
      acceptedAnswerId: jsonSerialization['acceptedAnswerId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['acceptedAnswerId'],
            ),
      isResolved: jsonSerialization['isResolved'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isResolved']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = DoubtQuestionTable();

  static const db = DoubtQuestionRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Member who authored the question.
  _isc.UuidValue authorId;

  /// Concise summary title of the doubt.
  String title;

  /// Question body in Markdown supporting inline ($...$) and block ($$...$$) LaTeX.
  String bodyMarkdown;

  /// Subject category: Analog Electronics, Signals & Systems, Algorithms, Calculus & Linear Algebra, Embedded Systems, or General.
  String subjectTag;

  /// Comma-separated topic tags for filtering and search.
  String tags;

  /// Net vote score (upvotes minus downvotes).
  int voteScore;

  /// Optional ID of the accepted DoubtAnswer (stored without FK to avoid circular dependency).
  _isc.UuidValue? acceptedAnswerId;

  /// Whether this doubt has an accepted answer and is marked resolved.
  bool isResolved;

  /// Timestamp when the question was created.
  DateTime createdAt;

  /// Timestamp when the question was last updated.
  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [DoubtQuestion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DoubtQuestion copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? authorId,
    String? title,
    String? bodyMarkdown,
    String? subjectTag,
    String? tags,
    int? voteScore,
    _isc.UuidValue? acceptedAnswerId = const _isc.$UndefinedUuidValue(),
    bool? isResolved,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DoubtQuestion',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'authorId': authorId.toJson(),
      'title': title,
      'bodyMarkdown': bodyMarkdown,
      'subjectTag': subjectTag,
      'tags': tags,
      'voteScore': voteScore,
      if (acceptedAnswerId != null)
        'acceptedAnswerId': acceptedAnswerId?.toJson(),
      'isResolved': isResolved,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DoubtQuestion',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'authorId': authorId.toJson(),
      'title': title,
      'bodyMarkdown': bodyMarkdown,
      'subjectTag': subjectTag,
      'tags': tags,
      'voteScore': voteScore,
      if (acceptedAnswerId != null)
        'acceptedAnswerId': acceptedAnswerId?.toJson(),
      'isResolved': isResolved,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static DoubtQuestionInclude include() {
    return DoubtQuestionInclude._();
  }

  static DoubtQuestionIncludeList includeList({
    _isd.WhereExpressionBuilder<DoubtQuestionTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DoubtQuestionTable>? orderBy,
    _isd.OrderByListBuilder<DoubtQuestionTable>? orderByList,
    DoubtQuestionInclude? include,
  }) {
    return DoubtQuestionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DoubtQuestion.t),
      orderByList: orderByList?.call(DoubtQuestion.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DoubtQuestionImpl extends DoubtQuestion {
  _DoubtQuestionImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue authorId,
    required String title,
    required String bodyMarkdown,
    required String subjectTag,
    required String tags,
    int? voteScore,
    _isc.UuidValue? acceptedAnswerId,
    bool? isResolved,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         authorId: authorId,
         title: title,
         bodyMarkdown: bodyMarkdown,
         subjectTag: subjectTag,
         tags: tags,
         voteScore: voteScore,
         acceptedAnswerId: acceptedAnswerId,
         isResolved: isResolved,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [DoubtQuestion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DoubtQuestion copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? authorId,
    String? title,
    String? bodyMarkdown,
    String? subjectTag,
    String? tags,
    int? voteScore,
    _isc.UuidValue? acceptedAnswerId = const _isc.$UndefinedUuidValue(),
    bool? isResolved,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DoubtQuestion(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      authorId: authorId ?? this.authorId,
      title: title ?? this.title,
      bodyMarkdown: bodyMarkdown ?? this.bodyMarkdown,
      subjectTag: subjectTag ?? this.subjectTag,
      tags: tags ?? this.tags,
      voteScore: voteScore ?? this.voteScore,
      acceptedAnswerId: acceptedAnswerId is _isc.UndefinedSentinel
          ? this.acceptedAnswerId
          : acceptedAnswerId,
      isResolved: isResolved ?? this.isResolved,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DoubtQuestionUpdateTable extends _isd.UpdateTable<DoubtQuestionTable> {
  DoubtQuestionUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> authorId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.authorId,
    value,
  );

  _isd.ColumnValue<String, String> title(String value) => _isd.ColumnValue(
    table.title,
    value,
  );

  _isd.ColumnValue<String, String> bodyMarkdown(String value) =>
      _isd.ColumnValue(
        table.bodyMarkdown,
        value,
      );

  _isd.ColumnValue<String, String> subjectTag(String value) => _isd.ColumnValue(
    table.subjectTag,
    value,
  );

  _isd.ColumnValue<String, String> tags(String value) => _isd.ColumnValue(
    table.tags,
    value,
  );

  _isd.ColumnValue<int, int> voteScore(int value) => _isd.ColumnValue(
    table.voteScore,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> acceptedAnswerId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.acceptedAnswerId,
    value,
  );

  _isd.ColumnValue<bool, bool> isResolved(bool value) => _isd.ColumnValue(
    table.isResolved,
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

class DoubtQuestionTable extends _isd.Table<_isc.UuidValue?> {
  DoubtQuestionTable({super.tableRelation})
    : super(tableName: 'doubt_questions') {
    updateTable = DoubtQuestionUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    authorId = _isd.ColumnUuid(
      'authorId',
      this,
    );
    title = _isd.ColumnString(
      'title',
      this,
    );
    bodyMarkdown = _isd.ColumnString(
      'bodyMarkdown',
      this,
    );
    subjectTag = _isd.ColumnString(
      'subjectTag',
      this,
    );
    tags = _isd.ColumnString(
      'tags',
      this,
    );
    voteScore = _isd.ColumnInt(
      'voteScore',
      this,
      hasDefault: true,
    );
    acceptedAnswerId = _isd.ColumnUuid(
      'acceptedAnswerId',
      this,
    );
    isResolved = _isd.ColumnBool(
      'isResolved',
      this,
      hasDefault: true,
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

  late final DoubtQuestionUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  /// Member who authored the question.
  late final _isd.ColumnUuid authorId;

  /// Concise summary title of the doubt.
  late final _isd.ColumnString title;

  /// Question body in Markdown supporting inline ($...$) and block ($$...$$) LaTeX.
  late final _isd.ColumnString bodyMarkdown;

  /// Subject category: Analog Electronics, Signals & Systems, Algorithms, Calculus & Linear Algebra, Embedded Systems, or General.
  late final _isd.ColumnString subjectTag;

  /// Comma-separated topic tags for filtering and search.
  late final _isd.ColumnString tags;

  /// Net vote score (upvotes minus downvotes).
  late final _isd.ColumnInt voteScore;

  /// Optional ID of the accepted DoubtAnswer (stored without FK to avoid circular dependency).
  late final _isd.ColumnUuid acceptedAnswerId;

  /// Whether this doubt has an accepted answer and is marked resolved.
  late final _isd.ColumnBool isResolved;

  /// Timestamp when the question was created.
  late final _isd.ColumnDateTime createdAt;

  /// Timestamp when the question was last updated.
  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    authorId,
    title,
    bodyMarkdown,
    subjectTag,
    tags,
    voteScore,
    acceptedAnswerId,
    isResolved,
    createdAt,
    updatedAt,
  ];
}

class DoubtQuestionInclude extends _isd.IncludeObject {
  DoubtQuestionInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => DoubtQuestion.t;
}

class DoubtQuestionIncludeList extends _isd.IncludeList {
  DoubtQuestionIncludeList._({
    _isd.WhereExpressionBuilder<DoubtQuestionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DoubtQuestion.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => DoubtQuestion.t;
}

class DoubtQuestionRepository {
  const DoubtQuestionRepository._();

  /// Returns a list of [DoubtQuestion]s matching the given query parameters.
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
  Future<List<DoubtQuestion>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DoubtQuestionTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DoubtQuestionTable>? orderBy,
    _isd.OrderByListBuilder<DoubtQuestionTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DoubtQuestion>(
      where: where?.call(DoubtQuestion.t),
      orderBy: orderBy?.call(DoubtQuestion.t),
      orderByList: orderByList?.call(DoubtQuestion.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DoubtQuestion]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `DoubtQuestion.t`.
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
  _ida.Stream<List<DoubtQuestion>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DoubtQuestionTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DoubtQuestionTable>? orderBy,
    _isd.OrderByListBuilder<DoubtQuestionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DoubtQuestion>(
      where: where?.call(DoubtQuestion.t),
      orderBy: orderBy?.call(DoubtQuestion.t),
      orderByList: orderByList?.call(DoubtQuestion.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DoubtQuestion] matching the given query parameters.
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
  Future<DoubtQuestion?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DoubtQuestionTable>? where,
    int? offset,
    _isd.OrderByBuilder<DoubtQuestionTable>? orderBy,
    _isd.OrderByListBuilder<DoubtQuestionTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DoubtQuestion>(
      where: where?.call(DoubtQuestion.t),
      orderBy: orderBy?.call(DoubtQuestion.t),
      orderByList: orderByList?.call(DoubtQuestion.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DoubtQuestion] by its [id] or null if no such row exists.
  Future<DoubtQuestion?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DoubtQuestion>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DoubtQuestion]s in the list and returns the inserted rows.
  ///
  /// The returned [DoubtQuestion]s will have their `id` fields set.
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
  Future<List<DoubtQuestion>> insert(
    _isd.DatabaseSession session,
    List<DoubtQuestion> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DoubtQuestion>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DoubtQuestion] and returns the inserted row.
  ///
  /// The returned [DoubtQuestion] will have its `id` field set.
  Future<DoubtQuestion> insertRow(
    _isd.DatabaseSession session,
    DoubtQuestion row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<DoubtQuestion>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DoubtQuestion]s in the list and returns the resulting rows.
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
  /// The returned [DoubtQuestion]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DoubtQuestion>> upsert(
    _isd.DatabaseSession session,
    List<DoubtQuestion> rows, {
    required _isd.ColumnSelections<DoubtQuestionTable> conflictColumns,
    _isd.ColumnSelections<DoubtQuestionTable>? updateColumns,
    _isd.WhereExpressionBuilder<DoubtQuestionTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DoubtQuestion>(
      rows,
      conflictColumns: conflictColumns(DoubtQuestion.t),
      updateColumns: updateColumns?.call(DoubtQuestion.t),
      updateWhere: updateWhere?.call(DoubtQuestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DoubtQuestion] and returns the resulting row.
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
  /// The returned [DoubtQuestion] will have its `id` field set.
  Future<DoubtQuestion?> upsertRow(
    _isd.DatabaseSession session,
    DoubtQuestion row, {
    required _isd.ColumnSelections<DoubtQuestionTable> conflictColumns,
    _isd.ColumnSelections<DoubtQuestionTable>? updateColumns,
    _isd.WhereExpressionBuilder<DoubtQuestionTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DoubtQuestion>(
      row,
      conflictColumns: conflictColumns(DoubtQuestion.t),
      updateColumns: updateColumns?.call(DoubtQuestion.t),
      updateWhere: updateWhere?.call(DoubtQuestion.t),
      transaction: transaction,
    );
  }

  /// Updates all [DoubtQuestion]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DoubtQuestion>> update(
    _isd.DatabaseSession session,
    List<DoubtQuestion> rows, {
    _isd.ColumnSelections<DoubtQuestionTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DoubtQuestion>(
      rows,
      columns: columns?.call(DoubtQuestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DoubtQuestion]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DoubtQuestion> updateRow(
    _isd.DatabaseSession session,
    DoubtQuestion row, {
    _isd.ColumnSelections<DoubtQuestionTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<DoubtQuestion>(
      row,
      columns: columns?.call(DoubtQuestion.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DoubtQuestion] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DoubtQuestion?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<DoubtQuestionUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<DoubtQuestion>(
      id,
      columnValues: columnValues(DoubtQuestion.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DoubtQuestion]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DoubtQuestion>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<DoubtQuestionUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<DoubtQuestionTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DoubtQuestionTable>? orderBy,
    _isd.OrderByListBuilder<DoubtQuestionTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DoubtQuestion>(
      columnValues: columnValues(DoubtQuestion.t.updateTable),
      where: where(DoubtQuestion.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DoubtQuestion.t),
      orderByList: orderByList?.call(DoubtQuestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DoubtQuestion]s in the list and returns the deleted rows.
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
  Future<List<DoubtQuestion>> delete(
    _isd.DatabaseSession session,
    List<DoubtQuestion> rows, {
    _isd.OrderByBuilder<DoubtQuestionTable>? orderBy,
    _isd.OrderByListBuilder<DoubtQuestionTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DoubtQuestion>(
      rows,
      orderBy: orderBy?.call(DoubtQuestion.t),
      orderByList: orderByList?.call(DoubtQuestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DoubtQuestion].
  Future<DoubtQuestion> deleteRow(
    _isd.DatabaseSession session,
    DoubtQuestion row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DoubtQuestion>(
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
  Future<List<DoubtQuestion>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<DoubtQuestionTable> where,
    _isd.OrderByBuilder<DoubtQuestionTable>? orderBy,
    _isd.OrderByListBuilder<DoubtQuestionTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DoubtQuestion>(
      where: where(DoubtQuestion.t),
      orderBy: orderBy?.call(DoubtQuestion.t),
      orderByList: orderByList?.call(DoubtQuestion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DoubtQuestionTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<DoubtQuestion>(
      where: where?.call(DoubtQuestion.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DoubtQuestion] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<DoubtQuestionTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DoubtQuestion>(
      where: where(DoubtQuestion.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
