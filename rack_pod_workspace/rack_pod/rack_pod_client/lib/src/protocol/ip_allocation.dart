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

abstract class IpAllocation
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  IpAllocation._({
    this.id,
    this.spaceId,
    required this.subnetCidr,
    required this.ipAddress,
    this.nodeId,
    required this.allocationType,
    required this.label,
    required this.updatedAt,
  });

  factory IpAllocation({
    _isc.UuidValue? id,
    int? spaceId,
    required String subnetCidr,
    required String ipAddress,
    _isc.UuidValue? nodeId,
    required String allocationType,
    required String label,
    required DateTime updatedAt,
  }) = _IpAllocationImpl;

  factory IpAllocation.fromJson(Map<String, dynamic> jsonSerialization) {
    return IpAllocation(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      subnetCidr: jsonSerialization['subnetCidr'] as String,
      ipAddress: jsonSerialization['ipAddress'] as String,
      nodeId: jsonSerialization['nodeId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['nodeId']),
      allocationType: jsonSerialization['allocationType'] as String,
      label: jsonSerialization['label'] as String,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = IpAllocationTable();

  static const db = IpAllocationRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String subnetCidr;

  String ipAddress;

  _isc.UuidValue? nodeId;

  String allocationType;

  String label;

  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [IpAllocation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  IpAllocation copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? subnetCidr,
    String? ipAddress,
    _isc.UuidValue? nodeId = const _isc.$UndefinedUuidValue(),
    String? allocationType,
    String? label,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IpAllocation',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'subnetCidr': subnetCidr,
      'ipAddress': ipAddress,
      if (nodeId != null) 'nodeId': nodeId?.toJson(),
      'allocationType': allocationType,
      'label': label,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IpAllocation',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'subnetCidr': subnetCidr,
      'ipAddress': ipAddress,
      if (nodeId != null) 'nodeId': nodeId?.toJson(),
      'allocationType': allocationType,
      'label': label,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static IpAllocationInclude include() {
    return IpAllocationInclude._();
  }

  static IpAllocationIncludeList includeList({
    _isd.WhereExpressionBuilder<IpAllocationTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<IpAllocationTable>? orderBy,
    _isd.OrderByListBuilder<IpAllocationTable>? orderByList,
    IpAllocationInclude? include,
  }) {
    return IpAllocationIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IpAllocation.t),
      orderByList: orderByList?.call(IpAllocation.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _IpAllocationImpl extends IpAllocation {
  _IpAllocationImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String subnetCidr,
    required String ipAddress,
    _isc.UuidValue? nodeId,
    required String allocationType,
    required String label,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         subnetCidr: subnetCidr,
         ipAddress: ipAddress,
         nodeId: nodeId,
         allocationType: allocationType,
         label: label,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [IpAllocation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  IpAllocation copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? subnetCidr,
    String? ipAddress,
    _isc.UuidValue? nodeId = const _isc.$UndefinedUuidValue(),
    String? allocationType,
    String? label,
    DateTime? updatedAt,
  }) {
    return IpAllocation(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      subnetCidr: subnetCidr ?? this.subnetCidr,
      ipAddress: ipAddress ?? this.ipAddress,
      nodeId: nodeId is _isc.UndefinedSentinel ? this.nodeId : nodeId,
      allocationType: allocationType ?? this.allocationType,
      label: label ?? this.label,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class IpAllocationUpdateTable extends _isd.UpdateTable<IpAllocationTable> {
  IpAllocationUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> subnetCidr(String value) => _isd.ColumnValue(
    table.subnetCidr,
    value,
  );

  _isd.ColumnValue<String, String> ipAddress(String value) => _isd.ColumnValue(
    table.ipAddress,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> nodeId(
    _isc.UuidValue? value,
  ) => _isd.ColumnValue(
    table.nodeId,
    value,
  );

  _isd.ColumnValue<String, String> allocationType(String value) =>
      _isd.ColumnValue(
        table.allocationType,
        value,
      );

  _isd.ColumnValue<String, String> label(String value) => _isd.ColumnValue(
    table.label,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class IpAllocationTable extends _isd.Table<_isc.UuidValue?> {
  IpAllocationTable({super.tableRelation})
    : super(tableName: 'ip_allocations') {
    updateTable = IpAllocationUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    subnetCidr = _isd.ColumnString(
      'subnetCidr',
      this,
    );
    ipAddress = _isd.ColumnString(
      'ipAddress',
      this,
    );
    nodeId = _isd.ColumnUuid(
      'nodeId',
      this,
    );
    allocationType = _isd.ColumnString(
      'allocationType',
      this,
    );
    label = _isd.ColumnString(
      'label',
      this,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final IpAllocationUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString subnetCidr;

  late final _isd.ColumnString ipAddress;

  late final _isd.ColumnUuid nodeId;

  late final _isd.ColumnString allocationType;

  late final _isd.ColumnString label;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    subnetCidr,
    ipAddress,
    nodeId,
    allocationType,
    label,
    updatedAt,
  ];
}

class IpAllocationInclude extends _isd.IncludeObject {
  IpAllocationInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => IpAllocation.t;
}

class IpAllocationIncludeList extends _isd.IncludeList {
  IpAllocationIncludeList._({
    _isd.WhereExpressionBuilder<IpAllocationTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(IpAllocation.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => IpAllocation.t;
}

class IpAllocationRepository {
  const IpAllocationRepository._();

  /// Returns a list of [IpAllocation]s matching the given query parameters.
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
  Future<List<IpAllocation>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<IpAllocationTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<IpAllocationTable>? orderBy,
    _isd.OrderByListBuilder<IpAllocationTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<IpAllocation>(
      where: where?.call(IpAllocation.t),
      orderBy: orderBy?.call(IpAllocation.t),
      orderByList: orderByList?.call(IpAllocation.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [IpAllocation]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `IpAllocation.t`.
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
  _ida.Stream<List<IpAllocation>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<IpAllocationTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<IpAllocationTable>? orderBy,
    _isd.OrderByListBuilder<IpAllocationTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<IpAllocation>(
      where: where?.call(IpAllocation.t),
      orderBy: orderBy?.call(IpAllocation.t),
      orderByList: orderByList?.call(IpAllocation.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [IpAllocation] matching the given query parameters.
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
  Future<IpAllocation?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<IpAllocationTable>? where,
    int? offset,
    _isd.OrderByBuilder<IpAllocationTable>? orderBy,
    _isd.OrderByListBuilder<IpAllocationTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<IpAllocation>(
      where: where?.call(IpAllocation.t),
      orderBy: orderBy?.call(IpAllocation.t),
      orderByList: orderByList?.call(IpAllocation.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [IpAllocation] by its [id] or null if no such row exists.
  Future<IpAllocation?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<IpAllocation>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [IpAllocation]s in the list and returns the inserted rows.
  ///
  /// The returned [IpAllocation]s will have their `id` fields set.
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
  Future<List<IpAllocation>> insert(
    _isd.DatabaseSession session,
    List<IpAllocation> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<IpAllocation>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [IpAllocation] and returns the inserted row.
  ///
  /// The returned [IpAllocation] will have its `id` field set.
  Future<IpAllocation> insertRow(
    _isd.DatabaseSession session,
    IpAllocation row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<IpAllocation>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [IpAllocation]s in the list and returns the resulting rows.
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
  /// The returned [IpAllocation]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IpAllocation>> upsert(
    _isd.DatabaseSession session,
    List<IpAllocation> rows, {
    required _isd.ColumnSelections<IpAllocationTable> conflictColumns,
    _isd.ColumnSelections<IpAllocationTable>? updateColumns,
    _isd.WhereExpressionBuilder<IpAllocationTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<IpAllocation>(
      rows,
      conflictColumns: conflictColumns(IpAllocation.t),
      updateColumns: updateColumns?.call(IpAllocation.t),
      updateWhere: updateWhere?.call(IpAllocation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [IpAllocation] and returns the resulting row.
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
  /// The returned [IpAllocation] will have its `id` field set.
  Future<IpAllocation?> upsertRow(
    _isd.DatabaseSession session,
    IpAllocation row, {
    required _isd.ColumnSelections<IpAllocationTable> conflictColumns,
    _isd.ColumnSelections<IpAllocationTable>? updateColumns,
    _isd.WhereExpressionBuilder<IpAllocationTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<IpAllocation>(
      row,
      conflictColumns: conflictColumns(IpAllocation.t),
      updateColumns: updateColumns?.call(IpAllocation.t),
      updateWhere: updateWhere?.call(IpAllocation.t),
      transaction: transaction,
    );
  }

  /// Updates all [IpAllocation]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IpAllocation>> update(
    _isd.DatabaseSession session,
    List<IpAllocation> rows, {
    _isd.ColumnSelections<IpAllocationTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<IpAllocation>(
      rows,
      columns: columns?.call(IpAllocation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [IpAllocation]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<IpAllocation> updateRow(
    _isd.DatabaseSession session,
    IpAllocation row, {
    _isd.ColumnSelections<IpAllocationTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<IpAllocation>(
      row,
      columns: columns?.call(IpAllocation.t),
      transaction: transaction,
    );
  }

  /// Updates a single [IpAllocation] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<IpAllocation?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<IpAllocationUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<IpAllocation>(
      id,
      columnValues: columnValues(IpAllocation.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [IpAllocation]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IpAllocation>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<IpAllocationUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<IpAllocationTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<IpAllocationTable>? orderBy,
    _isd.OrderByListBuilder<IpAllocationTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<IpAllocation>(
      columnValues: columnValues(IpAllocation.t.updateTable),
      where: where(IpAllocation.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IpAllocation.t),
      orderByList: orderByList?.call(IpAllocation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [IpAllocation]s in the list and returns the deleted rows.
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
  Future<List<IpAllocation>> delete(
    _isd.DatabaseSession session,
    List<IpAllocation> rows, {
    _isd.OrderByBuilder<IpAllocationTable>? orderBy,
    _isd.OrderByListBuilder<IpAllocationTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<IpAllocation>(
      rows,
      orderBy: orderBy?.call(IpAllocation.t),
      orderByList: orderByList?.call(IpAllocation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [IpAllocation].
  Future<IpAllocation> deleteRow(
    _isd.DatabaseSession session,
    IpAllocation row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<IpAllocation>(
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
  Future<List<IpAllocation>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<IpAllocationTable> where,
    _isd.OrderByBuilder<IpAllocationTable>? orderBy,
    _isd.OrderByListBuilder<IpAllocationTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<IpAllocation>(
      where: where(IpAllocation.t),
      orderBy: orderBy?.call(IpAllocation.t),
      orderByList: orderByList?.call(IpAllocation.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<IpAllocationTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<IpAllocation>(
      where: where?.call(IpAllocation.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [IpAllocation] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<IpAllocationTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<IpAllocation>(
      where: where(IpAllocation.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
