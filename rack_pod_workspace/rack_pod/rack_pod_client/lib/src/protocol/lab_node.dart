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

abstract class LabNode
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  LabNode._({
    this.id,
    this.spaceId,
    required this.assetCode,
    required this.hostname,
    required this.nodeType,
    required this.ipAddress,
    this.macAddress,
    String? subnetCidr,
    required this.osName,
    required this.cpuSpecs,
    required this.ramGb,
    required this.storageGb,
    int? powerWatts,
    required this.status,
    this.notes,
    required this.updatedAt,
  }) : subnetCidr = subnetCidr ?? '192.168.1.0/24',
       powerWatts = powerWatts ?? 0;

  factory LabNode({
    _isc.UuidValue? id,
    int? spaceId,
    required String assetCode,
    required String hostname,
    required String nodeType,
    required String ipAddress,
    String? macAddress,
    String? subnetCidr,
    required String osName,
    required String cpuSpecs,
    required int ramGb,
    required int storageGb,
    int? powerWatts,
    required String status,
    String? notes,
    required DateTime updatedAt,
  }) = _LabNodeImpl;

  factory LabNode.fromJson(Map<String, dynamic> jsonSerialization) {
    return LabNode(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      assetCode: jsonSerialization['assetCode'] as String,
      hostname: jsonSerialization['hostname'] as String,
      nodeType: jsonSerialization['nodeType'] as String,
      ipAddress: jsonSerialization['ipAddress'] as String,
      macAddress: jsonSerialization['macAddress'] as String?,
      subnetCidr: jsonSerialization['subnetCidr'] as String?,
      osName: jsonSerialization['osName'] as String,
      cpuSpecs: jsonSerialization['cpuSpecs'] as String,
      ramGb: jsonSerialization['ramGb'] as int,
      storageGb: jsonSerialization['storageGb'] as int,
      powerWatts: jsonSerialization['powerWatts'] as int?,
      status: jsonSerialization['status'] as String,
      notes: jsonSerialization['notes'] as String?,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = LabNodeTable();

  static const db = LabNodeRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String assetCode;

  String hostname;

  String nodeType;

  String ipAddress;

  String? macAddress;

  String subnetCidr;

  String osName;

  String cpuSpecs;

  int ramGb;

  int storageGb;

  int powerWatts;

  String status;

  String? notes;

  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [LabNode]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LabNode copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? assetCode,
    String? hostname,
    String? nodeType,
    String? ipAddress,
    String? macAddress,
    String? subnetCidr,
    String? osName,
    String? cpuSpecs,
    int? ramGb,
    int? storageGb,
    int? powerWatts,
    String? status,
    String? notes,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LabNode',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'assetCode': assetCode,
      'hostname': hostname,
      'nodeType': nodeType,
      'ipAddress': ipAddress,
      if (macAddress != null) 'macAddress': macAddress,
      'subnetCidr': subnetCidr,
      'osName': osName,
      'cpuSpecs': cpuSpecs,
      'ramGb': ramGb,
      'storageGb': storageGb,
      'powerWatts': powerWatts,
      'status': status,
      if (notes != null) 'notes': notes,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LabNode',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'assetCode': assetCode,
      'hostname': hostname,
      'nodeType': nodeType,
      'ipAddress': ipAddress,
      if (macAddress != null) 'macAddress': macAddress,
      'subnetCidr': subnetCidr,
      'osName': osName,
      'cpuSpecs': cpuSpecs,
      'ramGb': ramGb,
      'storageGb': storageGb,
      'powerWatts': powerWatts,
      'status': status,
      if (notes != null) 'notes': notes,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static LabNodeInclude include() {
    return LabNodeInclude._();
  }

  static LabNodeIncludeList includeList({
    _isd.WhereExpressionBuilder<LabNodeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<LabNodeTable>? orderBy,
    _isd.OrderByListBuilder<LabNodeTable>? orderByList,
    LabNodeInclude? include,
  }) {
    return LabNodeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LabNode.t),
      orderByList: orderByList?.call(LabNode.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LabNodeImpl extends LabNode {
  _LabNodeImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String assetCode,
    required String hostname,
    required String nodeType,
    required String ipAddress,
    String? macAddress,
    String? subnetCidr,
    required String osName,
    required String cpuSpecs,
    required int ramGb,
    required int storageGb,
    int? powerWatts,
    required String status,
    String? notes,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         assetCode: assetCode,
         hostname: hostname,
         nodeType: nodeType,
         ipAddress: ipAddress,
         macAddress: macAddress,
         subnetCidr: subnetCidr,
         osName: osName,
         cpuSpecs: cpuSpecs,
         ramGb: ramGb,
         storageGb: storageGb,
         powerWatts: powerWatts,
         status: status,
         notes: notes,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [LabNode]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LabNode copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? assetCode,
    String? hostname,
    String? nodeType,
    String? ipAddress,
    Object? macAddress = _Undefined,
    String? subnetCidr,
    String? osName,
    String? cpuSpecs,
    int? ramGb,
    int? storageGb,
    int? powerWatts,
    String? status,
    Object? notes = _Undefined,
    DateTime? updatedAt,
  }) {
    return LabNode(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      assetCode: assetCode ?? this.assetCode,
      hostname: hostname ?? this.hostname,
      nodeType: nodeType ?? this.nodeType,
      ipAddress: ipAddress ?? this.ipAddress,
      macAddress: macAddress is String? ? macAddress : this.macAddress,
      subnetCidr: subnetCidr ?? this.subnetCidr,
      osName: osName ?? this.osName,
      cpuSpecs: cpuSpecs ?? this.cpuSpecs,
      ramGb: ramGb ?? this.ramGb,
      storageGb: storageGb ?? this.storageGb,
      powerWatts: powerWatts ?? this.powerWatts,
      status: status ?? this.status,
      notes: notes is String? ? notes : this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class LabNodeUpdateTable extends _isd.UpdateTable<LabNodeTable> {
  LabNodeUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> assetCode(String value) => _isd.ColumnValue(
    table.assetCode,
    value,
  );

  _isd.ColumnValue<String, String> hostname(String value) => _isd.ColumnValue(
    table.hostname,
    value,
  );

  _isd.ColumnValue<String, String> nodeType(String value) => _isd.ColumnValue(
    table.nodeType,
    value,
  );

  _isd.ColumnValue<String, String> ipAddress(String value) => _isd.ColumnValue(
    table.ipAddress,
    value,
  );

  _isd.ColumnValue<String, String> macAddress(String? value) =>
      _isd.ColumnValue(
        table.macAddress,
        value,
      );

  _isd.ColumnValue<String, String> subnetCidr(String value) => _isd.ColumnValue(
    table.subnetCidr,
    value,
  );

  _isd.ColumnValue<String, String> osName(String value) => _isd.ColumnValue(
    table.osName,
    value,
  );

  _isd.ColumnValue<String, String> cpuSpecs(String value) => _isd.ColumnValue(
    table.cpuSpecs,
    value,
  );

  _isd.ColumnValue<int, int> ramGb(int value) => _isd.ColumnValue(
    table.ramGb,
    value,
  );

  _isd.ColumnValue<int, int> storageGb(int value) => _isd.ColumnValue(
    table.storageGb,
    value,
  );

  _isd.ColumnValue<int, int> powerWatts(int value) => _isd.ColumnValue(
    table.powerWatts,
    value,
  );

  _isd.ColumnValue<String, String> status(String value) => _isd.ColumnValue(
    table.status,
    value,
  );

  _isd.ColumnValue<String, String> notes(String? value) => _isd.ColumnValue(
    table.notes,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class LabNodeTable extends _isd.Table<_isc.UuidValue?> {
  LabNodeTable({super.tableRelation}) : super(tableName: 'lab_nodes') {
    updateTable = LabNodeUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    assetCode = _isd.ColumnString(
      'assetCode',
      this,
    );
    hostname = _isd.ColumnString(
      'hostname',
      this,
    );
    nodeType = _isd.ColumnString(
      'nodeType',
      this,
    );
    ipAddress = _isd.ColumnString(
      'ipAddress',
      this,
    );
    macAddress = _isd.ColumnString(
      'macAddress',
      this,
    );
    subnetCidr = _isd.ColumnString(
      'subnetCidr',
      this,
      hasDefault: true,
    );
    osName = _isd.ColumnString(
      'osName',
      this,
    );
    cpuSpecs = _isd.ColumnString(
      'cpuSpecs',
      this,
    );
    ramGb = _isd.ColumnInt(
      'ramGb',
      this,
    );
    storageGb = _isd.ColumnInt(
      'storageGb',
      this,
    );
    powerWatts = _isd.ColumnInt(
      'powerWatts',
      this,
      hasDefault: true,
    );
    status = _isd.ColumnString(
      'status',
      this,
    );
    notes = _isd.ColumnString(
      'notes',
      this,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final LabNodeUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString assetCode;

  late final _isd.ColumnString hostname;

  late final _isd.ColumnString nodeType;

  late final _isd.ColumnString ipAddress;

  late final _isd.ColumnString macAddress;

  late final _isd.ColumnString subnetCidr;

  late final _isd.ColumnString osName;

  late final _isd.ColumnString cpuSpecs;

  late final _isd.ColumnInt ramGb;

  late final _isd.ColumnInt storageGb;

  late final _isd.ColumnInt powerWatts;

  late final _isd.ColumnString status;

  late final _isd.ColumnString notes;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    assetCode,
    hostname,
    nodeType,
    ipAddress,
    macAddress,
    subnetCidr,
    osName,
    cpuSpecs,
    ramGb,
    storageGb,
    powerWatts,
    status,
    notes,
    updatedAt,
  ];
}

class LabNodeInclude extends _isd.IncludeObject {
  LabNodeInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => LabNode.t;
}

class LabNodeIncludeList extends _isd.IncludeList {
  LabNodeIncludeList._({
    _isd.WhereExpressionBuilder<LabNodeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LabNode.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => LabNode.t;
}

class LabNodeRepository {
  const LabNodeRepository._();

  /// Returns a list of [LabNode]s matching the given query parameters.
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
  Future<List<LabNode>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<LabNodeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<LabNodeTable>? orderBy,
    _isd.OrderByListBuilder<LabNodeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LabNode>(
      where: where?.call(LabNode.t),
      orderBy: orderBy?.call(LabNode.t),
      orderByList: orderByList?.call(LabNode.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [LabNode]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `LabNode.t`.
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
  _ida.Stream<List<LabNode>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<LabNodeTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<LabNodeTable>? orderBy,
    _isd.OrderByListBuilder<LabNodeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<LabNode>(
      where: where?.call(LabNode.t),
      orderBy: orderBy?.call(LabNode.t),
      orderByList: orderByList?.call(LabNode.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [LabNode] matching the given query parameters.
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
  Future<LabNode?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<LabNodeTable>? where,
    int? offset,
    _isd.OrderByBuilder<LabNodeTable>? orderBy,
    _isd.OrderByListBuilder<LabNodeTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LabNode>(
      where: where?.call(LabNode.t),
      orderBy: orderBy?.call(LabNode.t),
      orderByList: orderByList?.call(LabNode.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LabNode] by its [id] or null if no such row exists.
  Future<LabNode?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LabNode>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LabNode]s in the list and returns the inserted rows.
  ///
  /// The returned [LabNode]s will have their `id` fields set.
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
  Future<List<LabNode>> insert(
    _isd.DatabaseSession session,
    List<LabNode> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<LabNode>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [LabNode] and returns the inserted row.
  ///
  /// The returned [LabNode] will have its `id` field set.
  Future<LabNode> insertRow(
    _isd.DatabaseSession session,
    LabNode row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<LabNode>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [LabNode]s in the list and returns the resulting rows.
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
  /// The returned [LabNode]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LabNode>> upsert(
    _isd.DatabaseSession session,
    List<LabNode> rows, {
    required _isd.ColumnSelections<LabNodeTable> conflictColumns,
    _isd.ColumnSelections<LabNodeTable>? updateColumns,
    _isd.WhereExpressionBuilder<LabNodeTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<LabNode>(
      rows,
      conflictColumns: conflictColumns(LabNode.t),
      updateColumns: updateColumns?.call(LabNode.t),
      updateWhere: updateWhere?.call(LabNode.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [LabNode] and returns the resulting row.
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
  /// The returned [LabNode] will have its `id` field set.
  Future<LabNode?> upsertRow(
    _isd.DatabaseSession session,
    LabNode row, {
    required _isd.ColumnSelections<LabNodeTable> conflictColumns,
    _isd.ColumnSelections<LabNodeTable>? updateColumns,
    _isd.WhereExpressionBuilder<LabNodeTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<LabNode>(
      row,
      conflictColumns: conflictColumns(LabNode.t),
      updateColumns: updateColumns?.call(LabNode.t),
      updateWhere: updateWhere?.call(LabNode.t),
      transaction: transaction,
    );
  }

  /// Updates all [LabNode]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LabNode>> update(
    _isd.DatabaseSession session,
    List<LabNode> rows, {
    _isd.ColumnSelections<LabNodeTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<LabNode>(
      rows,
      columns: columns?.call(LabNode.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [LabNode]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LabNode> updateRow(
    _isd.DatabaseSession session,
    LabNode row, {
    _isd.ColumnSelections<LabNodeTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<LabNode>(
      row,
      columns: columns?.call(LabNode.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LabNode] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LabNode?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<LabNodeUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<LabNode>(
      id,
      columnValues: columnValues(LabNode.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LabNode]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LabNode>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<LabNodeUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<LabNodeTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<LabNodeTable>? orderBy,
    _isd.OrderByListBuilder<LabNodeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<LabNode>(
      columnValues: columnValues(LabNode.t.updateTable),
      where: where(LabNode.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LabNode.t),
      orderByList: orderByList?.call(LabNode.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [LabNode]s in the list and returns the deleted rows.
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
  Future<List<LabNode>> delete(
    _isd.DatabaseSession session,
    List<LabNode> rows, {
    _isd.OrderByBuilder<LabNodeTable>? orderBy,
    _isd.OrderByListBuilder<LabNodeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<LabNode>(
      rows,
      orderBy: orderBy?.call(LabNode.t),
      orderByList: orderByList?.call(LabNode.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [LabNode].
  Future<LabNode> deleteRow(
    _isd.DatabaseSession session,
    LabNode row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LabNode>(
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
  Future<List<LabNode>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<LabNodeTable> where,
    _isd.OrderByBuilder<LabNodeTable>? orderBy,
    _isd.OrderByListBuilder<LabNodeTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<LabNode>(
      where: where(LabNode.t),
      orderBy: orderBy?.call(LabNode.t),
      orderByList: orderByList?.call(LabNode.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<LabNodeTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<LabNode>(
      where: where?.call(LabNode.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LabNode] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<LabNodeTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LabNode>(
      where: where(LabNode.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
