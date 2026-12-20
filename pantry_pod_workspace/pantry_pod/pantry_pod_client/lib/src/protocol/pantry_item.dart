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

/// A synced pantry inventory item tracked in the user's space.
abstract class PantryItem
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  PantryItem._({
    this.id,
    this.spaceId,
    required this.name,
    required this.normalizedName,
    required this.quantity,
    required this.unit,
    required this.aisle,
    double? lowStockThreshold,
    this.expiresAt,
    required this.updatedAt,
  }) : lowStockThreshold = lowStockThreshold ?? 1.0;

  factory PantryItem({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    required String normalizedName,
    required double quantity,
    required String unit,
    required String aisle,
    double? lowStockThreshold,
    DateTime? expiresAt,
    required DateTime updatedAt,
  }) = _PantryItemImpl;

  factory PantryItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return PantryItem(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      normalizedName: jsonSerialization['normalizedName'] as String,
      quantity: (jsonSerialization['quantity'] as num).toDouble(),
      unit: jsonSerialization['unit'] as String,
      aisle: jsonSerialization['aisle'] as String,
      lowStockThreshold: (jsonSerialization['lowStockThreshold'] as num?)
          ?.toDouble(),
      expiresAt: jsonSerialization['expiresAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = PantryItemTable();

  static const db = PantryItemRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Display name of the pantry item.
  String name;

  /// Lowercase trimmed canonical name (unique per space).
  String normalizedName;

  /// Current quantity available in the pantry.
  double quantity;

  /// Measurement unit: g, kg, ml, l, tsp, tbsp, cup, or pcs.
  String unit;

  /// Grocery aisle: Produce, Dairy, Pantry, Spices, Protein, Bakery, or Other.
  String aisle;

  /// Quantity at or below which the item triggers a low-stock warning.
  double lowStockThreshold;

  /// Optional expiration timestamp for spoilage alerts.
  DateTime? expiresAt;

  /// Timestamp when the pantry item was last updated.
  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [PantryItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PantryItem copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    String? normalizedName,
    double? quantity,
    String? unit,
    String? aisle,
    double? lowStockThreshold,
    DateTime? expiresAt = const _isc.$UndefinedDateTime(),
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PantryItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'normalizedName': normalizedName,
      'quantity': quantity,
      'unit': unit,
      'aisle': aisle,
      'lowStockThreshold': lowStockThreshold,
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PantryItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'normalizedName': normalizedName,
      'quantity': quantity,
      'unit': unit,
      'aisle': aisle,
      'lowStockThreshold': lowStockThreshold,
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static PantryItemInclude include() {
    return PantryItemInclude._();
  }

  static PantryItemIncludeList includeList({
    _isd.WhereExpressionBuilder<PantryItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<PantryItemTable>? orderBy,
    _isd.OrderByListBuilder<PantryItemTable>? orderByList,
    PantryItemInclude? include,
  }) {
    return PantryItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PantryItem.t),
      orderByList: orderByList?.call(PantryItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PantryItemImpl extends PantryItem {
  _PantryItemImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String name,
    required String normalizedName,
    required double quantity,
    required String unit,
    required String aisle,
    double? lowStockThreshold,
    DateTime? expiresAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         normalizedName: normalizedName,
         quantity: quantity,
         unit: unit,
         aisle: aisle,
         lowStockThreshold: lowStockThreshold,
         expiresAt: expiresAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [PantryItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PantryItem copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    String? normalizedName,
    double? quantity,
    String? unit,
    String? aisle,
    double? lowStockThreshold,
    DateTime? expiresAt = const _isc.$UndefinedDateTime(),
    DateTime? updatedAt,
  }) {
    return PantryItem(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      aisle: aisle ?? this.aisle,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      expiresAt: expiresAt is _isc.UndefinedSentinel
          ? this.expiresAt
          : expiresAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PantryItemUpdateTable extends _isd.UpdateTable<PantryItemTable> {
  PantryItemUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> name(String value) => _isd.ColumnValue(
    table.name,
    value,
  );

  _isd.ColumnValue<String, String> normalizedName(String value) =>
      _isd.ColumnValue(
        table.normalizedName,
        value,
      );

  _isd.ColumnValue<double, double> quantity(double value) => _isd.ColumnValue(
    table.quantity,
    value,
  );

  _isd.ColumnValue<String, String> unit(String value) => _isd.ColumnValue(
    table.unit,
    value,
  );

  _isd.ColumnValue<String, String> aisle(String value) => _isd.ColumnValue(
    table.aisle,
    value,
  );

  _isd.ColumnValue<double, double> lowStockThreshold(double value) =>
      _isd.ColumnValue(
        table.lowStockThreshold,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> expiresAt(DateTime? value) =>
      _isd.ColumnValue(
        table.expiresAt,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class PantryItemTable extends _isd.Table<_isc.UuidValue?> {
  PantryItemTable({super.tableRelation}) : super(tableName: 'pantry_items') {
    updateTable = PantryItemUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    name = _isd.ColumnString(
      'name',
      this,
    );
    normalizedName = _isd.ColumnString(
      'normalizedName',
      this,
    );
    quantity = _isd.ColumnDouble(
      'quantity',
      this,
    );
    unit = _isd.ColumnString(
      'unit',
      this,
    );
    aisle = _isd.ColumnString(
      'aisle',
      this,
    );
    lowStockThreshold = _isd.ColumnDouble(
      'lowStockThreshold',
      this,
      hasDefault: true,
    );
    expiresAt = _isd.ColumnDateTime(
      'expiresAt',
      this,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final PantryItemUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  /// Display name of the pantry item.
  late final _isd.ColumnString name;

  /// Lowercase trimmed canonical name (unique per space).
  late final _isd.ColumnString normalizedName;

  /// Current quantity available in the pantry.
  late final _isd.ColumnDouble quantity;

  /// Measurement unit: g, kg, ml, l, tsp, tbsp, cup, or pcs.
  late final _isd.ColumnString unit;

  /// Grocery aisle: Produce, Dairy, Pantry, Spices, Protein, Bakery, or Other.
  late final _isd.ColumnString aisle;

  /// Quantity at or below which the item triggers a low-stock warning.
  late final _isd.ColumnDouble lowStockThreshold;

  /// Optional expiration timestamp for spoilage alerts.
  late final _isd.ColumnDateTime expiresAt;

  /// Timestamp when the pantry item was last updated.
  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    name,
    normalizedName,
    quantity,
    unit,
    aisle,
    lowStockThreshold,
    expiresAt,
    updatedAt,
  ];
}

class PantryItemInclude extends _isd.IncludeObject {
  PantryItemInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => PantryItem.t;
}

class PantryItemIncludeList extends _isd.IncludeList {
  PantryItemIncludeList._({
    _isd.WhereExpressionBuilder<PantryItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PantryItem.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => PantryItem.t;
}

class PantryItemRepository {
  const PantryItemRepository._();

  /// Returns a list of [PantryItem]s matching the given query parameters.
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
  Future<List<PantryItem>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<PantryItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<PantryItemTable>? orderBy,
    _isd.OrderByListBuilder<PantryItemTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PantryItem>(
      where: where?.call(PantryItem.t),
      orderBy: orderBy?.call(PantryItem.t),
      orderByList: orderByList?.call(PantryItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PantryItem]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PantryItem.t`.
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
  _ida.Stream<List<PantryItem>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<PantryItemTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<PantryItemTable>? orderBy,
    _isd.OrderByListBuilder<PantryItemTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PantryItem>(
      where: where?.call(PantryItem.t),
      orderBy: orderBy?.call(PantryItem.t),
      orderByList: orderByList?.call(PantryItem.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PantryItem] matching the given query parameters.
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
  Future<PantryItem?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<PantryItemTable>? where,
    int? offset,
    _isd.OrderByBuilder<PantryItemTable>? orderBy,
    _isd.OrderByListBuilder<PantryItemTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PantryItem>(
      where: where?.call(PantryItem.t),
      orderBy: orderBy?.call(PantryItem.t),
      orderByList: orderByList?.call(PantryItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PantryItem] by its [id] or null if no such row exists.
  Future<PantryItem?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PantryItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PantryItem]s in the list and returns the inserted rows.
  ///
  /// The returned [PantryItem]s will have their `id` fields set.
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
  Future<List<PantryItem>> insert(
    _isd.DatabaseSession session,
    List<PantryItem> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PantryItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PantryItem] and returns the inserted row.
  ///
  /// The returned [PantryItem] will have its `id` field set.
  Future<PantryItem> insertRow(
    _isd.DatabaseSession session,
    PantryItem row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<PantryItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PantryItem]s in the list and returns the resulting rows.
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
  /// The returned [PantryItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PantryItem>> upsert(
    _isd.DatabaseSession session,
    List<PantryItem> rows, {
    required _isd.ColumnSelections<PantryItemTable> conflictColumns,
    _isd.ColumnSelections<PantryItemTable>? updateColumns,
    _isd.WhereExpressionBuilder<PantryItemTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PantryItem>(
      rows,
      conflictColumns: conflictColumns(PantryItem.t),
      updateColumns: updateColumns?.call(PantryItem.t),
      updateWhere: updateWhere?.call(PantryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PantryItem] and returns the resulting row.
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
  /// The returned [PantryItem] will have its `id` field set.
  Future<PantryItem?> upsertRow(
    _isd.DatabaseSession session,
    PantryItem row, {
    required _isd.ColumnSelections<PantryItemTable> conflictColumns,
    _isd.ColumnSelections<PantryItemTable>? updateColumns,
    _isd.WhereExpressionBuilder<PantryItemTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PantryItem>(
      row,
      conflictColumns: conflictColumns(PantryItem.t),
      updateColumns: updateColumns?.call(PantryItem.t),
      updateWhere: updateWhere?.call(PantryItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [PantryItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PantryItem>> update(
    _isd.DatabaseSession session,
    List<PantryItem> rows, {
    _isd.ColumnSelections<PantryItemTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PantryItem>(
      rows,
      columns: columns?.call(PantryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PantryItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PantryItem> updateRow(
    _isd.DatabaseSession session,
    PantryItem row, {
    _isd.ColumnSelections<PantryItemTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<PantryItem>(
      row,
      columns: columns?.call(PantryItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PantryItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PantryItem?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<PantryItemUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<PantryItem>(
      id,
      columnValues: columnValues(PantryItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PantryItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PantryItem>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<PantryItemUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<PantryItemTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<PantryItemTable>? orderBy,
    _isd.OrderByListBuilder<PantryItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PantryItem>(
      columnValues: columnValues(PantryItem.t.updateTable),
      where: where(PantryItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PantryItem.t),
      orderByList: orderByList?.call(PantryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PantryItem]s in the list and returns the deleted rows.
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
  Future<List<PantryItem>> delete(
    _isd.DatabaseSession session,
    List<PantryItem> rows, {
    _isd.OrderByBuilder<PantryItemTable>? orderBy,
    _isd.OrderByListBuilder<PantryItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PantryItem>(
      rows,
      orderBy: orderBy?.call(PantryItem.t),
      orderByList: orderByList?.call(PantryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PantryItem].
  Future<PantryItem> deleteRow(
    _isd.DatabaseSession session,
    PantryItem row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PantryItem>(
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
  Future<List<PantryItem>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<PantryItemTable> where,
    _isd.OrderByBuilder<PantryItemTable>? orderBy,
    _isd.OrderByListBuilder<PantryItemTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PantryItem>(
      where: where(PantryItem.t),
      orderBy: orderBy?.call(PantryItem.t),
      orderByList: orderByList?.call(PantryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<PantryItemTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<PantryItem>(
      where: where?.call(PantryItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PantryItem] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<PantryItemTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PantryItem>(
      where: where(PantryItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
