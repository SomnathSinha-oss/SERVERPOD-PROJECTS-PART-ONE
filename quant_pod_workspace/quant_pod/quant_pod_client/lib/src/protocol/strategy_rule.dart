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

/// A configurable quantitative or operational simulation strategy rule stored locally and synced via Serverpod CRDT.
abstract class StrategyRule
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  StrategyRule._({
    this.id,
    this.spaceId,
    required this.name,
    required this.ruleType,
    required this.paramsJson,
    double? initialCapital,
    double? positionSizePct,
    this.description,
    required this.updatedAt,
  }) : initialCapital = initialCapital ?? 100000.0,
       positionSizePct = positionSizePct ?? 100.0;

  factory StrategyRule({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    required String ruleType,
    required String paramsJson,
    double? initialCapital,
    double? positionSizePct,
    String? description,
    required DateTime updatedAt,
  }) = _StrategyRuleImpl;

  factory StrategyRule.fromJson(Map<String, dynamic> jsonSerialization) {
    return StrategyRule(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      ruleType: jsonSerialization['ruleType'] as String,
      paramsJson: jsonSerialization['paramsJson'] as String,
      initialCapital: (jsonSerialization['initialCapital'] as num?)?.toDouble(),
      positionSizePct: (jsonSerialization['positionSizePct'] as num?)
          ?.toDouble(),
      description: jsonSerialization['description'] as String?,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = StrategyRuleTable();

  static const db = StrategyRuleRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Unique strategy name per sync space.
  String name;

  /// Rule engine identifier: sma_crossover, rsi_mean_reversion, breakout_channel, or threshold_trigger.
  String ruleType;

  /// JSON-encoded map of tunable strategy parameters (periods, stops, fees, thresholds).
  String paramsJson;

  /// Starting portfolio capital for simulations.
  double initialCapital;

  /// Percentage of available capital allocated per position.
  double positionSizePct;

  /// Optional human-readable notes describing the rule hypothesis.
  String? description;

  /// Timestamp when the strategy rule was last modified.
  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [StrategyRule]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  StrategyRule copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    String? ruleType,
    String? paramsJson,
    double? initialCapital,
    double? positionSizePct,
    String? description,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StrategyRule',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'ruleType': ruleType,
      'paramsJson': paramsJson,
      'initialCapital': initialCapital,
      'positionSizePct': positionSizePct,
      if (description != null) 'description': description,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StrategyRule',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'ruleType': ruleType,
      'paramsJson': paramsJson,
      'initialCapital': initialCapital,
      'positionSizePct': positionSizePct,
      if (description != null) 'description': description,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static StrategyRuleInclude include() {
    return StrategyRuleInclude._();
  }

  static StrategyRuleIncludeList includeList({
    _isd.WhereExpressionBuilder<StrategyRuleTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<StrategyRuleTable>? orderBy,
    _isd.OrderByListBuilder<StrategyRuleTable>? orderByList,
    StrategyRuleInclude? include,
  }) {
    return StrategyRuleIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StrategyRule.t),
      orderByList: orderByList?.call(StrategyRule.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StrategyRuleImpl extends StrategyRule {
  _StrategyRuleImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    required String ruleType,
    required String paramsJson,
    double? initialCapital,
    double? positionSizePct,
    String? description,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         ruleType: ruleType,
         paramsJson: paramsJson,
         initialCapital: initialCapital,
         positionSizePct: positionSizePct,
         description: description,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [StrategyRule]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  StrategyRule copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    String? ruleType,
    String? paramsJson,
    double? initialCapital,
    double? positionSizePct,
    Object? description = _Undefined,
    DateTime? updatedAt,
  }) {
    return StrategyRule(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      ruleType: ruleType ?? this.ruleType,
      paramsJson: paramsJson ?? this.paramsJson,
      initialCapital: initialCapital ?? this.initialCapital,
      positionSizePct: positionSizePct ?? this.positionSizePct,
      description: description is String? ? description : this.description,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class StrategyRuleUpdateTable extends _isd.UpdateTable<StrategyRuleTable> {
  StrategyRuleUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<String, String> ruleType(String value) => _isd.ColumnValue(
    table.ruleType,
    value,
  );

  _isd.ColumnValue<String, String> paramsJson(String value) => _isd.ColumnValue(
    table.paramsJson,
    value,
  );

  _isd.ColumnValue<double, double> initialCapital(double value) =>
      _isd.ColumnValue(
        table.initialCapital,
        value,
      );

  _isd.ColumnValue<double, double> positionSizePct(double value) =>
      _isd.ColumnValue(
        table.positionSizePct,
        value,
      );

  _isd.ColumnValue<String, String> description(String? value) =>
      _isd.ColumnValue(
        table.description,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class StrategyRuleTable extends _isd.Table<_isc.UuidValue?> {
  StrategyRuleTable({super.tableRelation})
    : super(tableName: 'strategy_rules') {
    updateTable = StrategyRuleUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    ruleType = _isd.ColumnString(
      'ruleType',
      this,
    );
    paramsJson = _isd.ColumnString(
      'paramsJson',
      this,
    );
    initialCapital = _isd.ColumnDouble(
      'initialCapital',
      this,
      hasDefault: true,
    );
    positionSizePct = _isd.ColumnDouble(
      'positionSizePct',
      this,
      hasDefault: true,
    );
    description = _isd.ColumnString(
      'description',
      this,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final StrategyRuleUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  /// Unique strategy name per sync space.
  late final _isd.ColumnString name;

  /// Rule engine identifier: sma_crossover, rsi_mean_reversion, breakout_channel, or threshold_trigger.
  late final _isd.ColumnString ruleType;

  /// JSON-encoded map of tunable strategy parameters (periods, stops, fees, thresholds).
  late final _isd.ColumnString paramsJson;

  /// Starting portfolio capital for simulations.
  late final _isd.ColumnDouble initialCapital;

  /// Percentage of available capital allocated per position.
  late final _isd.ColumnDouble positionSizePct;

  /// Optional human-readable notes describing the rule hypothesis.
  late final _isd.ColumnString description;

  /// Timestamp when the strategy rule was last modified.
  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    ruleType,
    paramsJson,
    initialCapital,
    positionSizePct,
    description,
    updatedAt,
  ];
}

class StrategyRuleInclude extends _isd.IncludeObject {
  StrategyRuleInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => StrategyRule.t;
}

class StrategyRuleIncludeList extends _isd.IncludeList {
  StrategyRuleIncludeList._({
    _isd.WhereExpressionBuilder<StrategyRuleTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StrategyRule.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => StrategyRule.t;
}

class StrategyRuleRepository {
  const StrategyRuleRepository._();

  /// Returns a list of [StrategyRule]s matching the given query parameters.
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
  Future<List<StrategyRule>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<StrategyRuleTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<StrategyRuleTable>? orderBy,
    _isd.OrderByListBuilder<StrategyRuleTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StrategyRule>(
      where: where?.call(StrategyRule.t),
      orderBy: orderBy?.call(StrategyRule.t),
      orderByList: orderByList?.call(StrategyRule.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [StrategyRule]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `StrategyRule.t`.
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
  _ida.Stream<List<StrategyRule>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<StrategyRuleTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<StrategyRuleTable>? orderBy,
    _isd.OrderByListBuilder<StrategyRuleTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<StrategyRule>(
      where: where?.call(StrategyRule.t),
      orderBy: orderBy?.call(StrategyRule.t),
      orderByList: orderByList?.call(StrategyRule.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [StrategyRule] matching the given query parameters.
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
  Future<StrategyRule?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<StrategyRuleTable>? where,
    int? offset,
    _isd.OrderByBuilder<StrategyRuleTable>? orderBy,
    _isd.OrderByListBuilder<StrategyRuleTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StrategyRule>(
      where: where?.call(StrategyRule.t),
      orderBy: orderBy?.call(StrategyRule.t),
      orderByList: orderByList?.call(StrategyRule.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StrategyRule] by its [id] or null if no such row exists.
  Future<StrategyRule?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StrategyRule>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StrategyRule]s in the list and returns the inserted rows.
  ///
  /// The returned [StrategyRule]s will have their `id` fields set.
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
  Future<List<StrategyRule>> insert(
    _isd.DatabaseSession session,
    List<StrategyRule> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StrategyRule>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StrategyRule] and returns the inserted row.
  ///
  /// The returned [StrategyRule] will have its `id` field set.
  Future<StrategyRule> insertRow(
    _isd.DatabaseSession session,
    StrategyRule row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<StrategyRule>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StrategyRule]s in the list and returns the resulting rows.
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
  /// The returned [StrategyRule]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StrategyRule>> upsert(
    _isd.DatabaseSession session,
    List<StrategyRule> rows, {
    required _isd.ColumnSelections<StrategyRuleTable> conflictColumns,
    _isd.ColumnSelections<StrategyRuleTable>? updateColumns,
    _isd.WhereExpressionBuilder<StrategyRuleTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StrategyRule>(
      rows,
      conflictColumns: conflictColumns(StrategyRule.t),
      updateColumns: updateColumns?.call(StrategyRule.t),
      updateWhere: updateWhere?.call(StrategyRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StrategyRule] and returns the resulting row.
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
  /// The returned [StrategyRule] will have its `id` field set.
  Future<StrategyRule?> upsertRow(
    _isd.DatabaseSession session,
    StrategyRule row, {
    required _isd.ColumnSelections<StrategyRuleTable> conflictColumns,
    _isd.ColumnSelections<StrategyRuleTable>? updateColumns,
    _isd.WhereExpressionBuilder<StrategyRuleTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StrategyRule>(
      row,
      conflictColumns: conflictColumns(StrategyRule.t),
      updateColumns: updateColumns?.call(StrategyRule.t),
      updateWhere: updateWhere?.call(StrategyRule.t),
      transaction: transaction,
    );
  }

  /// Updates all [StrategyRule]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StrategyRule>> update(
    _isd.DatabaseSession session,
    List<StrategyRule> rows, {
    _isd.ColumnSelections<StrategyRuleTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StrategyRule>(
      rows,
      columns: columns?.call(StrategyRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StrategyRule]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StrategyRule> updateRow(
    _isd.DatabaseSession session,
    StrategyRule row, {
    _isd.ColumnSelections<StrategyRuleTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<StrategyRule>(
      row,
      columns: columns?.call(StrategyRule.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StrategyRule] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StrategyRule?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<StrategyRuleUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<StrategyRule>(
      id,
      columnValues: columnValues(StrategyRule.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StrategyRule]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StrategyRule>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<StrategyRuleUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<StrategyRuleTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<StrategyRuleTable>? orderBy,
    _isd.OrderByListBuilder<StrategyRuleTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StrategyRule>(
      columnValues: columnValues(StrategyRule.t.updateTable),
      where: where(StrategyRule.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StrategyRule.t),
      orderByList: orderByList?.call(StrategyRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StrategyRule]s in the list and returns the deleted rows.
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
  Future<List<StrategyRule>> delete(
    _isd.DatabaseSession session,
    List<StrategyRule> rows, {
    _isd.OrderByBuilder<StrategyRuleTable>? orderBy,
    _isd.OrderByListBuilder<StrategyRuleTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StrategyRule>(
      rows,
      orderBy: orderBy?.call(StrategyRule.t),
      orderByList: orderByList?.call(StrategyRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StrategyRule].
  Future<StrategyRule> deleteRow(
    _isd.DatabaseSession session,
    StrategyRule row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StrategyRule>(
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
  Future<List<StrategyRule>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<StrategyRuleTable> where,
    _isd.OrderByBuilder<StrategyRuleTable>? orderBy,
    _isd.OrderByListBuilder<StrategyRuleTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StrategyRule>(
      where: where(StrategyRule.t),
      orderBy: orderBy?.call(StrategyRule.t),
      orderByList: orderByList?.call(StrategyRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<StrategyRuleTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<StrategyRule>(
      where: where?.call(StrategyRule.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StrategyRule] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<StrategyRuleTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StrategyRule>(
      where: where(StrategyRule.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
