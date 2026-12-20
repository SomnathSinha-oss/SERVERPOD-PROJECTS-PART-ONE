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

/// A logged expense inside a group, supporting offline receipt notes and images.
abstract class Expense
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Expense._({
    this.id,
    this.spaceId,
    required this.groupId,
    required this.paidByMemberId,
    required this.title,
    required this.amountCents,
    required this.category,
    required this.splitType,
    this.receiptNote,
    this.receiptImageBase64,
    DateTime? incurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : incurredAt = incurredAt ?? DateTime.now(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Expense({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue groupId,
    required _isc.UuidValue paidByMemberId,
    required String title,
    required int amountCents,
    required String category,
    required String splitType,
    String? receiptNote,
    String? receiptImageBase64,
    DateTime? incurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ExpenseImpl;

  factory Expense.fromJson(Map<String, dynamic> jsonSerialization) {
    return Expense(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      groupId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['groupId'],
      ),
      paidByMemberId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['paidByMemberId'],
      ),
      title: jsonSerialization['title'] as String,
      amountCents: jsonSerialization['amountCents'] as int,
      category: jsonSerialization['category'] as String,
      splitType: jsonSerialization['splitType'] as String,
      receiptNote: jsonSerialization['receiptNote'] as String?,
      receiptImageBase64: jsonSerialization['receiptImageBase64'] as String?,
      incurredAt: jsonSerialization['incurredAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['incurredAt'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = ExpenseTable();

  static const db = ExpenseRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue groupId;

  _isc.UuidValue paidByMemberId;

  String title;

  int amountCents;

  String category;

  String splitType;

  String? receiptNote;

  String? receiptImageBase64;

  DateTime incurredAt;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Expense copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? groupId,
    _isc.UuidValue? paidByMemberId,
    String? title,
    int? amountCents,
    String? category,
    String? splitType,
    String? receiptNote,
    String? receiptImageBase64,
    DateTime? incurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'groupId': groupId.toJson(),
      'paidByMemberId': paidByMemberId.toJson(),
      'title': title,
      'amountCents': amountCents,
      'category': category,
      'splitType': splitType,
      if (receiptNote != null) 'receiptNote': receiptNote,
      if (receiptImageBase64 != null) 'receiptImageBase64': receiptImageBase64,
      'incurredAt': incurredAt.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'groupId': groupId.toJson(),
      'paidByMemberId': paidByMemberId.toJson(),
      'title': title,
      'amountCents': amountCents,
      'category': category,
      'splitType': splitType,
      if (receiptNote != null) 'receiptNote': receiptNote,
      if (receiptImageBase64 != null) 'receiptImageBase64': receiptImageBase64,
      'incurredAt': incurredAt.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static ExpenseInclude include() {
    return ExpenseInclude._();
  }

  static ExpenseIncludeList includeList({
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    ExpenseInclude? include,
  }) {
    return ExpenseIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseImpl extends Expense {
  _ExpenseImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue groupId,
    required _isc.UuidValue paidByMemberId,
    required String title,
    required int amountCents,
    required String category,
    required String splitType,
    String? receiptNote,
    String? receiptImageBase64,
    DateTime? incurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         groupId: groupId,
         paidByMemberId: paidByMemberId,
         title: title,
         amountCents: amountCents,
         category: category,
         splitType: splitType,
         receiptNote: receiptNote,
         receiptImageBase64: receiptImageBase64,
         incurredAt: incurredAt,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Expense copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? groupId,
    _isc.UuidValue? paidByMemberId,
    String? title,
    int? amountCents,
    String? category,
    String? splitType,
    Object? receiptNote = _Undefined,
    Object? receiptImageBase64 = _Undefined,
    DateTime? incurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      groupId: groupId ?? this.groupId,
      paidByMemberId: paidByMemberId ?? this.paidByMemberId,
      title: title ?? this.title,
      amountCents: amountCents ?? this.amountCents,
      category: category ?? this.category,
      splitType: splitType ?? this.splitType,
      receiptNote: receiptNote is String? ? receiptNote : this.receiptNote,
      receiptImageBase64: receiptImageBase64 is String?
          ? receiptImageBase64
          : this.receiptImageBase64,
      incurredAt: incurredAt ?? this.incurredAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ExpenseUpdateTable extends _isd.UpdateTable<ExpenseTable> {
  ExpenseUpdateTable(super.table);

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

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> paidByMemberId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.paidByMemberId,
    value,
  );

  _isd.ColumnValue<String, String> title(String value) => _isd.ColumnValue(
    table.title,
    value,
  );

  _isd.ColumnValue<int, int> amountCents(int value) => _isd.ColumnValue(
    table.amountCents,
    value,
  );

  _isd.ColumnValue<String, String> category(String value) => _isd.ColumnValue(
    table.category,
    value,
  );

  _isd.ColumnValue<String, String> splitType(String value) => _isd.ColumnValue(
    table.splitType,
    value,
  );

  _isd.ColumnValue<String, String> receiptNote(String? value) =>
      _isd.ColumnValue(
        table.receiptNote,
        value,
      );

  _isd.ColumnValue<String, String> receiptImageBase64(String? value) =>
      _isd.ColumnValue(
        table.receiptImageBase64,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> incurredAt(DateTime value) =>
      _isd.ColumnValue(
        table.incurredAt,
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

class ExpenseTable extends _isd.Table<_isc.UuidValue?> {
  ExpenseTable({super.tableRelation}) : super(tableName: 'expenses') {
    updateTable = ExpenseUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    groupId = _isd.ColumnUuid(
      'groupId',
      this,
    );
    paidByMemberId = _isd.ColumnUuid(
      'paidByMemberId',
      this,
    );
    title = _isd.ColumnString(
      'title',
      this,
    );
    amountCents = _isd.ColumnInt(
      'amountCents',
      this,
    );
    category = _isd.ColumnString(
      'category',
      this,
    );
    splitType = _isd.ColumnString(
      'splitType',
      this,
    );
    receiptNote = _isd.ColumnString(
      'receiptNote',
      this,
    );
    receiptImageBase64 = _isd.ColumnString(
      'receiptImageBase64',
      this,
    );
    incurredAt = _isd.ColumnDateTime(
      'incurredAt',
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

  late final ExpenseUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid groupId;

  late final _isd.ColumnUuid paidByMemberId;

  late final _isd.ColumnString title;

  late final _isd.ColumnInt amountCents;

  late final _isd.ColumnString category;

  late final _isd.ColumnString splitType;

  late final _isd.ColumnString receiptNote;

  late final _isd.ColumnString receiptImageBase64;

  late final _isd.ColumnDateTime incurredAt;

  late final _isd.ColumnDateTime createdAt;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    groupId,
    paidByMemberId,
    title,
    amountCents,
    category,
    splitType,
    receiptNote,
    receiptImageBase64,
    incurredAt,
    createdAt,
    updatedAt,
  ];
}

class ExpenseInclude extends _isd.IncludeObject {
  ExpenseInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Expense.t;
}

class ExpenseIncludeList extends _isd.IncludeList {
  ExpenseIncludeList._({
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Expense.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Expense.t;
}

class ExpenseRepository {
  const ExpenseRepository._();

  /// Returns a list of [Expense]s matching the given query parameters.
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
  Future<List<Expense>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Expense>(
      where: where?.call(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Expense]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Expense.t`.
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
  _ida.Stream<List<Expense>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Expense>(
      where: where?.call(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Expense] matching the given query parameters.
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
  Future<Expense?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Expense>(
      where: where?.call(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Expense] by its [id] or null if no such row exists.
  Future<Expense?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Expense>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Expense]s in the list and returns the inserted rows.
  ///
  /// The returned [Expense]s will have their `id` fields set.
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
  Future<List<Expense>> insert(
    _isd.DatabaseSession session,
    List<Expense> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Expense>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Expense] and returns the inserted row.
  ///
  /// The returned [Expense] will have its `id` field set.
  Future<Expense> insertRow(
    _isd.DatabaseSession session,
    Expense row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<Expense>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Expense]s in the list and returns the resulting rows.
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
  /// The returned [Expense]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Expense>> upsert(
    _isd.DatabaseSession session,
    List<Expense> rows, {
    required _isd.ColumnSelections<ExpenseTable> conflictColumns,
    _isd.ColumnSelections<ExpenseTable>? updateColumns,
    _isd.WhereExpressionBuilder<ExpenseTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Expense>(
      rows,
      conflictColumns: conflictColumns(Expense.t),
      updateColumns: updateColumns?.call(Expense.t),
      updateWhere: updateWhere?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Expense] and returns the resulting row.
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
  /// The returned [Expense] will have its `id` field set.
  Future<Expense?> upsertRow(
    _isd.DatabaseSession session,
    Expense row, {
    required _isd.ColumnSelections<ExpenseTable> conflictColumns,
    _isd.ColumnSelections<ExpenseTable>? updateColumns,
    _isd.WhereExpressionBuilder<ExpenseTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Expense>(
      row,
      conflictColumns: conflictColumns(Expense.t),
      updateColumns: updateColumns?.call(Expense.t),
      updateWhere: updateWhere?.call(Expense.t),
      transaction: transaction,
    );
  }

  /// Updates all [Expense]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Expense>> update(
    _isd.DatabaseSession session,
    List<Expense> rows, {
    _isd.ColumnSelections<ExpenseTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Expense>(
      rows,
      columns: columns?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Expense]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Expense> updateRow(
    _isd.DatabaseSession session,
    Expense row, {
    _isd.ColumnSelections<ExpenseTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Expense>(
      row,
      columns: columns?.call(Expense.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Expense] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Expense?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<ExpenseUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Expense>(
      id,
      columnValues: columnValues(Expense.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Expense]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Expense>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<ExpenseUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<ExpenseTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Expense>(
      columnValues: columnValues(Expense.t.updateTable),
      where: where(Expense.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Expense]s in the list and returns the deleted rows.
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
  Future<List<Expense>> delete(
    _isd.DatabaseSession session,
    List<Expense> rows, {
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Expense>(
      rows,
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Expense].
  Future<Expense> deleteRow(
    _isd.DatabaseSession session,
    Expense row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Expense>(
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
  Future<List<Expense>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ExpenseTable> where,
    _isd.OrderByBuilder<ExpenseTable>? orderBy,
    _isd.OrderByListBuilder<ExpenseTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Expense>(
      where: where(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Expense>(
      where: where?.call(Expense.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Expense] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ExpenseTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Expense>(
      where: where(Expense.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
