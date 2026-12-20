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

abstract class DockerService
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  DockerService._({
    this.id,
    this.spaceId,
    required this.nodeId,
    required this.serviceName,
    required this.containerImage,
    required this.hostPort,
    required this.containerPort,
    String? protocol,
    required this.status,
    this.composePath,
    required this.updatedAt,
  }) : protocol = protocol ?? 'tcp';

  factory DockerService({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue nodeId,
    required String serviceName,
    required String containerImage,
    required int hostPort,
    required int containerPort,
    String? protocol,
    required String status,
    String? composePath,
    required DateTime updatedAt,
  }) = _DockerServiceImpl;

  factory DockerService.fromJson(Map<String, dynamic> jsonSerialization) {
    return DockerService(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      nodeId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['nodeId']),
      serviceName: jsonSerialization['serviceName'] as String,
      containerImage: jsonSerialization['containerImage'] as String,
      hostPort: jsonSerialization['hostPort'] as int,
      containerPort: jsonSerialization['containerPort'] as int,
      protocol: jsonSerialization['protocol'] as String?,
      status: jsonSerialization['status'] as String,
      composePath: jsonSerialization['composePath'] as String?,
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = DockerServiceTable();

  static const db = DockerServiceRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _is.UuidValue nodeId;

  String serviceName;

  String containerImage;

  int hostPort;

  int containerPort;

  String protocol;

  String status;

  String? composePath;

  DateTime updatedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [DockerService]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  DockerService copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    _is.UuidValue? nodeId,
    String? serviceName,
    String? containerImage,
    int? hostPort,
    int? containerPort,
    String? protocol,
    String? status,
    String? composePath,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DockerService',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'nodeId': nodeId.toJson(),
      'serviceName': serviceName,
      'containerImage': containerImage,
      'hostPort': hostPort,
      'containerPort': containerPort,
      'protocol': protocol,
      'status': status,
      if (composePath != null) 'composePath': composePath,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DockerService',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'nodeId': nodeId.toJson(),
      'serviceName': serviceName,
      'containerImage': containerImage,
      'hostPort': hostPort,
      'containerPort': containerPort,
      'protocol': protocol,
      'status': status,
      if (composePath != null) 'composePath': composePath,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static DockerServiceInclude include() {
    return DockerServiceInclude._();
  }

  static DockerServiceIncludeList includeList({
    _is.WhereExpressionBuilder<DockerServiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DockerServiceTable>? orderBy,
    _is.OrderByListBuilder<DockerServiceTable>? orderByList,
    DockerServiceInclude? include,
  }) {
    return DockerServiceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DockerService.t),
      orderByList: orderByList?.call(DockerService.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DockerServiceImpl extends DockerService {
  _DockerServiceImpl({
    _is.UuidValue? id,
    int? spaceId,
    required _is.UuidValue nodeId,
    required String serviceName,
    required String containerImage,
    required int hostPort,
    required int containerPort,
    String? protocol,
    required String status,
    String? composePath,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         nodeId: nodeId,
         serviceName: serviceName,
         containerImage: containerImage,
         hostPort: hostPort,
         containerPort: containerPort,
         protocol: protocol,
         status: status,
         composePath: composePath,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [DockerService]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  DockerService copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _is.UuidValue? nodeId,
    String? serviceName,
    String? containerImage,
    int? hostPort,
    int? containerPort,
    String? protocol,
    String? status,
    Object? composePath = _Undefined,
    DateTime? updatedAt,
  }) {
    return DockerService(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      nodeId: nodeId ?? this.nodeId,
      serviceName: serviceName ?? this.serviceName,
      containerImage: containerImage ?? this.containerImage,
      hostPort: hostPort ?? this.hostPort,
      containerPort: containerPort ?? this.containerPort,
      protocol: protocol ?? this.protocol,
      status: status ?? this.status,
      composePath: composePath is String? ? composePath : this.composePath,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DockerServiceUpdateTable extends _is.UpdateTable<DockerServiceTable> {
  DockerServiceUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> nodeId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.nodeId,
        value,
      );

  _is.ColumnValue<String, String> serviceName(String value) => _is.ColumnValue(
    table.serviceName,
    value,
  );

  _is.ColumnValue<String, String> containerImage(String value) =>
      _is.ColumnValue(
        table.containerImage,
        value,
      );

  _is.ColumnValue<int, int> hostPort(int value) => _is.ColumnValue(
    table.hostPort,
    value,
  );

  _is.ColumnValue<int, int> containerPort(int value) => _is.ColumnValue(
    table.containerPort,
    value,
  );

  _is.ColumnValue<String, String> protocol(String value) => _is.ColumnValue(
    table.protocol,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> composePath(String? value) => _is.ColumnValue(
    table.composePath,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class DockerServiceTable extends _is.Table<_is.UuidValue?> {
  DockerServiceTable({super.tableRelation})
    : super(tableName: 'docker_services') {
    updateTable = DockerServiceUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    nodeId = _is.ColumnUuid(
      'nodeId',
      this,
    );
    serviceName = _is.ColumnString(
      'serviceName',
      this,
    );
    containerImage = _is.ColumnString(
      'containerImage',
      this,
    );
    hostPort = _is.ColumnInt(
      'hostPort',
      this,
    );
    containerPort = _is.ColumnInt(
      'containerPort',
      this,
    );
    protocol = _is.ColumnString(
      'protocol',
      this,
      hasDefault: true,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    composePath = _is.ColumnString(
      'composePath',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final DockerServiceUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnUuid nodeId;

  late final _is.ColumnString serviceName;

  late final _is.ColumnString containerImage;

  late final _is.ColumnInt hostPort;

  late final _is.ColumnInt containerPort;

  late final _is.ColumnString protocol;

  late final _is.ColumnString status;

  late final _is.ColumnString composePath;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    nodeId,
    serviceName,
    containerImage,
    hostPort,
    containerPort,
    protocol,
    status,
    composePath,
    updatedAt,
  ];
}

class DockerServiceInclude extends _is.IncludeObject {
  DockerServiceInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => DockerService.t;
}

class DockerServiceIncludeList extends _is.IncludeList {
  DockerServiceIncludeList._({
    _is.WhereExpressionBuilder<DockerServiceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DockerService.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => DockerService.t;
}

class DockerServiceRepository {
  const DockerServiceRepository._();

  /// Returns a list of [DockerService]s matching the given query parameters.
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
  Future<List<DockerService>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DockerServiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DockerServiceTable>? orderBy,
    _is.OrderByListBuilder<DockerServiceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DockerService>(
      where: where?.call(DockerService.t),
      orderBy: orderBy?.call(DockerService.t),
      orderByList: orderByList?.call(DockerService.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DockerService]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `DockerService.t`.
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
  _ida.Stream<List<DockerService>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DockerServiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DockerServiceTable>? orderBy,
    _is.OrderByListBuilder<DockerServiceTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DockerService>(
      where: where?.call(DockerService.t),
      orderBy: orderBy?.call(DockerService.t),
      orderByList: orderByList?.call(DockerService.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DockerService] matching the given query parameters.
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
  Future<DockerService?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DockerServiceTable>? where,
    int? offset,
    _is.OrderByBuilder<DockerServiceTable>? orderBy,
    _is.OrderByListBuilder<DockerServiceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DockerService>(
      where: where?.call(DockerService.t),
      orderBy: orderBy?.call(DockerService.t),
      orderByList: orderByList?.call(DockerService.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DockerService] by its [id] or null if no such row exists.
  Future<DockerService?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DockerService>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DockerService]s in the list and returns the inserted rows.
  ///
  /// The returned [DockerService]s will have their `id` fields set.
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
  Future<List<DockerService>> insert(
    _is.DatabaseSession session,
    List<DockerService> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DockerService>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DockerService] and returns the inserted row.
  ///
  /// The returned [DockerService] will have its `id` field set.
  Future<DockerService> insertRow(
    _is.DatabaseSession session,
    DockerService row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<DockerService>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DockerService]s in the list and returns the resulting rows.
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
  /// The returned [DockerService]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DockerService>> upsert(
    _is.DatabaseSession session,
    List<DockerService> rows, {
    required _is.ColumnSelections<DockerServiceTable> conflictColumns,
    _is.ColumnSelections<DockerServiceTable>? updateColumns,
    _is.WhereExpressionBuilder<DockerServiceTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DockerService>(
      rows,
      conflictColumns: conflictColumns(DockerService.t),
      updateColumns: updateColumns?.call(DockerService.t),
      updateWhere: updateWhere?.call(DockerService.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DockerService] and returns the resulting row.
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
  /// The returned [DockerService] will have its `id` field set.
  Future<DockerService?> upsertRow(
    _is.DatabaseSession session,
    DockerService row, {
    required _is.ColumnSelections<DockerServiceTable> conflictColumns,
    _is.ColumnSelections<DockerServiceTable>? updateColumns,
    _is.WhereExpressionBuilder<DockerServiceTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DockerService>(
      row,
      conflictColumns: conflictColumns(DockerService.t),
      updateColumns: updateColumns?.call(DockerService.t),
      updateWhere: updateWhere?.call(DockerService.t),
      transaction: transaction,
    );
  }

  /// Updates all [DockerService]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DockerService>> update(
    _is.DatabaseSession session,
    List<DockerService> rows, {
    _is.ColumnSelections<DockerServiceTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DockerService>(
      rows,
      columns: columns?.call(DockerService.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DockerService]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DockerService> updateRow(
    _is.DatabaseSession session,
    DockerService row, {
    _is.ColumnSelections<DockerServiceTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<DockerService>(
      row,
      columns: columns?.call(DockerService.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DockerService] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DockerService?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<DockerServiceUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<DockerService>(
      id,
      columnValues: columnValues(DockerService.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DockerService]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DockerService>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<DockerServiceUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<DockerServiceTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DockerServiceTable>? orderBy,
    _is.OrderByListBuilder<DockerServiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DockerService>(
      columnValues: columnValues(DockerService.t.updateTable),
      where: where(DockerService.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DockerService.t),
      orderByList: orderByList?.call(DockerService.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DockerService]s in the list and returns the deleted rows.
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
  Future<List<DockerService>> delete(
    _is.DatabaseSession session,
    List<DockerService> rows, {
    _is.OrderByBuilder<DockerServiceTable>? orderBy,
    _is.OrderByListBuilder<DockerServiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DockerService>(
      rows,
      orderBy: orderBy?.call(DockerService.t),
      orderByList: orderByList?.call(DockerService.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DockerService].
  Future<DockerService> deleteRow(
    _is.DatabaseSession session,
    DockerService row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DockerService>(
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
  Future<List<DockerService>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DockerServiceTable> where,
    _is.OrderByBuilder<DockerServiceTable>? orderBy,
    _is.OrderByListBuilder<DockerServiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DockerService>(
      where: where(DockerService.t),
      orderBy: orderBy?.call(DockerService.t),
      orderByList: orderByList?.call(DockerService.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DockerServiceTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<DockerService>(
      where: where?.call(DockerService.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DockerService] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DockerServiceTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DockerService>(
      where: where(DockerService.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
