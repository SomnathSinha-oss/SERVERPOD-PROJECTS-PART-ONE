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

/// A single spaced-repetition flashcard scheduled via the SM-2 algorithm.
abstract class Flashcard
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Flashcard._({
    this.id,
    required this.deckId,
    required this.front,
    required this.back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    required this.nextReviewAt,
  }) : easeFactor = easeFactor ?? 2.5,
       intervalDays = intervalDays ?? 0,
       repetitions = repetitions ?? 0;

  factory Flashcard({
    int? id,
    required int deckId,
    required String front,
    required String back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    required DateTime nextReviewAt,
  }) = _FlashcardImpl;

  factory Flashcard.fromJson(Map<String, dynamic> jsonSerialization) {
    return Flashcard(
      id: jsonSerialization['id'] as int?,
      deckId: jsonSerialization['deckId'] as int,
      front: jsonSerialization['front'] as String,
      back: jsonSerialization['back'] as String,
      easeFactor: (jsonSerialization['easeFactor'] as num?)?.toDouble(),
      intervalDays: jsonSerialization['intervalDays'] as int?,
      repetitions: jsonSerialization['repetitions'] as int?,
      nextReviewAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['nextReviewAt'],
      ),
    );
  }

  static final t = FlashcardTable();

  static const db = FlashcardRepository._();

  @override
  int? id;

  /// Foreign key referencing the parent deck.
  int deckId;

  /// The question or prompt shown on the front of the card.
  String front;

  /// The answer or explanation shown on the back of the card.
  String back;

  /// SM-2 easiness factor (minimum 1.3, starts at 2.5).
  double easeFactor;

  /// Current review interval in days.
  int intervalDays;

  /// Consecutive successful recall count.
  int repetitions;

  /// Next scheduled review timestamp (UTC).
  DateTime nextReviewAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Flashcard]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Flashcard copyWith({
    int? id,
    int? deckId,
    String? front,
    String? back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    DateTime? nextReviewAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Flashcard',
      if (id != null) 'id': id,
      'deckId': deckId,
      'front': front,
      'back': back,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'repetitions': repetitions,
      'nextReviewAt': nextReviewAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Flashcard',
      if (id != null) 'id': id,
      'deckId': deckId,
      'front': front,
      'back': back,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'repetitions': repetitions,
      'nextReviewAt': nextReviewAt.toJson(),
    };
  }

  static FlashcardInclude include() {
    return FlashcardInclude._();
  }

  static FlashcardIncludeList includeList({
    _is.WhereExpressionBuilder<FlashcardTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FlashcardTable>? orderBy,
    _is.OrderByListBuilder<FlashcardTable>? orderByList,
    FlashcardInclude? include,
  }) {
    return FlashcardIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Flashcard.t),
      orderByList: orderByList?.call(Flashcard.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FlashcardImpl extends Flashcard {
  _FlashcardImpl({
    int? id,
    required int deckId,
    required String front,
    required String back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    required DateTime nextReviewAt,
  }) : super._(
         id: id,
         deckId: deckId,
         front: front,
         back: back,
         easeFactor: easeFactor,
         intervalDays: intervalDays,
         repetitions: repetitions,
         nextReviewAt: nextReviewAt,
       );

  /// Returns a shallow copy of this [Flashcard]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Flashcard copyWith({
    Object? id = _Undefined,
    int? deckId,
    String? front,
    String? back,
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    DateTime? nextReviewAt,
  }) {
    return Flashcard(
      id: id is int? ? id : this.id,
      deckId: deckId ?? this.deckId,
      front: front ?? this.front,
      back: back ?? this.back,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      repetitions: repetitions ?? this.repetitions,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    );
  }
}

class FlashcardUpdateTable extends _is.UpdateTable<FlashcardTable> {
  FlashcardUpdateTable(super.table);

  _is.ColumnValue<int, int> deckId(int value) => _is.ColumnValue(
    table.deckId,
    value,
  );

  _is.ColumnValue<String, String> front(String value) => _is.ColumnValue(
    table.front,
    value,
  );

  _is.ColumnValue<String, String> back(String value) => _is.ColumnValue(
    table.back,
    value,
  );

  _is.ColumnValue<double, double> easeFactor(double value) => _is.ColumnValue(
    table.easeFactor,
    value,
  );

  _is.ColumnValue<int, int> intervalDays(int value) => _is.ColumnValue(
    table.intervalDays,
    value,
  );

  _is.ColumnValue<int, int> repetitions(int value) => _is.ColumnValue(
    table.repetitions,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> nextReviewAt(DateTime value) =>
      _is.ColumnValue(
        table.nextReviewAt,
        value,
      );
}

class FlashcardTable extends _is.Table<int?> {
  FlashcardTable({super.tableRelation}) : super(tableName: 'flashcards') {
    updateTable = FlashcardUpdateTable(this);
    deckId = _is.ColumnInt(
      'deckId',
      this,
    );
    front = _is.ColumnString(
      'front',
      this,
    );
    back = _is.ColumnString(
      'back',
      this,
    );
    easeFactor = _is.ColumnDouble(
      'easeFactor',
      this,
      hasDefault: true,
    );
    intervalDays = _is.ColumnInt(
      'intervalDays',
      this,
      hasDefault: true,
    );
    repetitions = _is.ColumnInt(
      'repetitions',
      this,
      hasDefault: true,
    );
    nextReviewAt = _is.ColumnDateTime(
      'nextReviewAt',
      this,
    );
  }

  late final FlashcardUpdateTable updateTable;

  /// Foreign key referencing the parent deck.
  late final _is.ColumnInt deckId;

  /// The question or prompt shown on the front of the card.
  late final _is.ColumnString front;

  /// The answer or explanation shown on the back of the card.
  late final _is.ColumnString back;

  /// SM-2 easiness factor (minimum 1.3, starts at 2.5).
  late final _is.ColumnDouble easeFactor;

  /// Current review interval in days.
  late final _is.ColumnInt intervalDays;

  /// Consecutive successful recall count.
  late final _is.ColumnInt repetitions;

  /// Next scheduled review timestamp (UTC).
  late final _is.ColumnDateTime nextReviewAt;

  @override
  List<_is.Column> get columns => [
    id,
    deckId,
    front,
    back,
    easeFactor,
    intervalDays,
    repetitions,
    nextReviewAt,
  ];
}

class FlashcardInclude extends _is.IncludeObject {
  FlashcardInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Flashcard.t;
}

class FlashcardIncludeList extends _is.IncludeList {
  FlashcardIncludeList._({
    _is.WhereExpressionBuilder<FlashcardTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Flashcard.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Flashcard.t;
}

class FlashcardRepository {
  const FlashcardRepository._();

  /// Returns a list of [Flashcard]s matching the given query parameters.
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
  Future<List<Flashcard>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FlashcardTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FlashcardTable>? orderBy,
    _is.OrderByListBuilder<FlashcardTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Flashcard>(
      where: where?.call(Flashcard.t),
      orderBy: orderBy?.call(Flashcard.t),
      orderByList: orderByList?.call(Flashcard.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Flashcard]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Flashcard.t`.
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
  _ida.Stream<List<Flashcard>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FlashcardTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FlashcardTable>? orderBy,
    _is.OrderByListBuilder<FlashcardTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Flashcard>(
      where: where?.call(Flashcard.t),
      orderBy: orderBy?.call(Flashcard.t),
      orderByList: orderByList?.call(Flashcard.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Flashcard] matching the given query parameters.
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
  Future<Flashcard?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FlashcardTable>? where,
    int? offset,
    _is.OrderByBuilder<FlashcardTable>? orderBy,
    _is.OrderByListBuilder<FlashcardTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Flashcard>(
      where: where?.call(Flashcard.t),
      orderBy: orderBy?.call(Flashcard.t),
      orderByList: orderByList?.call(Flashcard.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Flashcard] by its [id] or null if no such row exists.
  Future<Flashcard?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Flashcard>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Flashcard]s in the list and returns the inserted rows.
  ///
  /// The returned [Flashcard]s will have their `id` fields set.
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
  Future<List<Flashcard>> insert(
    _is.DatabaseSession session,
    List<Flashcard> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Flashcard>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Flashcard] and returns the inserted row.
  ///
  /// The returned [Flashcard] will have its `id` field set.
  Future<Flashcard> insertRow(
    _is.DatabaseSession session,
    Flashcard row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Flashcard>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Flashcard]s in the list and returns the resulting rows.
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
  /// The returned [Flashcard]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Flashcard>> upsert(
    _is.DatabaseSession session,
    List<Flashcard> rows, {
    required _is.ColumnSelections<FlashcardTable> conflictColumns,
    _is.ColumnSelections<FlashcardTable>? updateColumns,
    _is.WhereExpressionBuilder<FlashcardTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Flashcard>(
      rows,
      conflictColumns: conflictColumns(Flashcard.t),
      updateColumns: updateColumns?.call(Flashcard.t),
      updateWhere: updateWhere?.call(Flashcard.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Flashcard] and returns the resulting row.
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
  /// The returned [Flashcard] will have its `id` field set.
  Future<Flashcard?> upsertRow(
    _is.DatabaseSession session,
    Flashcard row, {
    required _is.ColumnSelections<FlashcardTable> conflictColumns,
    _is.ColumnSelections<FlashcardTable>? updateColumns,
    _is.WhereExpressionBuilder<FlashcardTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Flashcard>(
      row,
      conflictColumns: conflictColumns(Flashcard.t),
      updateColumns: updateColumns?.call(Flashcard.t),
      updateWhere: updateWhere?.call(Flashcard.t),
      transaction: transaction,
    );
  }

  /// Updates all [Flashcard]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Flashcard>> update(
    _is.DatabaseSession session,
    List<Flashcard> rows, {
    _is.ColumnSelections<FlashcardTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Flashcard>(
      rows,
      columns: columns?.call(Flashcard.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Flashcard]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Flashcard> updateRow(
    _is.DatabaseSession session,
    Flashcard row, {
    _is.ColumnSelections<FlashcardTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Flashcard>(
      row,
      columns: columns?.call(Flashcard.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Flashcard] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Flashcard?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<FlashcardUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Flashcard>(
      id,
      columnValues: columnValues(Flashcard.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Flashcard]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Flashcard>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FlashcardUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<FlashcardTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FlashcardTable>? orderBy,
    _is.OrderByListBuilder<FlashcardTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Flashcard>(
      columnValues: columnValues(Flashcard.t.updateTable),
      where: where(Flashcard.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Flashcard.t),
      orderByList: orderByList?.call(Flashcard.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Flashcard]s in the list and returns the deleted rows.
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
  Future<List<Flashcard>> delete(
    _is.DatabaseSession session,
    List<Flashcard> rows, {
    _is.OrderByBuilder<FlashcardTable>? orderBy,
    _is.OrderByListBuilder<FlashcardTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Flashcard>(
      rows,
      orderBy: orderBy?.call(Flashcard.t),
      orderByList: orderByList?.call(Flashcard.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Flashcard].
  Future<Flashcard> deleteRow(
    _is.DatabaseSession session,
    Flashcard row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Flashcard>(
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
  Future<List<Flashcard>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FlashcardTable> where,
    _is.OrderByBuilder<FlashcardTable>? orderBy,
    _is.OrderByListBuilder<FlashcardTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Flashcard>(
      where: where(Flashcard.t),
      orderBy: orderBy?.call(Flashcard.t),
      orderByList: orderByList?.call(Flashcard.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FlashcardTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Flashcard>(
      where: where?.call(Flashcard.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Flashcard] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FlashcardTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Flashcard>(
      where: where(Flashcard.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
