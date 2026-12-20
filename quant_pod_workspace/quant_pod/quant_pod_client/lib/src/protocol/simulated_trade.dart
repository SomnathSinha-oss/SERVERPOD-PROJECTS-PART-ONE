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

/// Individual simulated trade ledger entry produced by a backtest run.
abstract class SimulatedTrade
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  SimulatedTrade._({
    this.id,
    this.spaceId,
    required this.runId,
    required this.entryDate,
    required this.exitDate,
    required this.side,
    required this.entryPrice,
    required this.exitPrice,
    required this.quantity,
    required this.pnlAmount,
    required this.pnlPct,
    required this.exitReason,
  });

  factory SimulatedTrade({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue runId,
    required String entryDate,
    required String exitDate,
    required String side,
    required double entryPrice,
    required double exitPrice,
    required double quantity,
    required double pnlAmount,
    required double pnlPct,
    required String exitReason,
  }) = _SimulatedTradeImpl;

  factory SimulatedTrade.fromJson(Map<String, dynamic> jsonSerialization) {
    return SimulatedTrade(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      runId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['runId']),
      entryDate: jsonSerialization['entryDate'] as String,
      exitDate: jsonSerialization['exitDate'] as String,
      side: jsonSerialization['side'] as String,
      entryPrice: (jsonSerialization['entryPrice'] as num).toDouble(),
      exitPrice: (jsonSerialization['exitPrice'] as num).toDouble(),
      quantity: (jsonSerialization['quantity'] as num).toDouble(),
      pnlAmount: (jsonSerialization['pnlAmount'] as num).toDouble(),
      pnlPct: (jsonSerialization['pnlPct'] as num).toDouble(),
      exitReason: jsonSerialization['exitReason'] as String,
    );
  }

  static final t = SimulatedTradeTable();

  static const db = SimulatedTradeRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Foreign key to the parent backtest run.
  _isc.UuidValue runId;

  /// Entry bar date or timestamp string.
  String entryDate;

  /// Exit bar date or timestamp string.
  String exitDate;

  /// Position direction: long or short.
  String side;

  /// Simulated execution price at entry.
  double entryPrice;

  /// Simulated execution price at exit.
  double exitPrice;

  /// Position quantity or units traded.
  double quantity;

  /// Net profit or loss in currency units after fees.
  double pnlAmount;

  /// Net percentage return for this trade.
  double pnlPct;

  /// Reason the position was closed: signal, stop_loss, take_profit, or end_of_data.
  String exitReason;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [SimulatedTrade]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SimulatedTrade copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? runId,
    String? entryDate,
    String? exitDate,
    String? side,
    double? entryPrice,
    double? exitPrice,
    double? quantity,
    double? pnlAmount,
    double? pnlPct,
    String? exitReason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SimulatedTrade',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'runId': runId.toJson(),
      'entryDate': entryDate,
      'exitDate': exitDate,
      'side': side,
      'entryPrice': entryPrice,
      'exitPrice': exitPrice,
      'quantity': quantity,
      'pnlAmount': pnlAmount,
      'pnlPct': pnlPct,
      'exitReason': exitReason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SimulatedTrade',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'runId': runId.toJson(),
      'entryDate': entryDate,
      'exitDate': exitDate,
      'side': side,
      'entryPrice': entryPrice,
      'exitPrice': exitPrice,
      'quantity': quantity,
      'pnlAmount': pnlAmount,
      'pnlPct': pnlPct,
      'exitReason': exitReason,
    };
  }

  static SimulatedTradeInclude include() {
    return SimulatedTradeInclude._();
  }

  static SimulatedTradeIncludeList includeList({
    _isd.WhereExpressionBuilder<SimulatedTradeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SimulatedTradeTable>? orderBy,
    _isd.OrderByListBuilder<SimulatedTradeTable>? orderByList,
    SimulatedTradeInclude? include,
  }) {
    return SimulatedTradeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SimulatedTrade.t),
      orderByList: orderByList?.call(SimulatedTrade.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SimulatedTradeImpl extends SimulatedTrade {
  _SimulatedTradeImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue runId,
    required String entryDate,
    required String exitDate,
    required String side,
    required double entryPrice,
    required double exitPrice,
    required double quantity,
    required double pnlAmount,
    required double pnlPct,
    required String exitReason,
  }) : super._(
         id: id,
         spaceId: spaceId,
         runId: runId,
         entryDate: entryDate,
         exitDate: exitDate,
         side: side,
         entryPrice: entryPrice,
         exitPrice: exitPrice,
         quantity: quantity,
         pnlAmount: pnlAmount,
         pnlPct: pnlPct,
         exitReason: exitReason,
       );

  /// Returns a shallow copy of this [SimulatedTrade]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SimulatedTrade copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? runId,
    String? entryDate,
    String? exitDate,
    String? side,
    double? entryPrice,
    double? exitPrice,
    double? quantity,
    double? pnlAmount,
    double? pnlPct,
    String? exitReason,
  }) {
    return SimulatedTrade(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      runId: runId ?? this.runId,
      entryDate: entryDate ?? this.entryDate,
      exitDate: exitDate ?? this.exitDate,
      side: side ?? this.side,
      entryPrice: entryPrice ?? this.entryPrice,
      exitPrice: exitPrice ?? this.exitPrice,
      quantity: quantity ?? this.quantity,
      pnlAmount: pnlAmount ?? this.pnlAmount,
      pnlPct: pnlPct ?? this.pnlPct,
      exitReason: exitReason ?? this.exitReason,
    );
  }
}

class SimulatedTradeUpdateTable extends _isd.UpdateTable<SimulatedTradeTable> {
  SimulatedTradeUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> runId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.runId,
    value,
  );

  _isd.ColumnValue<String, String> entryDate(String value) => _isd.ColumnValue(
    table.entryDate,
    value,
  );

  _isd.ColumnValue<String, String> exitDate(String value) => _isd.ColumnValue(
    table.exitDate,
    value,
  );

  _isd.ColumnValue<String, String> side(String value) => _isd.ColumnValue(
    table.side,
    value,
  );

  _isd.ColumnValue<double, double> entryPrice(double value) => _isd.ColumnValue(
    table.entryPrice,
    value,
  );

  _isd.ColumnValue<double, double> exitPrice(double value) => _isd.ColumnValue(
    table.exitPrice,
    value,
  );

  _isd.ColumnValue<double, double> quantity(double value) => _isd.ColumnValue(
    table.quantity,
    value,
  );

  _isd.ColumnValue<double, double> pnlAmount(double value) => _isd.ColumnValue(
    table.pnlAmount,
    value,
  );

  _isd.ColumnValue<double, double> pnlPct(double value) => _isd.ColumnValue(
    table.pnlPct,
    value,
  );

  _isd.ColumnValue<String, String> exitReason(String value) => _isd.ColumnValue(
    table.exitReason,
    value,
  );
}

class SimulatedTradeTable extends _isd.Table<_isc.UuidValue?> {
  SimulatedTradeTable({super.tableRelation})
    : super(tableName: 'simulated_trades') {
    updateTable = SimulatedTradeUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    runId = _isd.ColumnUuid(
      'runId',
      this,
    );
    entryDate = _isd.ColumnString(
      'entryDate',
      this,
    );
    exitDate = _isd.ColumnString(
      'exitDate',
      this,
    );
    side = _isd.ColumnString(
      'side',
      this,
    );
    entryPrice = _isd.ColumnDouble(
      'entryPrice',
      this,
    );
    exitPrice = _isd.ColumnDouble(
      'exitPrice',
      this,
    );
    quantity = _isd.ColumnDouble(
      'quantity',
      this,
    );
    pnlAmount = _isd.ColumnDouble(
      'pnlAmount',
      this,
    );
    pnlPct = _isd.ColumnDouble(
      'pnlPct',
      this,
    );
    exitReason = _isd.ColumnString(
      'exitReason',
      this,
    );
  }

  late final SimulatedTradeUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  /// Foreign key to the parent backtest run.
  late final _isd.ColumnUuid runId;

  /// Entry bar date or timestamp string.
  late final _isd.ColumnString entryDate;

  /// Exit bar date or timestamp string.
  late final _isd.ColumnString exitDate;

  /// Position direction: long or short.
  late final _isd.ColumnString side;

  /// Simulated execution price at entry.
  late final _isd.ColumnDouble entryPrice;

  /// Simulated execution price at exit.
  late final _isd.ColumnDouble exitPrice;

  /// Position quantity or units traded.
  late final _isd.ColumnDouble quantity;

  /// Net profit or loss in currency units after fees.
  late final _isd.ColumnDouble pnlAmount;

  /// Net percentage return for this trade.
  late final _isd.ColumnDouble pnlPct;

  /// Reason the position was closed: signal, stop_loss, take_profit, or end_of_data.
  late final _isd.ColumnString exitReason;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    runId,
    entryDate,
    exitDate,
    side,
    entryPrice,
    exitPrice,
    quantity,
    pnlAmount,
    pnlPct,
    exitReason,
  ];
}

class SimulatedTradeInclude extends _isd.IncludeObject {
  SimulatedTradeInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => SimulatedTrade.t;
}

class SimulatedTradeIncludeList extends _isd.IncludeList {
  SimulatedTradeIncludeList._({
    _isd.WhereExpressionBuilder<SimulatedTradeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SimulatedTrade.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => SimulatedTrade.t;
}

class SimulatedTradeRepository {
  const SimulatedTradeRepository._();

  /// Returns a list of [SimulatedTrade]s matching the given query parameters.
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
  Future<List<SimulatedTrade>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SimulatedTradeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SimulatedTradeTable>? orderBy,
    _isd.OrderByListBuilder<SimulatedTradeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SimulatedTrade>(
      where: where?.call(SimulatedTrade.t),
      orderBy: orderBy?.call(SimulatedTrade.t),
      orderByList: orderByList?.call(SimulatedTrade.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SimulatedTrade]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SimulatedTrade.t`.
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
  _ida.Stream<List<SimulatedTrade>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SimulatedTradeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SimulatedTradeTable>? orderBy,
    _isd.OrderByListBuilder<SimulatedTradeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SimulatedTrade>(
      where: where?.call(SimulatedTrade.t),
      orderBy: orderBy?.call(SimulatedTrade.t),
      orderByList: orderByList?.call(SimulatedTrade.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SimulatedTrade] matching the given query parameters.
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
  Future<SimulatedTrade?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SimulatedTradeTable>? where,
    int? offset,
    _isd.OrderByBuilder<SimulatedTradeTable>? orderBy,
    _isd.OrderByListBuilder<SimulatedTradeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SimulatedTrade>(
      where: where?.call(SimulatedTrade.t),
      orderBy: orderBy?.call(SimulatedTrade.t),
      orderByList: orderByList?.call(SimulatedTrade.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SimulatedTrade] by its [id] or null if no such row exists.
  Future<SimulatedTrade?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SimulatedTrade>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SimulatedTrade]s in the list and returns the inserted rows.
  ///
  /// The returned [SimulatedTrade]s will have their `id` fields set.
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
  Future<List<SimulatedTrade>> insert(
    _isd.DatabaseSession session,
    List<SimulatedTrade> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SimulatedTrade>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SimulatedTrade] and returns the inserted row.
  ///
  /// The returned [SimulatedTrade] will have its `id` field set.
  Future<SimulatedTrade> insertRow(
    _isd.DatabaseSession session,
    SimulatedTrade row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<SimulatedTrade>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SimulatedTrade]s in the list and returns the resulting rows.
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
  /// The returned [SimulatedTrade]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SimulatedTrade>> upsert(
    _isd.DatabaseSession session,
    List<SimulatedTrade> rows, {
    required _isd.ColumnSelections<SimulatedTradeTable> conflictColumns,
    _isd.ColumnSelections<SimulatedTradeTable>? updateColumns,
    _isd.WhereExpressionBuilder<SimulatedTradeTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SimulatedTrade>(
      rows,
      conflictColumns: conflictColumns(SimulatedTrade.t),
      updateColumns: updateColumns?.call(SimulatedTrade.t),
      updateWhere: updateWhere?.call(SimulatedTrade.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SimulatedTrade] and returns the resulting row.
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
  /// The returned [SimulatedTrade] will have its `id` field set.
  Future<SimulatedTrade?> upsertRow(
    _isd.DatabaseSession session,
    SimulatedTrade row, {
    required _isd.ColumnSelections<SimulatedTradeTable> conflictColumns,
    _isd.ColumnSelections<SimulatedTradeTable>? updateColumns,
    _isd.WhereExpressionBuilder<SimulatedTradeTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SimulatedTrade>(
      row,
      conflictColumns: conflictColumns(SimulatedTrade.t),
      updateColumns: updateColumns?.call(SimulatedTrade.t),
      updateWhere: updateWhere?.call(SimulatedTrade.t),
      transaction: transaction,
    );
  }

  /// Updates all [SimulatedTrade]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SimulatedTrade>> update(
    _isd.DatabaseSession session,
    List<SimulatedTrade> rows, {
    _isd.ColumnSelections<SimulatedTradeTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SimulatedTrade>(
      rows,
      columns: columns?.call(SimulatedTrade.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SimulatedTrade]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SimulatedTrade> updateRow(
    _isd.DatabaseSession session,
    SimulatedTrade row, {
    _isd.ColumnSelections<SimulatedTradeTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<SimulatedTrade>(
      row,
      columns: columns?.call(SimulatedTrade.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SimulatedTrade] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SimulatedTrade?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<SimulatedTradeUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<SimulatedTrade>(
      id,
      columnValues: columnValues(SimulatedTrade.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SimulatedTrade]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SimulatedTrade>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<SimulatedTradeUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<SimulatedTradeTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SimulatedTradeTable>? orderBy,
    _isd.OrderByListBuilder<SimulatedTradeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SimulatedTrade>(
      columnValues: columnValues(SimulatedTrade.t.updateTable),
      where: where(SimulatedTrade.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SimulatedTrade.t),
      orderByList: orderByList?.call(SimulatedTrade.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SimulatedTrade]s in the list and returns the deleted rows.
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
  Future<List<SimulatedTrade>> delete(
    _isd.DatabaseSession session,
    List<SimulatedTrade> rows, {
    _isd.OrderByBuilder<SimulatedTradeTable>? orderBy,
    _isd.OrderByListBuilder<SimulatedTradeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SimulatedTrade>(
      rows,
      orderBy: orderBy?.call(SimulatedTrade.t),
      orderByList: orderByList?.call(SimulatedTrade.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SimulatedTrade].
  Future<SimulatedTrade> deleteRow(
    _isd.DatabaseSession session,
    SimulatedTrade row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SimulatedTrade>(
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
  Future<List<SimulatedTrade>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<SimulatedTradeTable> where,
    _isd.OrderByBuilder<SimulatedTradeTable>? orderBy,
    _isd.OrderByListBuilder<SimulatedTradeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SimulatedTrade>(
      where: where(SimulatedTrade.t),
      orderBy: orderBy?.call(SimulatedTrade.t),
      orderByList: orderByList?.call(SimulatedTrade.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SimulatedTradeTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<SimulatedTrade>(
      where: where?.call(SimulatedTrade.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SimulatedTrade] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<SimulatedTradeTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SimulatedTrade>(
      where: where(SimulatedTrade.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
