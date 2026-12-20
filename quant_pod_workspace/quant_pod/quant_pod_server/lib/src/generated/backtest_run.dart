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

/// Result summary and equity curve time-series for a single strategy backtest execution.
abstract class BacktestRun
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  BacktestRun._({
    this.id,
    this.spaceId,
    required this.datasetId,
    required this.strategyId,
    required this.runCode,
    required this.initialCapital,
    required this.finalEquity,
    required this.totalReturnPct,
    required this.maxDrawdownPct,
    required this.sharpeRatio,
    required this.winRatePct,
    required this.totalTrades,
    required this.equityCurveJson,
    required this.executedAt,
  });

  factory BacktestRun({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue datasetId,
    required _is.UuidValue strategyId,
    required String runCode,
    required double initialCapital,
    required double finalEquity,
    required double totalReturnPct,
    required double maxDrawdownPct,
    required double sharpeRatio,
    required double winRatePct,
    required int totalTrades,
    required String equityCurveJson,
    required DateTime executedAt,
  }) = _BacktestRunImpl;

  factory BacktestRun.fromJson(Map<String, dynamic> jsonSerialization) {
    return BacktestRun(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      datasetId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['datasetId'],
      ),
      strategyId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['strategyId'],
      ),
      runCode: jsonSerialization['runCode'] as String,
      initialCapital: (jsonSerialization['initialCapital'] as num).toDouble(),
      finalEquity: (jsonSerialization['finalEquity'] as num).toDouble(),
      totalReturnPct: (jsonSerialization['totalReturnPct'] as num).toDouble(),
      maxDrawdownPct: (jsonSerialization['maxDrawdownPct'] as num).toDouble(),
      sharpeRatio: (jsonSerialization['sharpeRatio'] as num).toDouble(),
      winRatePct: (jsonSerialization['winRatePct'] as num).toDouble(),
      totalTrades: jsonSerialization['totalTrades'] as int,
      equityCurveJson: jsonSerialization['equityCurveJson'] as String,
      executedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['executedAt'],
      ),
    );
  }

  static final t = BacktestRunTable();

  static const db = BacktestRunRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Foreign key to the CSV dataset used in this run.
  _is.UuidValue datasetId;

  /// Foreign key to the strategy rule executed in this run.
  _is.UuidValue strategyId;

  /// Human-readable run identifier (e.g. BT-001), unique per sync space.
  String runCode;

  /// Starting capital used for this backtest.
  double initialCapital;

  /// Ending portfolio equity after the final bar.
  double finalEquity;

  /// Total cumulative return percentage.
  double totalReturnPct;

  /// Maximum peak-to-trough drawdown percentage.
  double maxDrawdownPct;

  /// Annualized Sharpe ratio of the strategy equity curve.
  double sharpeRatio;

  /// Percentage of closed trades that finished profitable.
  double winRatePct;

  /// Total number of executed trades.
  int totalTrades;

  /// JSON-encoded array of equity curve points with date, equity, drawdownPct, and benchmark.
  String equityCurveJson;

  /// Timestamp when the backtest was executed.
  DateTime executedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [BacktestRun]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  BacktestRun copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    _is.UuidValue? datasetId,
    _is.UuidValue? strategyId,
    String? runCode,
    double? initialCapital,
    double? finalEquity,
    double? totalReturnPct,
    double? maxDrawdownPct,
    double? sharpeRatio,
    double? winRatePct,
    int? totalTrades,
    String? equityCurveJson,
    DateTime? executedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BacktestRun',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'datasetId': datasetId.toJson(),
      'strategyId': strategyId.toJson(),
      'runCode': runCode,
      'initialCapital': initialCapital,
      'finalEquity': finalEquity,
      'totalReturnPct': totalReturnPct,
      'maxDrawdownPct': maxDrawdownPct,
      'sharpeRatio': sharpeRatio,
      'winRatePct': winRatePct,
      'totalTrades': totalTrades,
      'equityCurveJson': equityCurveJson,
      'executedAt': executedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BacktestRun',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'datasetId': datasetId.toJson(),
      'strategyId': strategyId.toJson(),
      'runCode': runCode,
      'initialCapital': initialCapital,
      'finalEquity': finalEquity,
      'totalReturnPct': totalReturnPct,
      'maxDrawdownPct': maxDrawdownPct,
      'sharpeRatio': sharpeRatio,
      'winRatePct': winRatePct,
      'totalTrades': totalTrades,
      'equityCurveJson': equityCurveJson,
      'executedAt': executedAt.toJson(),
    };
  }

  static BacktestRunInclude include() {
    return BacktestRunInclude._();
  }

  static BacktestRunIncludeList includeList({
    _is.WhereExpressionBuilder<BacktestRunTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BacktestRunTable>? orderBy,
    _is.OrderByListBuilder<BacktestRunTable>? orderByList,
    BacktestRunInclude? include,
  }) {
    return BacktestRunIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BacktestRun.t),
      orderByList: orderByList?.call(BacktestRun.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BacktestRunImpl extends BacktestRun {
  _BacktestRunImpl({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue datasetId,
    required _is.UuidValue strategyId,
    required String runCode,
    required double initialCapital,
    required double finalEquity,
    required double totalReturnPct,
    required double maxDrawdownPct,
    required double sharpeRatio,
    required double winRatePct,
    required int totalTrades,
    required String equityCurveJson,
    required DateTime executedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         datasetId: datasetId,
         strategyId: strategyId,
         runCode: runCode,
         initialCapital: initialCapital,
         finalEquity: finalEquity,
         totalReturnPct: totalReturnPct,
         maxDrawdownPct: maxDrawdownPct,
         sharpeRatio: sharpeRatio,
         winRatePct: winRatePct,
         totalTrades: totalTrades,
         equityCurveJson: equityCurveJson,
         executedAt: executedAt,
       );

  /// Returns a shallow copy of this [BacktestRun]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  BacktestRun copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _is.UuidValue? datasetId,
    _is.UuidValue? strategyId,
    String? runCode,
    double? initialCapital,
    double? finalEquity,
    double? totalReturnPct,
    double? maxDrawdownPct,
    double? sharpeRatio,
    double? winRatePct,
    int? totalTrades,
    String? equityCurveJson,
    DateTime? executedAt,
  }) {
    return BacktestRun(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      datasetId: datasetId ?? this.datasetId,
      strategyId: strategyId ?? this.strategyId,
      runCode: runCode ?? this.runCode,
      initialCapital: initialCapital ?? this.initialCapital,
      finalEquity: finalEquity ?? this.finalEquity,
      totalReturnPct: totalReturnPct ?? this.totalReturnPct,
      maxDrawdownPct: maxDrawdownPct ?? this.maxDrawdownPct,
      sharpeRatio: sharpeRatio ?? this.sharpeRatio,
      winRatePct: winRatePct ?? this.winRatePct,
      totalTrades: totalTrades ?? this.totalTrades,
      equityCurveJson: equityCurveJson ?? this.equityCurveJson,
      executedAt: executedAt ?? this.executedAt,
    );
  }
}

class BacktestRunUpdateTable extends _is.UpdateTable<BacktestRunTable> {
  BacktestRunUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> datasetId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.datasetId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> strategyId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.strategyId,
    value,
  );

  _is.ColumnValue<String, String> runCode(String value) => _is.ColumnValue(
    table.runCode,
    value,
  );

  _is.ColumnValue<double, double> initialCapital(double value) =>
      _is.ColumnValue(
        table.initialCapital,
        value,
      );

  _is.ColumnValue<double, double> finalEquity(double value) => _is.ColumnValue(
    table.finalEquity,
    value,
  );

  _is.ColumnValue<double, double> totalReturnPct(double value) =>
      _is.ColumnValue(
        table.totalReturnPct,
        value,
      );

  _is.ColumnValue<double, double> maxDrawdownPct(double value) =>
      _is.ColumnValue(
        table.maxDrawdownPct,
        value,
      );

  _is.ColumnValue<double, double> sharpeRatio(double value) => _is.ColumnValue(
    table.sharpeRatio,
    value,
  );

  _is.ColumnValue<double, double> winRatePct(double value) => _is.ColumnValue(
    table.winRatePct,
    value,
  );

  _is.ColumnValue<int, int> totalTrades(int value) => _is.ColumnValue(
    table.totalTrades,
    value,
  );

  _is.ColumnValue<String, String> equityCurveJson(String value) =>
      _is.ColumnValue(
        table.equityCurveJson,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> executedAt(DateTime value) =>
      _is.ColumnValue(
        table.executedAt,
        value,
      );
}

class BacktestRunTable extends _is.Table<_is.UuidValue?> {
  BacktestRunTable({super.tableRelation}) : super(tableName: 'backtest_runs') {
    updateTable = BacktestRunUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    datasetId = _is.ColumnUuid(
      'datasetId',
      this,
    );
    strategyId = _is.ColumnUuid(
      'strategyId',
      this,
    );
    runCode = _is.ColumnString(
      'runCode',
      this,
    );
    initialCapital = _is.ColumnDouble(
      'initialCapital',
      this,
    );
    finalEquity = _is.ColumnDouble(
      'finalEquity',
      this,
    );
    totalReturnPct = _is.ColumnDouble(
      'totalReturnPct',
      this,
    );
    maxDrawdownPct = _is.ColumnDouble(
      'maxDrawdownPct',
      this,
    );
    sharpeRatio = _is.ColumnDouble(
      'sharpeRatio',
      this,
    );
    winRatePct = _is.ColumnDouble(
      'winRatePct',
      this,
    );
    totalTrades = _is.ColumnInt(
      'totalTrades',
      this,
    );
    equityCurveJson = _is.ColumnString(
      'equityCurveJson',
      this,
    );
    executedAt = _is.ColumnDateTime(
      'executedAt',
      this,
    );
  }

  late final BacktestRunUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  /// Foreign key to the CSV dataset used in this run.
  late final _is.ColumnUuid datasetId;

  /// Foreign key to the strategy rule executed in this run.
  late final _is.ColumnUuid strategyId;

  /// Human-readable run identifier (e.g. BT-001), unique per sync space.
  late final _is.ColumnString runCode;

  /// Starting capital used for this backtest.
  late final _is.ColumnDouble initialCapital;

  /// Ending portfolio equity after the final bar.
  late final _is.ColumnDouble finalEquity;

  /// Total cumulative return percentage.
  late final _is.ColumnDouble totalReturnPct;

  /// Maximum peak-to-trough drawdown percentage.
  late final _is.ColumnDouble maxDrawdownPct;

  /// Annualized Sharpe ratio of the strategy equity curve.
  late final _is.ColumnDouble sharpeRatio;

  /// Percentage of closed trades that finished profitable.
  late final _is.ColumnDouble winRatePct;

  /// Total number of executed trades.
  late final _is.ColumnInt totalTrades;

  /// JSON-encoded array of equity curve points with date, equity, drawdownPct, and benchmark.
  late final _is.ColumnString equityCurveJson;

  /// Timestamp when the backtest was executed.
  late final _is.ColumnDateTime executedAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    datasetId,
    strategyId,
    runCode,
    initialCapital,
    finalEquity,
    totalReturnPct,
    maxDrawdownPct,
    sharpeRatio,
    winRatePct,
    totalTrades,
    equityCurveJson,
    executedAt,
  ];
}

class BacktestRunInclude extends _is.IncludeObject {
  BacktestRunInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => BacktestRun.t;
}

class BacktestRunIncludeList extends _is.IncludeList {
  BacktestRunIncludeList._({
    _is.WhereExpressionBuilder<BacktestRunTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(BacktestRun.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => BacktestRun.t;
}

class BacktestRunRepository {
  const BacktestRunRepository._();

  /// Returns a list of [BacktestRun]s matching the given query parameters.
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
  Future<List<BacktestRun>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BacktestRunTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BacktestRunTable>? orderBy,
    _is.OrderByListBuilder<BacktestRunTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<BacktestRun>(
      where: where?.call(BacktestRun.t),
      orderBy: orderBy?.call(BacktestRun.t),
      orderByList: orderByList?.call(BacktestRun.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [BacktestRun]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `BacktestRun.t`.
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
  _ida.Stream<List<BacktestRun>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BacktestRunTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BacktestRunTable>? orderBy,
    _is.OrderByListBuilder<BacktestRunTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<BacktestRun>(
      where: where?.call(BacktestRun.t),
      orderBy: orderBy?.call(BacktestRun.t),
      orderByList: orderByList?.call(BacktestRun.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [BacktestRun] matching the given query parameters.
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
  Future<BacktestRun?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BacktestRunTable>? where,
    int? offset,
    _is.OrderByBuilder<BacktestRunTable>? orderBy,
    _is.OrderByListBuilder<BacktestRunTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<BacktestRun>(
      where: where?.call(BacktestRun.t),
      orderBy: orderBy?.call(BacktestRun.t),
      orderByList: orderByList?.call(BacktestRun.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [BacktestRun] by its [id] or null if no such row exists.
  Future<BacktestRun?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<BacktestRun>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [BacktestRun]s in the list and returns the inserted rows.
  ///
  /// The returned [BacktestRun]s will have their `id` fields set.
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
  Future<List<BacktestRun>> insert(
    _is.DatabaseSession session,
    List<BacktestRun> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<BacktestRun>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [BacktestRun] and returns the inserted row.
  ///
  /// The returned [BacktestRun] will have its `id` field set.
  Future<BacktestRun> insertRow(
    _is.DatabaseSession session,
    BacktestRun row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<BacktestRun>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [BacktestRun]s in the list and returns the resulting rows.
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
  /// The returned [BacktestRun]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BacktestRun>> upsert(
    _is.DatabaseSession session,
    List<BacktestRun> rows, {
    required _is.ColumnSelections<BacktestRunTable> conflictColumns,
    _is.ColumnSelections<BacktestRunTable>? updateColumns,
    _is.WhereExpressionBuilder<BacktestRunTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<BacktestRun>(
      rows,
      conflictColumns: conflictColumns(BacktestRun.t),
      updateColumns: updateColumns?.call(BacktestRun.t),
      updateWhere: updateWhere?.call(BacktestRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [BacktestRun] and returns the resulting row.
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
  /// The returned [BacktestRun] will have its `id` field set.
  Future<BacktestRun?> upsertRow(
    _is.DatabaseSession session,
    BacktestRun row, {
    required _is.ColumnSelections<BacktestRunTable> conflictColumns,
    _is.ColumnSelections<BacktestRunTable>? updateColumns,
    _is.WhereExpressionBuilder<BacktestRunTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<BacktestRun>(
      row,
      conflictColumns: conflictColumns(BacktestRun.t),
      updateColumns: updateColumns?.call(BacktestRun.t),
      updateWhere: updateWhere?.call(BacktestRun.t),
      transaction: transaction,
    );
  }

  /// Updates all [BacktestRun]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BacktestRun>> update(
    _is.DatabaseSession session,
    List<BacktestRun> rows, {
    _is.ColumnSelections<BacktestRunTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<BacktestRun>(
      rows,
      columns: columns?.call(BacktestRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [BacktestRun]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<BacktestRun> updateRow(
    _is.DatabaseSession session,
    BacktestRun row, {
    _is.ColumnSelections<BacktestRunTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<BacktestRun>(
      row,
      columns: columns?.call(BacktestRun.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BacktestRun] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<BacktestRun?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<BacktestRunUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<BacktestRun>(
      id,
      columnValues: columnValues(BacktestRun.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [BacktestRun]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BacktestRun>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<BacktestRunUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<BacktestRunTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BacktestRunTable>? orderBy,
    _is.OrderByListBuilder<BacktestRunTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<BacktestRun>(
      columnValues: columnValues(BacktestRun.t.updateTable),
      where: where(BacktestRun.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BacktestRun.t),
      orderByList: orderByList?.call(BacktestRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [BacktestRun]s in the list and returns the deleted rows.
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
  Future<List<BacktestRun>> delete(
    _is.DatabaseSession session,
    List<BacktestRun> rows, {
    _is.OrderByBuilder<BacktestRunTable>? orderBy,
    _is.OrderByListBuilder<BacktestRunTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<BacktestRun>(
      rows,
      orderBy: orderBy?.call(BacktestRun.t),
      orderByList: orderByList?.call(BacktestRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [BacktestRun].
  Future<BacktestRun> deleteRow(
    _is.DatabaseSession session,
    BacktestRun row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<BacktestRun>(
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
  Future<List<BacktestRun>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BacktestRunTable> where,
    _is.OrderByBuilder<BacktestRunTable>? orderBy,
    _is.OrderByListBuilder<BacktestRunTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<BacktestRun>(
      where: where(BacktestRun.t),
      orderBy: orderBy?.call(BacktestRun.t),
      orderByList: orderByList?.call(BacktestRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BacktestRunTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<BacktestRun>(
      where: where?.call(BacktestRun.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [BacktestRun] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BacktestRunTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<BacktestRun>(
      where: where(BacktestRun.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
