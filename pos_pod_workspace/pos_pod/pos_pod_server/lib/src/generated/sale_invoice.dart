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

abstract class SaleInvoice
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  SaleInvoice._({
    this.id,
    this.spaceId,
    required this.invoiceNumber,
    this.customerName,
    this.customerPhone,
    required this.paymentMethod,
    required this.subtotal,
    required this.taxTotal,
    double? discountAmount,
    required this.grandTotal,
    required this.dateKey,
    DateTime? createdAt,
  }) : discountAmount = discountAmount ?? 0.0,
       createdAt = createdAt ?? DateTime.now();

  factory SaleInvoice({
    _is.UuidValue? id,
    int? spaceId,
    required String invoiceNumber,
    String? customerName,
    String? customerPhone,
    required String paymentMethod,
    required double subtotal,
    required double taxTotal,
    double? discountAmount,
    required double grandTotal,
    required String dateKey,
    DateTime? createdAt,
  }) = _SaleInvoiceImpl;

  factory SaleInvoice.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaleInvoice(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      invoiceNumber: jsonSerialization['invoiceNumber'] as String,
      customerName: jsonSerialization['customerName'] as String?,
      customerPhone: jsonSerialization['customerPhone'] as String?,
      paymentMethod: jsonSerialization['paymentMethod'] as String,
      subtotal: (jsonSerialization['subtotal'] as num).toDouble(),
      taxTotal: (jsonSerialization['taxTotal'] as num).toDouble(),
      discountAmount: (jsonSerialization['discountAmount'] as num?)?.toDouble(),
      grandTotal: (jsonSerialization['grandTotal'] as num).toDouble(),
      dateKey: jsonSerialization['dateKey'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = SaleInvoiceTable();

  static const db = SaleInvoiceRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String invoiceNumber;

  String? customerName;

  String? customerPhone;

  String paymentMethod;

  double subtotal;

  double taxTotal;

  double discountAmount;

  double grandTotal;

  String dateKey;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [SaleInvoice]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SaleInvoice copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? invoiceNumber,
    String? customerName,
    String? customerPhone,
    String? paymentMethod,
    double? subtotal,
    double? taxTotal,
    double? discountAmount,
    double? grandTotal,
    String? dateKey,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaleInvoice',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'invoiceNumber': invoiceNumber,
      if (customerName != null) 'customerName': customerName,
      if (customerPhone != null) 'customerPhone': customerPhone,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'taxTotal': taxTotal,
      'discountAmount': discountAmount,
      'grandTotal': grandTotal,
      'dateKey': dateKey,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaleInvoice',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'invoiceNumber': invoiceNumber,
      if (customerName != null) 'customerName': customerName,
      if (customerPhone != null) 'customerPhone': customerPhone,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'taxTotal': taxTotal,
      'discountAmount': discountAmount,
      'grandTotal': grandTotal,
      'dateKey': dateKey,
      'createdAt': createdAt.toJson(),
    };
  }

  static SaleInvoiceInclude include() {
    return SaleInvoiceInclude._();
  }

  static SaleInvoiceIncludeList includeList({
    _is.WhereExpressionBuilder<SaleInvoiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleInvoiceTable>? orderBy,
    _is.OrderByListBuilder<SaleInvoiceTable>? orderByList,
    SaleInvoiceInclude? include,
  }) {
    return SaleInvoiceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SaleInvoice.t),
      orderByList: orderByList?.call(SaleInvoice.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SaleInvoiceImpl extends SaleInvoice {
  _SaleInvoiceImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String invoiceNumber,
    String? customerName,
    String? customerPhone,
    required String paymentMethod,
    required double subtotal,
    required double taxTotal,
    double? discountAmount,
    required double grandTotal,
    required String dateKey,
    DateTime? createdAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         invoiceNumber: invoiceNumber,
         customerName: customerName,
         customerPhone: customerPhone,
         paymentMethod: paymentMethod,
         subtotal: subtotal,
         taxTotal: taxTotal,
         discountAmount: discountAmount,
         grandTotal: grandTotal,
         dateKey: dateKey,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SaleInvoice]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SaleInvoice copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? invoiceNumber,
    Object? customerName = _Undefined,
    Object? customerPhone = _Undefined,
    String? paymentMethod,
    double? subtotal,
    double? taxTotal,
    double? discountAmount,
    double? grandTotal,
    String? dateKey,
    DateTime? createdAt,
  }) {
    return SaleInvoice(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerName: customerName is String? ? customerName : this.customerName,
      customerPhone: customerPhone is String?
          ? customerPhone
          : this.customerPhone,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      subtotal: subtotal ?? this.subtotal,
      taxTotal: taxTotal ?? this.taxTotal,
      discountAmount: discountAmount ?? this.discountAmount,
      grandTotal: grandTotal ?? this.grandTotal,
      dateKey: dateKey ?? this.dateKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SaleInvoiceUpdateTable extends _is.UpdateTable<SaleInvoiceTable> {
  SaleInvoiceUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> invoiceNumber(String value) =>
      _is.ColumnValue(
        table.invoiceNumber,
        value,
      );

  _is.ColumnValue<String, String> customerName(String? value) =>
      _is.ColumnValue(
        table.customerName,
        value,
      );

  _is.ColumnValue<String, String> customerPhone(String? value) =>
      _is.ColumnValue(
        table.customerPhone,
        value,
      );

  _is.ColumnValue<String, String> paymentMethod(String value) =>
      _is.ColumnValue(
        table.paymentMethod,
        value,
      );

  _is.ColumnValue<double, double> subtotal(double value) => _is.ColumnValue(
    table.subtotal,
    value,
  );

  _is.ColumnValue<double, double> taxTotal(double value) => _is.ColumnValue(
    table.taxTotal,
    value,
  );

  _is.ColumnValue<double, double> discountAmount(double value) =>
      _is.ColumnValue(
        table.discountAmount,
        value,
      );

  _is.ColumnValue<double, double> grandTotal(double value) => _is.ColumnValue(
    table.grandTotal,
    value,
  );

  _is.ColumnValue<String, String> dateKey(String value) => _is.ColumnValue(
    table.dateKey,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class SaleInvoiceTable extends _is.Table<_is.UuidValue?> {
  SaleInvoiceTable({super.tableRelation}) : super(tableName: 'sale_invoices') {
    updateTable = SaleInvoiceUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    invoiceNumber = _is.ColumnString(
      'invoiceNumber',
      this,
    );
    customerName = _is.ColumnString(
      'customerName',
      this,
    );
    customerPhone = _is.ColumnString(
      'customerPhone',
      this,
    );
    paymentMethod = _is.ColumnString(
      'paymentMethod',
      this,
    );
    subtotal = _is.ColumnDouble(
      'subtotal',
      this,
    );
    taxTotal = _is.ColumnDouble(
      'taxTotal',
      this,
    );
    discountAmount = _is.ColumnDouble(
      'discountAmount',
      this,
      hasDefault: true,
    );
    grandTotal = _is.ColumnDouble(
      'grandTotal',
      this,
    );
    dateKey = _is.ColumnString(
      'dateKey',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final SaleInvoiceUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  late final _is.ColumnString invoiceNumber;

  late final _is.ColumnString customerName;

  late final _is.ColumnString customerPhone;

  late final _is.ColumnString paymentMethod;

  late final _is.ColumnDouble subtotal;

  late final _is.ColumnDouble taxTotal;

  late final _is.ColumnDouble discountAmount;

  late final _is.ColumnDouble grandTotal;

  late final _is.ColumnString dateKey;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    invoiceNumber,
    customerName,
    customerPhone,
    paymentMethod,
    subtotal,
    taxTotal,
    discountAmount,
    grandTotal,
    dateKey,
    createdAt,
  ];
}

class SaleInvoiceInclude extends _is.IncludeObject {
  SaleInvoiceInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => SaleInvoice.t;
}

class SaleInvoiceIncludeList extends _is.IncludeList {
  SaleInvoiceIncludeList._({
    _is.WhereExpressionBuilder<SaleInvoiceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SaleInvoice.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => SaleInvoice.t;
}

class SaleInvoiceRepository {
  const SaleInvoiceRepository._();

  /// Returns a list of [SaleInvoice]s matching the given query parameters.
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
  Future<List<SaleInvoice>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleInvoiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleInvoiceTable>? orderBy,
    _is.OrderByListBuilder<SaleInvoiceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SaleInvoice>(
      where: where?.call(SaleInvoice.t),
      orderBy: orderBy?.call(SaleInvoice.t),
      orderByList: orderByList?.call(SaleInvoice.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SaleInvoice]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SaleInvoice.t`.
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
  _ida.Stream<List<SaleInvoice>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleInvoiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleInvoiceTable>? orderBy,
    _is.OrderByListBuilder<SaleInvoiceTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SaleInvoice>(
      where: where?.call(SaleInvoice.t),
      orderBy: orderBy?.call(SaleInvoice.t),
      orderByList: orderByList?.call(SaleInvoice.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SaleInvoice] matching the given query parameters.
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
  Future<SaleInvoice?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleInvoiceTable>? where,
    int? offset,
    _is.OrderByBuilder<SaleInvoiceTable>? orderBy,
    _is.OrderByListBuilder<SaleInvoiceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SaleInvoice>(
      where: where?.call(SaleInvoice.t),
      orderBy: orderBy?.call(SaleInvoice.t),
      orderByList: orderByList?.call(SaleInvoice.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SaleInvoice] by its [id] or null if no such row exists.
  Future<SaleInvoice?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SaleInvoice>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SaleInvoice]s in the list and returns the inserted rows.
  ///
  /// The returned [SaleInvoice]s will have their `id` fields set.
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
  Future<List<SaleInvoice>> insert(
    _is.DatabaseSession session,
    List<SaleInvoice> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SaleInvoice>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SaleInvoice] and returns the inserted row.
  ///
  /// The returned [SaleInvoice] will have its `id` field set.
  Future<SaleInvoice> insertRow(
    _is.DatabaseSession session,
    SaleInvoice row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SaleInvoice>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SaleInvoice]s in the list and returns the resulting rows.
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
  /// The returned [SaleInvoice]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleInvoice>> upsert(
    _is.DatabaseSession session,
    List<SaleInvoice> rows, {
    required _is.ColumnSelections<SaleInvoiceTable> conflictColumns,
    _is.ColumnSelections<SaleInvoiceTable>? updateColumns,
    _is.WhereExpressionBuilder<SaleInvoiceTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SaleInvoice>(
      rows,
      conflictColumns: conflictColumns(SaleInvoice.t),
      updateColumns: updateColumns?.call(SaleInvoice.t),
      updateWhere: updateWhere?.call(SaleInvoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SaleInvoice] and returns the resulting row.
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
  /// The returned [SaleInvoice] will have its `id` field set.
  Future<SaleInvoice?> upsertRow(
    _is.DatabaseSession session,
    SaleInvoice row, {
    required _is.ColumnSelections<SaleInvoiceTable> conflictColumns,
    _is.ColumnSelections<SaleInvoiceTable>? updateColumns,
    _is.WhereExpressionBuilder<SaleInvoiceTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SaleInvoice>(
      row,
      conflictColumns: conflictColumns(SaleInvoice.t),
      updateColumns: updateColumns?.call(SaleInvoice.t),
      updateWhere: updateWhere?.call(SaleInvoice.t),
      transaction: transaction,
    );
  }

  /// Updates all [SaleInvoice]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleInvoice>> update(
    _is.DatabaseSession session,
    List<SaleInvoice> rows, {
    _is.ColumnSelections<SaleInvoiceTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SaleInvoice>(
      rows,
      columns: columns?.call(SaleInvoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SaleInvoice]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SaleInvoice> updateRow(
    _is.DatabaseSession session,
    SaleInvoice row, {
    _is.ColumnSelections<SaleInvoiceTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SaleInvoice>(
      row,
      columns: columns?.call(SaleInvoice.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SaleInvoice] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SaleInvoice?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<SaleInvoiceUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SaleInvoice>(
      id,
      columnValues: columnValues(SaleInvoice.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SaleInvoice]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleInvoice>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SaleInvoiceUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SaleInvoiceTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleInvoiceTable>? orderBy,
    _is.OrderByListBuilder<SaleInvoiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SaleInvoice>(
      columnValues: columnValues(SaleInvoice.t.updateTable),
      where: where(SaleInvoice.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SaleInvoice.t),
      orderByList: orderByList?.call(SaleInvoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SaleInvoice]s in the list and returns the deleted rows.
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
  Future<List<SaleInvoice>> delete(
    _is.DatabaseSession session,
    List<SaleInvoice> rows, {
    _is.OrderByBuilder<SaleInvoiceTable>? orderBy,
    _is.OrderByListBuilder<SaleInvoiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SaleInvoice>(
      rows,
      orderBy: orderBy?.call(SaleInvoice.t),
      orderByList: orderByList?.call(SaleInvoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SaleInvoice].
  Future<SaleInvoice> deleteRow(
    _is.DatabaseSession session,
    SaleInvoice row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SaleInvoice>(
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
  Future<List<SaleInvoice>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SaleInvoiceTable> where,
    _is.OrderByBuilder<SaleInvoiceTable>? orderBy,
    _is.OrderByListBuilder<SaleInvoiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SaleInvoice>(
      where: where(SaleInvoice.t),
      orderBy: orderBy?.call(SaleInvoice.t),
      orderByList: orderByList?.call(SaleInvoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleInvoiceTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SaleInvoice>(
      where: where?.call(SaleInvoice.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SaleInvoice] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SaleInvoiceTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SaleInvoice>(
      where: where(SaleInvoice.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
