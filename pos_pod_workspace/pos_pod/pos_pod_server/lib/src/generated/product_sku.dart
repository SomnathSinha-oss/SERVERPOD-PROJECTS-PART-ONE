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

abstract class ProductSku
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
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
    _is.UuidValue? id,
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
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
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
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = ProductSkuTable();

  static const db = ProductSkuRepository._();

  @override
  _is.UuidValue? id;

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
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [ProductSku]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ProductSku copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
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
    _is.WhereExpressionBuilder<ProductSkuTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProductSkuTable>? orderBy,
    _is.OrderByListBuilder<ProductSkuTable>? orderByList,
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
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductSkuImpl extends ProductSku {
  _ProductSkuImpl({
    _is.UuidValue? id,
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
  @_is.useResult
  @override
  ProductSku copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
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
      id: id is _is.UndefinedSentinel ? this.id : id,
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

class ProductSkuUpdateTable extends _is.UpdateTable<ProductSkuTable> {
  ProductSkuUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> skuCode(String value) => _is.ColumnValue(
    table.skuCode,
    value,
  );

  _is.ColumnValue<String, String> barcode(String value) => _is.ColumnValue(
    table.barcode,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> category(String value) => _is.ColumnValue(
    table.category,
    value,
  );

  _is.ColumnValue<double, double> unitPrice(double value) => _is.ColumnValue(
    table.unitPrice,
    value,
  );

  _is.ColumnValue<double, double> costPrice(double value) => _is.ColumnValue(
    table.costPrice,
    value,
  );

  _is.ColumnValue<double, double> taxRatePercent(double value) =>
      _is.ColumnValue(
        table.taxRatePercent,
        value,
      );

  _is.ColumnValue<int, int> stockQuantity(int value) => _is.ColumnValue(
    table.stockQuantity,
    value,
  );

  _is.ColumnValue<int, int> lowStockThreshold(int value) => _is.ColumnValue(
    table.lowStockThreshold,
    value,
  );

  _is.ColumnValue<bool, bool> isActive(bool value) => _is.ColumnValue(
    table.isActive,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class ProductSkuTable extends _is.Table<_is.UuidValue?> {
  ProductSkuTable({super.tableRelation}) : super(tableName: 'product_skus') {
    updateTable = ProductSkuUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    skuCode = _is.ColumnString(
      'skuCode',
      this,
    );
    barcode = _is.ColumnString(
      'barcode',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    category = _is.ColumnString(
      'category',
      this,
    );
    unitPrice = _is.ColumnDouble(
      'unitPrice',
      this,
    );
    costPrice = _is.ColumnDouble(
      'costPrice',
      this,
    );
    taxRatePercent = _is.ColumnDouble(
      'taxRatePercent',
      this,
      hasDefault: true,
    );
    stockQuantity = _is.ColumnInt(
      'stockQuantity',
      this,
    );
    lowStockThreshold = _is.ColumnInt(
      'lowStockThreshold',
      this,
      hasDefault: true,
    );
    isActive = _is.ColumnBool(
      'isActive',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final ProductSkuUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString skuCode;

  late final _is.ColumnString barcode;

  late final _is.ColumnString name;

  late final _is.ColumnString category;

  late final _is.ColumnDouble unitPrice;

  late final _is.ColumnDouble costPrice;

  late final _is.ColumnDouble taxRatePercent;

  late final _is.ColumnInt stockQuantity;

  late final _is.ColumnInt lowStockThreshold;

  late final _is.ColumnBool isActive;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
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

class ProductSkuInclude extends _is.IncludeObject {
  ProductSkuInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => ProductSku.t;
}

class ProductSkuIncludeList extends _is.IncludeList {
  ProductSkuIncludeList._({
    _is.WhereExpressionBuilder<ProductSkuTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ProductSku.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => ProductSku.t;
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProductSkuTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProductSkuTable>? orderBy,
    _is.OrderByListBuilder<ProductSkuTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProductSkuTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProductSkuTable>? orderBy,
    _is.OrderByListBuilder<ProductSkuTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProductSkuTable>? where,
    int? offset,
    _is.OrderByBuilder<ProductSkuTable>? orderBy,
    _is.OrderByListBuilder<ProductSkuTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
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
    _is.DatabaseSession session,
    List<ProductSku> rows, {
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    ProductSku row, {
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    List<ProductSku> rows, {
    required _is.ColumnSelections<ProductSkuTable> conflictColumns,
    _is.ColumnSelections<ProductSkuTable>? updateColumns,
    _is.WhereExpressionBuilder<ProductSkuTable>? updateWhere,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    ProductSku row, {
    required _is.ColumnSelections<ProductSkuTable> conflictColumns,
    _is.ColumnSelections<ProductSkuTable>? updateColumns,
    _is.WhereExpressionBuilder<ProductSkuTable>? updateWhere,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    List<ProductSku> rows, {
    _is.ColumnSelections<ProductSkuTable>? columns,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    ProductSku row, {
    _is.ColumnSelections<ProductSkuTable>? columns,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<ProductSkuUpdateTable> columnValues,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ProductSkuUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ProductSkuTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProductSkuTable>? orderBy,
    _is.OrderByListBuilder<ProductSkuTable>? orderByList,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    List<ProductSku> rows, {
    _is.OrderByBuilder<ProductSkuTable>? orderBy,
    _is.OrderByListBuilder<ProductSkuTable>? orderByList,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session,
    ProductSku row, {
    _is.Transaction? transaction,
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
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProductSkuTable> where,
    _is.OrderByBuilder<ProductSkuTable>? orderBy,
    _is.OrderByListBuilder<ProductSkuTable>? orderByList,
    _is.Transaction? transaction,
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
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProductSkuTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ProductSku>(
      where: where?.call(ProductSku.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ProductSku] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProductSkuTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ProductSku>(
      where: where(ProductSku.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
