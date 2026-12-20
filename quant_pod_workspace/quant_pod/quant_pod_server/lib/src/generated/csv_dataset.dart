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

/// A historical market OHLCV or operational time-series CSV dataset stored locally and synced via Serverpod CRDT.
abstract class CsvDataset
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  CsvDataset._({
    this.id,
    this.spaceId,
    required this.name,
    required this.symbol,
    required this.datasetType,
    required this.rowCount,
    required this.dateRangeStart,
    required this.dateRangeEnd,
    required this.columnsJson,
    required this.rawCsvContent,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CsvDataset({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required String symbol,
    required String datasetType,
    required int rowCount,
    required String dateRangeStart,
    required String dateRangeEnd,
    required String columnsJson,
    required String rawCsvContent,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CsvDatasetImpl;

  factory CsvDataset.fromJson(Map<String, dynamic> jsonSerialization) {
    return CsvDataset(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      symbol: jsonSerialization['symbol'] as String,
      datasetType: jsonSerialization['datasetType'] as String,
      rowCount: jsonSerialization['rowCount'] as int,
      dateRangeStart: jsonSerialization['dateRangeStart'] as String,
      dateRangeEnd: jsonSerialization['dateRangeEnd'] as String,
      columnsJson: jsonSerialization['columnsJson'] as String,
      rawCsvContent: jsonSerialization['rawCsvContent'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = CsvDatasetTable();

  static const db = CsvDatasetRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Display name for the dataset, unique per sync space.
  String name;

  /// Market ticker or operational metric symbol (e.g. NIFTY50, BTC-USD, OPS-THROUGHPUT).
  String symbol;

  /// Dataset schema classification: market_ohlcv or operational_series.
  String datasetType;

  /// Number of parsed data rows in the CSV payload.
  int rowCount;

  /// First timestamp or date string in the dataset.
  String dateRangeStart;

  /// Last timestamp or date string in the dataset.
  String dateRangeEnd;

  /// JSON-encoded array of detected CSV column header names.
  String columnsJson;

  /// Raw CSV text payload for local offline strategy simulation.
  String rawCsvContent;

  /// Timestamp when the dataset was created.
  DateTime createdAt;

  /// Timestamp when the dataset was last modified.
  DateTime updatedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [CsvDataset]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CsvDataset copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    String? symbol,
    String? datasetType,
    int? rowCount,
    String? dateRangeStart,
    String? dateRangeEnd,
    String? columnsJson,
    String? rawCsvContent,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CsvDataset',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'symbol': symbol,
      'datasetType': datasetType,
      'rowCount': rowCount,
      'dateRangeStart': dateRangeStart,
      'dateRangeEnd': dateRangeEnd,
      'columnsJson': columnsJson,
      'rawCsvContent': rawCsvContent,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CsvDataset',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'symbol': symbol,
      'datasetType': datasetType,
      'rowCount': rowCount,
      'dateRangeStart': dateRangeStart,
      'dateRangeEnd': dateRangeEnd,
      'columnsJson': columnsJson,
      'rawCsvContent': rawCsvContent,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static CsvDatasetInclude include() {
    return CsvDatasetInclude._();
  }

  static CsvDatasetIncludeList includeList({
    _is.WhereExpressionBuilder<CsvDatasetTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CsvDatasetTable>? orderBy,
    _is.OrderByListBuilder<CsvDatasetTable>? orderByList,
    CsvDatasetInclude? include,
  }) {
    return CsvDatasetIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CsvDataset.t),
      orderByList: orderByList?.call(CsvDataset.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CsvDatasetImpl extends CsvDataset {
  _CsvDatasetImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required String symbol,
    required String datasetType,
    required int rowCount,
    required String dateRangeStart,
    required String dateRangeEnd,
    required String columnsJson,
    required String rawCsvContent,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         symbol: symbol,
         datasetType: datasetType,
         rowCount: rowCount,
         dateRangeStart: dateRangeStart,
         dateRangeEnd: dateRangeEnd,
         columnsJson: columnsJson,
         rawCsvContent: rawCsvContent,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CsvDataset]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CsvDataset copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    String? symbol,
    String? datasetType,
    int? rowCount,
    String? dateRangeStart,
    String? dateRangeEnd,
    String? columnsJson,
    String? rawCsvContent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CsvDataset(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      datasetType: datasetType ?? this.datasetType,
      rowCount: rowCount ?? this.rowCount,
      dateRangeStart: dateRangeStart ?? this.dateRangeStart,
      dateRangeEnd: dateRangeEnd ?? this.dateRangeEnd,
      columnsJson: columnsJson ?? this.columnsJson,
      rawCsvContent: rawCsvContent ?? this.rawCsvContent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CsvDatasetUpdateTable extends _is.UpdateTable<CsvDatasetTable> {
  CsvDatasetUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> symbol(String value) => _is.ColumnValue(
    table.symbol,
    value,
  );

  _is.ColumnValue<String, String> datasetType(String value) => _is.ColumnValue(
    table.datasetType,
    value,
  );

  _is.ColumnValue<int, int> rowCount(int value) => _is.ColumnValue(
    table.rowCount,
    value,
  );

  _is.ColumnValue<String, String> dateRangeStart(String value) =>
      _is.ColumnValue(
        table.dateRangeStart,
        value,
      );

  _is.ColumnValue<String, String> dateRangeEnd(String value) => _is.ColumnValue(
    table.dateRangeEnd,
    value,
  );

  _is.ColumnValue<String, String> columnsJson(String value) => _is.ColumnValue(
    table.columnsJson,
    value,
  );

  _is.ColumnValue<String, String> rawCsvContent(String value) =>
      _is.ColumnValue(
        table.rawCsvContent,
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

class CsvDatasetTable extends _is.Table<_is.UuidValue?> {
  CsvDatasetTable({super.tableRelation}) : super(tableName: 'csv_datasets') {
    updateTable = CsvDatasetUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    symbol = _is.ColumnString(
      'symbol',
      this,
    );
    datasetType = _is.ColumnString(
      'datasetType',
      this,
    );
    rowCount = _is.ColumnInt(
      'rowCount',
      this,
    );
    dateRangeStart = _is.ColumnString(
      'dateRangeStart',
      this,
    );
    dateRangeEnd = _is.ColumnString(
      'dateRangeEnd',
      this,
    );
    columnsJson = _is.ColumnString(
      'columnsJson',
      this,
    );
    rawCsvContent = _is.ColumnString(
      'rawCsvContent',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final CsvDatasetUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  /// Display name for the dataset, unique per sync space.
  late final _is.ColumnString name;

  /// Market ticker or operational metric symbol (e.g. NIFTY50, BTC-USD, OPS-THROUGHPUT).
  late final _is.ColumnString symbol;

  /// Dataset schema classification: market_ohlcv or operational_series.
  late final _is.ColumnString datasetType;

  /// Number of parsed data rows in the CSV payload.
  late final _is.ColumnInt rowCount;

  /// First timestamp or date string in the dataset.
  late final _is.ColumnString dateRangeStart;

  /// Last timestamp or date string in the dataset.
  late final _is.ColumnString dateRangeEnd;

  /// JSON-encoded array of detected CSV column header names.
  late final _is.ColumnString columnsJson;

  /// Raw CSV text payload for local offline strategy simulation.
  late final _is.ColumnString rawCsvContent;

  /// Timestamp when the dataset was created.
  late final _is.ColumnDateTime createdAt;

  /// Timestamp when the dataset was last modified.
  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    name,
    symbol,
    datasetType,
    rowCount,
    dateRangeStart,
    dateRangeEnd,
    columnsJson,
    rawCsvContent,
    createdAt,
    updatedAt,
  ];
}

class CsvDatasetInclude extends _is.IncludeObject {
  CsvDatasetInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => CsvDataset.t;
}

class CsvDatasetIncludeList extends _is.IncludeList {
  CsvDatasetIncludeList._({
    _is.WhereExpressionBuilder<CsvDatasetTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CsvDataset.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => CsvDataset.t;
}

class CsvDatasetRepository {
  const CsvDatasetRepository._();

  /// Returns a list of [CsvDataset]s matching the given query parameters.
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
  Future<List<CsvDataset>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CsvDatasetTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CsvDatasetTable>? orderBy,
    _is.OrderByListBuilder<CsvDatasetTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CsvDataset>(
      where: where?.call(CsvDataset.t),
      orderBy: orderBy?.call(CsvDataset.t),
      orderByList: orderByList?.call(CsvDataset.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CsvDataset]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CsvDataset.t`.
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
  _ida.Stream<List<CsvDataset>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CsvDatasetTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CsvDatasetTable>? orderBy,
    _is.OrderByListBuilder<CsvDatasetTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CsvDataset>(
      where: where?.call(CsvDataset.t),
      orderBy: orderBy?.call(CsvDataset.t),
      orderByList: orderByList?.call(CsvDataset.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CsvDataset] matching the given query parameters.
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
  Future<CsvDataset?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CsvDatasetTable>? where,
    int? offset,
    _is.OrderByBuilder<CsvDatasetTable>? orderBy,
    _is.OrderByListBuilder<CsvDatasetTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CsvDataset>(
      where: where?.call(CsvDataset.t),
      orderBy: orderBy?.call(CsvDataset.t),
      orderByList: orderByList?.call(CsvDataset.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CsvDataset] by its [id] or null if no such row exists.
  Future<CsvDataset?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CsvDataset>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CsvDataset]s in the list and returns the inserted rows.
  ///
  /// The returned [CsvDataset]s will have their `id` fields set.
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
  Future<List<CsvDataset>> insert(
    _is.DatabaseSession session,
    List<CsvDataset> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CsvDataset>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CsvDataset] and returns the inserted row.
  ///
  /// The returned [CsvDataset] will have its `id` field set.
  Future<CsvDataset> insertRow(
    _is.DatabaseSession session,
    CsvDataset row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CsvDataset>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CsvDataset]s in the list and returns the resulting rows.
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
  /// The returned [CsvDataset]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CsvDataset>> upsert(
    _is.DatabaseSession session,
    List<CsvDataset> rows, {
    required _is.ColumnSelections<CsvDatasetTable> conflictColumns,
    _is.ColumnSelections<CsvDatasetTable>? updateColumns,
    _is.WhereExpressionBuilder<CsvDatasetTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CsvDataset>(
      rows,
      conflictColumns: conflictColumns(CsvDataset.t),
      updateColumns: updateColumns?.call(CsvDataset.t),
      updateWhere: updateWhere?.call(CsvDataset.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CsvDataset] and returns the resulting row.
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
  /// The returned [CsvDataset] will have its `id` field set.
  Future<CsvDataset?> upsertRow(
    _is.DatabaseSession session,
    CsvDataset row, {
    required _is.ColumnSelections<CsvDatasetTable> conflictColumns,
    _is.ColumnSelections<CsvDatasetTable>? updateColumns,
    _is.WhereExpressionBuilder<CsvDatasetTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CsvDataset>(
      row,
      conflictColumns: conflictColumns(CsvDataset.t),
      updateColumns: updateColumns?.call(CsvDataset.t),
      updateWhere: updateWhere?.call(CsvDataset.t),
      transaction: transaction,
    );
  }

  /// Updates all [CsvDataset]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CsvDataset>> update(
    _is.DatabaseSession session,
    List<CsvDataset> rows, {
    _is.ColumnSelections<CsvDatasetTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CsvDataset>(
      rows,
      columns: columns?.call(CsvDataset.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CsvDataset]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CsvDataset> updateRow(
    _is.DatabaseSession session,
    CsvDataset row, {
    _is.ColumnSelections<CsvDatasetTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CsvDataset>(
      row,
      columns: columns?.call(CsvDataset.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CsvDataset] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CsvDataset?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<CsvDatasetUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CsvDataset>(
      id,
      columnValues: columnValues(CsvDataset.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CsvDataset]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CsvDataset>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CsvDatasetUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CsvDatasetTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CsvDatasetTable>? orderBy,
    _is.OrderByListBuilder<CsvDatasetTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CsvDataset>(
      columnValues: columnValues(CsvDataset.t.updateTable),
      where: where(CsvDataset.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CsvDataset.t),
      orderByList: orderByList?.call(CsvDataset.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CsvDataset]s in the list and returns the deleted rows.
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
  Future<List<CsvDataset>> delete(
    _is.DatabaseSession session,
    List<CsvDataset> rows, {
    _is.OrderByBuilder<CsvDatasetTable>? orderBy,
    _is.OrderByListBuilder<CsvDatasetTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CsvDataset>(
      rows,
      orderBy: orderBy?.call(CsvDataset.t),
      orderByList: orderByList?.call(CsvDataset.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CsvDataset].
  Future<CsvDataset> deleteRow(
    _is.DatabaseSession session,
    CsvDataset row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CsvDataset>(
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
  Future<List<CsvDataset>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CsvDatasetTable> where,
    _is.OrderByBuilder<CsvDatasetTable>? orderBy,
    _is.OrderByListBuilder<CsvDatasetTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CsvDataset>(
      where: where(CsvDataset.t),
      orderBy: orderBy?.call(CsvDataset.t),
      orderByList: orderByList?.call(CsvDataset.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CsvDatasetTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CsvDataset>(
      where: where?.call(CsvDataset.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CsvDataset] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CsvDatasetTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CsvDataset>(
      where: where(CsvDataset.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
