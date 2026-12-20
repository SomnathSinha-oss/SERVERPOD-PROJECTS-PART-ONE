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

abstract class SaleLineItem
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  SaleLineItem._({
    this.id,
    this.spaceId,
    required this.invoiceId,
    required this.skuId,
    required this.skuCode,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.taxRatePercent,
    required this.lineTotal,
  });

  factory SaleLineItem({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue invoiceId,
    required _isc.UuidValue skuId,
    required String skuCode,
    required String productName,
    required int quantity,
    required double unitPrice,
    required double taxRatePercent,
    required double lineTotal,
  }) = _SaleLineItemImpl;

  factory SaleLineItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaleLineItem(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      invoiceId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['invoiceId'],
      ),
      skuId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['skuId']),
      skuCode: jsonSerialization['skuCode'] as String,
      productName: jsonSerialization['productName'] as String,
      quantity: jsonSerialization['quantity'] as int,
      unitPrice: (jsonSerialization['unitPrice'] as num).toDouble(),
      taxRatePercent: (jsonSerialization['taxRatePercent'] as num).toDouble(),
      lineTotal: (jsonSerialization['lineTotal'] as num).toDouble(),
    );
  }

  static final t = SaleLineItemTable();

  static const db = SaleLineItemRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue invoiceId;

  _isc.UuidValue skuId;

  String skuCode;

  String productName;

  int quantity;

  double unitPrice;

  double taxRatePercent;

  double lineTotal;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [SaleLineItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SaleLineItem copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? invoiceId,
    _isc.UuidValue? skuId,
    String? skuCode,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? taxRatePercent,
    double? lineTotal,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaleLineItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'invoiceId': invoiceId.toJson(),
      'skuId': skuId.toJson(),
      'skuCode': skuCode,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'taxRatePercent': taxRatePercent,
      'lineTotal': lineTotal,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaleLineItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'invoiceId': invoiceId.toJson(),
      'skuId': skuId.toJson(),
      'skuCode': skuCode,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'taxRatePercent': taxRatePercent,
      'lineTotal': lineTotal,
    };
  }

  static SaleLineItemInclude include() {
    return SaleLineItemInclude._();
  }

  static SaleLineItemIncludeList includeList({
    _isd.WhereExpressionBuilder<SaleLineItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SaleLineItemTable>? orderBy,
    _isd.OrderByListBuilder<SaleLineItemTable>? orderByList,
    SaleLineItemInclude? include,
  }) {
    return SaleLineItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SaleLineItem.t),
      orderByList: orderByList?.call(SaleLineItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SaleLineItemImpl extends SaleLineItem {
  _SaleLineItemImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue invoiceId,
    required _isc.UuidValue skuId,
    required String skuCode,
    required String productName,
    required int quantity,
    required double unitPrice,
    required double taxRatePercent,
    required double lineTotal,
  }) : super._(
         id: id,
         spaceId: spaceId,
         invoiceId: invoiceId,
         skuId: skuId,
         skuCode: skuCode,
         productName: productName,
         quantity: quantity,
         unitPrice: unitPrice,
         taxRatePercent: taxRatePercent,
         lineTotal: lineTotal,
       );

  /// Returns a shallow copy of this [SaleLineItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SaleLineItem copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? invoiceId,
    _isc.UuidValue? skuId,
    String? skuCode,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? taxRatePercent,
    double? lineTotal,
  }) {
    return SaleLineItem(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      invoiceId: invoiceId ?? this.invoiceId,
      skuId: skuId ?? this.skuId,
      skuCode: skuCode ?? this.skuCode,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      taxRatePercent: taxRatePercent ?? this.taxRatePercent,
      lineTotal: lineTotal ?? this.lineTotal,
    );
  }
}

class SaleLineItemUpdateTable extends _isd.UpdateTable<SaleLineItemTable> {
  SaleLineItemUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> invoiceId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.invoiceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> skuId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.skuId,
    value,
  );

  _isd.ColumnValue<String, String> skuCode(String value) => _isd.ColumnValue(
    table.skuCode,
    value,
  );

  _isd.ColumnValue<String, String> productName(String value) =>
      _isd.ColumnValue(
        table.productName,
        value,
      );

  _isd.ColumnValue<int, int> quantity(int value) => _isd.ColumnValue(
    table.quantity,
    value,
  );

  _isd.ColumnValue<double, double> unitPrice(double value) => _isd.ColumnValue(
    table.unitPrice,
    value,
  );

  _isd.ColumnValue<double, double> taxRatePercent(double value) =>
      _isd.ColumnValue(
        table.taxRatePercent,
        value,
      );

  _isd.ColumnValue<double, double> lineTotal(double value) => _isd.ColumnValue(
    table.lineTotal,
    value,
  );
}

class SaleLineItemTable extends _isd.Table<_isc.UuidValue?> {
  SaleLineItemTable({super.tableRelation})
    : super(tableName: 'sale_line_items') {
    updateTable = SaleLineItemUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    invoiceId = _isd.ColumnUuid(
      'invoiceId',
      this,
    );
    skuId = _isd.ColumnUuid(
      'skuId',
      this,
    );
    skuCode = _isd.ColumnString(
      'skuCode',
      this,
    );
    productName = _isd.ColumnString(
      'productName',
      this,
    );
    quantity = _isd.ColumnInt(
      'quantity',
      this,
    );
    unitPrice = _isd.ColumnDouble(
      'unitPrice',
      this,
    );
    taxRatePercent = _isd.ColumnDouble(
      'taxRatePercent',
      this,
    );
    lineTotal = _isd.ColumnDouble(
      'lineTotal',
      this,
    );
  }

  late final SaleLineItemUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid invoiceId;

  late final _isd.ColumnUuid skuId;

  late final _isd.ColumnString skuCode;

  late final _isd.ColumnString productName;

  late final _isd.ColumnInt quantity;

  late final _isd.ColumnDouble unitPrice;

  late final _isd.ColumnDouble taxRatePercent;

  late final _isd.ColumnDouble lineTotal;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    invoiceId,
    skuId,
    skuCode,
    productName,
    quantity,
    unitPrice,
    taxRatePercent,
    lineTotal,
  ];
}

class SaleLineItemInclude extends _isd.IncludeObject {
  SaleLineItemInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => SaleLineItem.t;
}

class SaleLineItemIncludeList extends _isd.IncludeList {
  SaleLineItemIncludeList._({
    _isd.WhereExpressionBuilder<SaleLineItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SaleLineItem.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => SaleLineItem.t;
}

class SaleLineItemRepository {
  const SaleLineItemRepository._();

  /// Returns a list of [SaleLineItem]s matching the given query parameters.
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
  Future<List<SaleLineItem>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SaleLineItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SaleLineItemTable>? orderBy,
    _isd.OrderByListBuilder<SaleLineItemTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SaleLineItem>(
      where: where?.call(SaleLineItem.t),
      orderBy: orderBy?.call(SaleLineItem.t),
      orderByList: orderByList?.call(SaleLineItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SaleLineItem]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SaleLineItem.t`.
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
  _ida.Stream<List<SaleLineItem>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SaleLineItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SaleLineItemTable>? orderBy,
    _isd.OrderByListBuilder<SaleLineItemTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SaleLineItem>(
      where: where?.call(SaleLineItem.t),
      orderBy: orderBy?.call(SaleLineItem.t),
      orderByList: orderByList?.call(SaleLineItem.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SaleLineItem] matching the given query parameters.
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
  Future<SaleLineItem?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SaleLineItemTable>? where,
    int? offset,
    _isd.OrderByBuilder<SaleLineItemTable>? orderBy,
    _isd.OrderByListBuilder<SaleLineItemTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SaleLineItem>(
      where: where?.call(SaleLineItem.t),
      orderBy: orderBy?.call(SaleLineItem.t),
      orderByList: orderByList?.call(SaleLineItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SaleLineItem] by its [id] or null if no such row exists.
  Future<SaleLineItem?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SaleLineItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SaleLineItem]s in the list and returns the inserted rows.
  ///
  /// The returned [SaleLineItem]s will have their `id` fields set.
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
  Future<List<SaleLineItem>> insert(
    _isd.DatabaseSession session,
    List<SaleLineItem> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SaleLineItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SaleLineItem] and returns the inserted row.
  ///
  /// The returned [SaleLineItem] will have its `id` field set.
  Future<SaleLineItem> insertRow(
    _isd.DatabaseSession session,
    SaleLineItem row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<SaleLineItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SaleLineItem]s in the list and returns the resulting rows.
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
  /// The returned [SaleLineItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleLineItem>> upsert(
    _isd.DatabaseSession session,
    List<SaleLineItem> rows, {
    required _isd.ColumnSelections<SaleLineItemTable> conflictColumns,
    _isd.ColumnSelections<SaleLineItemTable>? updateColumns,
    _isd.WhereExpressionBuilder<SaleLineItemTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SaleLineItem>(
      rows,
      conflictColumns: conflictColumns(SaleLineItem.t),
      updateColumns: updateColumns?.call(SaleLineItem.t),
      updateWhere: updateWhere?.call(SaleLineItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SaleLineItem] and returns the resulting row.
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
  /// The returned [SaleLineItem] will have its `id` field set.
  Future<SaleLineItem?> upsertRow(
    _isd.DatabaseSession session,
    SaleLineItem row, {
    required _isd.ColumnSelections<SaleLineItemTable> conflictColumns,
    _isd.ColumnSelections<SaleLineItemTable>? updateColumns,
    _isd.WhereExpressionBuilder<SaleLineItemTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SaleLineItem>(
      row,
      conflictColumns: conflictColumns(SaleLineItem.t),
      updateColumns: updateColumns?.call(SaleLineItem.t),
      updateWhere: updateWhere?.call(SaleLineItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [SaleLineItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleLineItem>> update(
    _isd.DatabaseSession session,
    List<SaleLineItem> rows, {
    _isd.ColumnSelections<SaleLineItemTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SaleLineItem>(
      rows,
      columns: columns?.call(SaleLineItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SaleLineItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SaleLineItem> updateRow(
    _isd.DatabaseSession session,
    SaleLineItem row, {
    _isd.ColumnSelections<SaleLineItemTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<SaleLineItem>(
      row,
      columns: columns?.call(SaleLineItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SaleLineItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SaleLineItem?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<SaleLineItemUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<SaleLineItem>(
      id,
      columnValues: columnValues(SaleLineItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SaleLineItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleLineItem>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<SaleLineItemUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<SaleLineItemTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<SaleLineItemTable>? orderBy,
    _isd.OrderByListBuilder<SaleLineItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SaleLineItem>(
      columnValues: columnValues(SaleLineItem.t.updateTable),
      where: where(SaleLineItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SaleLineItem.t),
      orderByList: orderByList?.call(SaleLineItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SaleLineItem]s in the list and returns the deleted rows.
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
  Future<List<SaleLineItem>> delete(
    _isd.DatabaseSession session,
    List<SaleLineItem> rows, {
    _isd.OrderByBuilder<SaleLineItemTable>? orderBy,
    _isd.OrderByListBuilder<SaleLineItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SaleLineItem>(
      rows,
      orderBy: orderBy?.call(SaleLineItem.t),
      orderByList: orderByList?.call(SaleLineItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SaleLineItem].
  Future<SaleLineItem> deleteRow(
    _isd.DatabaseSession session,
    SaleLineItem row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SaleLineItem>(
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
  Future<List<SaleLineItem>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<SaleLineItemTable> where,
    _isd.OrderByBuilder<SaleLineItemTable>? orderBy,
    _isd.OrderByListBuilder<SaleLineItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SaleLineItem>(
      where: where(SaleLineItem.t),
      orderBy: orderBy?.call(SaleLineItem.t),
      orderByList: orderByList?.call(SaleLineItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<SaleLineItemTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<SaleLineItem>(
      where: where?.call(SaleLineItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SaleLineItem] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<SaleLineItemTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SaleLineItem>(
      where: where(SaleLineItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
