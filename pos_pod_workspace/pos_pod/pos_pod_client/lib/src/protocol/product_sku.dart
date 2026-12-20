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

abstract class ProductSku
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  ProductSku._({
    this.id,
    this.spaceId,
    required this.skuCode,
    required this.barcode,
    required this.name,
    required this.category,
    required this.unitPrice,
    required this.costPrice,
    double? taxRatePercent,
    required this.stockQuantity,
    int? lowStockThreshold,
    bool? isActive,
    DateTime? updatedAt,
  }) : taxRatePercent = taxRatePercent ?? 18.0,
       lowStockThreshold = lowStockThreshold ?? 5,
       isActive = isActive ?? true,
       updatedAt = updatedAt ?? DateTime.now();

  factory ProductSku({
    _isc.UuidValue? id,
    int? spaceId,
    required String skuCode,
    required String barcode,
    required String name,
    required String category,
    required double unitPrice,
    required double costPrice,
    double? taxRatePercent,
    required int stockQuantity,
    int? lowStockThreshold,
    bool? isActive,
    DateTime? updatedAt,
  }) = _ProductSkuImpl;

  factory ProductSku.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductSku(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      skuCode: jsonSerialization['skuCode'] as String,
      barcode: jsonSerialization['barcode'] as String,
      name: jsonSerialization['name'] as String,
      category: jsonSerialization['category'] as String,
      unitPrice: (jsonSerialization['unitPrice'] as num).toDouble(),
      costPrice: (jsonSerialization['costPrice'] as num).toDouble(),
      taxRatePercent: (jsonSerialization['taxRatePercent'] as num?)?.toDouble(),
      stockQuantity: jsonSerialization['stockQuantity'] as int,
      lowStockThreshold: jsonSerialization['lowStockThreshold'] as int?,
      isActive: jsonSerialization['isActive'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = ProductSkuTable();

  static const db = ProductSkuRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String skuCode;

  String barcode;

  String name;

  String category;

  double unitPrice;

  double costPrice;

  double taxRatePercent;

  int stockQuantity;

  int lowStockThreshold;

  bool isActive;

  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [ProductSku]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProductSku copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? skuCode,
    String? barcode,
    String? name,
    String? category,
    double? unitPrice,
    double? costPrice,
    double? taxRatePercent,
    int? stockQuantity,
    int? lowStockThreshold,
    bool? isActive,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductSku',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'skuCode': skuCode,
      'barcode': barcode,
      'name': name,
      'category': category,
      'unitPrice': unitPrice,
      'costPrice': costPrice,
      'taxRatePercent': taxRatePercent,
      'stockQuantity': stockQuantity,
      'lowStockThreshold': lowStockThreshold,
      'isActive': isActive,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProductSku',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'skuCode': skuCode,
      'barcode': barcode,
      'name': name,
      'category': category,
      'unitPrice': unitPrice,
      'costPrice': costPrice,
      'taxRatePercent': taxRatePercent,
      'stockQuantity': stockQuantity,
      'lowStockThreshold': lowStockThreshold,
      'isActive': isActive,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static ProductSkuInclude include() {
    return ProductSkuInclude._();
  }

  static ProductSkuIncludeList includeList({
    _isd.WhereExpressionBuilder<ProductSkuTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ProductSkuTable>? orderBy,
    _isd.OrderByListBuilder<ProductSkuTable>? orderByList,
    ProductSkuInclude? include,
  }) {
    return ProductSkuIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ProductSku.t),
      orderByList: orderByList?.call(ProductSku.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductSkuImpl extends ProductSku {
  _ProductSkuImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String skuCode,
    required String barcode,
    required String name,
    required String category,
    required double unitPrice,
    required double costPrice,
    double? taxRatePercent,
    required int stockQuantity,
    int? lowStockThreshold,
    bool? isActive,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         skuCode: skuCode,
         barcode: barcode,
         name: name,
         category: category,
         unitPrice: unitPrice,
         costPrice: costPrice,
         taxRatePercent: taxRatePercent,
         stockQuantity: stockQuantity,
         lowStockThreshold: lowStockThreshold,
         isActive: isActive,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [ProductSku]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProductSku copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? skuCode,
    String? barcode,
    String? name,
    String? category,
    double? unitPrice,
    double? costPrice,
    double? taxRatePercent,
    int? stockQuantity,
    int? lowStockThreshold,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return ProductSku(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      skuCode: skuCode ?? this.skuCode,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      category: category ?? this.category,
      unitPrice: unitPrice ?? this.unitPrice,
      costPrice: costPrice ?? this.costPrice,
      taxRatePercent: taxRatePercent ?? this.taxRatePercent,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ProductSkuUpdateTable extends _isd.UpdateTable<ProductSkuTable> {
  ProductSkuUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> skuCode(String value) => _isd.ColumnValue(
    table.skuCode,
    value,
  );

  _isd.ColumnValue<String, String> barcode(String value) => _isd.ColumnValue(
    table.barcode,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<String, String> category(String value) => _isd.ColumnValue(
    table.category,
    value,
  );

  _isd.ColumnValue<double, double> unitPrice(double value) => _isd.ColumnValue(
    table.unitPrice,
    value,
  );

  _isd.ColumnValue<double, double> costPrice(double value) => _isd.ColumnValue(
    table.costPrice,
    value,
  );

  _isd.ColumnValue<double, double> taxRatePercent(double value) =>
      _isd.ColumnValue(
        table.taxRatePercent,
        value,
      );

  _isd.ColumnValue<int, int> stockQuantity(int value) => _isd.ColumnValue(
    table.stockQuantity,
    value,
  );

  _isd.ColumnValue<int, int> lowStockThreshold(int value) => _isd.ColumnValue(
    table.lowStockThreshold,
    value,
  );

  _isd.ColumnValue<bool, bool> isActive(bool value) => _isd.ColumnValue(
    table.isActive,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class ProductSkuTable extends _isd.Table<_isc.UuidValue?> {
  ProductSkuTable({super.tableRelation}) : super(tableName: 'product_skus') {
    updateTable = ProductSkuUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    skuCode = _isd.ColumnString(
      'skuCode',
      this,
    );
    barcode = _isd.ColumnString(
      'barcode',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    category = _isd.ColumnString(
      'category',
      this,
    );
    unitPrice = _isd.ColumnDouble(
      'unitPrice',
      this,
    );
    costPrice = _isd.ColumnDouble(
      'costPrice',
      this,
    );
    taxRatePercent = _isd.ColumnDouble(
      'taxRatePercent',
      this,
      hasDefault: true,
    );
    stockQuantity = _isd.ColumnInt(
      'stockQuantity',
      this,
    );
    lowStockThreshold = _isd.ColumnInt(
      'lowStockThreshold',
      this,
      hasDefault: true,
    );
    isActive = _isd.ColumnBool(
      'isActive',
      this,
      hasDefault: true,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final ProductSkuUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString skuCode;

  late final _isd.ColumnString barcode;

  late final _isd.ColumnString name;

  late final _isd.ColumnString category;

  late final _isd.ColumnDouble unitPrice;

  late final _isd.ColumnDouble costPrice;

  late final _isd.ColumnDouble taxRatePercent;

  late final _isd.ColumnInt stockQuantity;

  late final _isd.ColumnInt lowStockThreshold;

  late final _isd.ColumnBool isActive;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    skuCode,
    barcode,
    name,
    category,
    unitPrice,
    costPrice,
    taxRatePercent,
    stockQuantity,
    lowStockThreshold,
    isActive,
    updatedAt,
  ];
}

class ProductSkuInclude extends _isd.IncludeObject {
  ProductSkuInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => ProductSku.t;
}

class ProductSkuIncludeList extends _isd.IncludeList {
  ProductSkuIncludeList._({
    _isd.WhereExpressionBuilder<ProductSkuTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ProductSku.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => ProductSku.t;
}

class ProductSkuRepository {
  const ProductSkuRepository._();

  /// Returns a list of [ProductSku]s matching the given query parameters.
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
  Future<List<ProductSku>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ProductSkuTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ProductSkuTable>? orderBy,
    _isd.OrderByListBuilder<ProductSkuTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ProductSku>(
      where: where?.call(ProductSku.t),
      orderBy: orderBy?.call(ProductSku.t),
      orderByList: orderByList?.call(ProductSku.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ProductSku]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ProductSku.t`.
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
  _ida.Stream<List<ProductSku>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ProductSkuTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ProductSkuTable>? orderBy,
    _isd.OrderByListBuilder<ProductSkuTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ProductSku>(
      where: where?.call(ProductSku.t),
      orderBy: orderBy?.call(ProductSku.t),
      orderByList: orderByList?.call(ProductSku.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ProductSku] matching the given query parameters.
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
  Future<ProductSku?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ProductSkuTable>? where,
    int? offset,
    _isd.OrderByBuilder<ProductSkuTable>? orderBy,
    _isd.OrderByListBuilder<ProductSkuTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ProductSku>(
      where: where?.call(ProductSku.t),
      orderBy: orderBy?.call(ProductSku.t),
      orderByList: orderByList?.call(ProductSku.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ProductSku] by its [id] or null if no such row exists.
  Future<ProductSku?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ProductSku>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ProductSku]s in the list and returns the inserted rows.
  ///
  /// The returned [ProductSku]s will have their `id` fields set.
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
  Future<List<ProductSku>> insert(
    _isd.DatabaseSession session,
    List<ProductSku> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ProductSku>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ProductSku] and returns the inserted row.
  ///
  /// The returned [ProductSku] will have its `id` field set.
  Future<ProductSku> insertRow(
    _isd.DatabaseSession session,
    ProductSku row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<ProductSku>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ProductSku]s in the list and returns the resulting rows.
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
  /// The returned [ProductSku]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProductSku>> upsert(
    _isd.DatabaseSession session,
    List<ProductSku> rows, {
    required _isd.ColumnSelections<ProductSkuTable> conflictColumns,
    _isd.ColumnSelections<ProductSkuTable>? updateColumns,
    _isd.WhereExpressionBuilder<ProductSkuTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ProductSku>(
      rows,
      conflictColumns: conflictColumns(ProductSku.t),
      updateColumns: updateColumns?.call(ProductSku.t),
      updateWhere: updateWhere?.call(ProductSku.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ProductSku] and returns the resulting row.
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
  /// The returned [ProductSku] will have its `id` field set.
  Future<ProductSku?> upsertRow(
    _isd.DatabaseSession session,
    ProductSku row, {
    required _isd.ColumnSelections<ProductSkuTable> conflictColumns,
    _isd.ColumnSelections<ProductSkuTable>? updateColumns,
    _isd.WhereExpressionBuilder<ProductSkuTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ProductSku>(
      row,
      conflictColumns: conflictColumns(ProductSku.t),
      updateColumns: updateColumns?.call(ProductSku.t),
      updateWhere: updateWhere?.call(ProductSku.t),
      transaction: transaction,
    );
  }

  /// Updates all [ProductSku]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProductSku>> update(
    _isd.DatabaseSession session,
    List<ProductSku> rows, {
    _isd.ColumnSelections<ProductSkuTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ProductSku>(
      rows,
      columns: columns?.call(ProductSku.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ProductSku]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ProductSku> updateRow(
    _isd.DatabaseSession session,
    ProductSku row, {
    _isd.ColumnSelections<ProductSkuTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<ProductSku>(
      row,
      columns: columns?.call(ProductSku.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ProductSku] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ProductSku?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<ProductSkuUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<ProductSku>(
      id,
      columnValues: columnValues(ProductSku.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ProductSku]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProductSku>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<ProductSkuUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<ProductSkuTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ProductSkuTable>? orderBy,
    _isd.OrderByListBuilder<ProductSkuTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ProductSku>(
      columnValues: columnValues(ProductSku.t.updateTable),
      where: where(ProductSku.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ProductSku.t),
      orderByList: orderByList?.call(ProductSku.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ProductSku]s in the list and returns the deleted rows.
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
  Future<List<ProductSku>> delete(
    _isd.DatabaseSession session,
    List<ProductSku> rows, {
    _isd.OrderByBuilder<ProductSkuTable>? orderBy,
    _isd.OrderByListBuilder<ProductSkuTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ProductSku>(
      rows,
      orderBy: orderBy?.call(ProductSku.t),
      orderByList: orderByList?.call(ProductSku.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ProductSku].
  Future<ProductSku> deleteRow(
    _isd.DatabaseSession session,
    ProductSku row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ProductSku>(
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
  Future<List<ProductSku>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ProductSkuTable> where,
    _isd.OrderByBuilder<ProductSkuTable>? orderBy,
    _isd.OrderByListBuilder<ProductSkuTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ProductSku>(
      where: where(ProductSku.t),
      orderBy: orderBy?.call(ProductSku.t),
      orderByList: orderByList?.call(ProductSku.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ProductSkuTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<ProductSku>(
      where: where?.call(ProductSku.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ProductSku] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ProductSkuTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ProductSku>(
      where: where(ProductSku.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
