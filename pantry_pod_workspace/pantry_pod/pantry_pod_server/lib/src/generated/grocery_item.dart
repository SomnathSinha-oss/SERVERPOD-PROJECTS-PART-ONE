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

/// A synced smart grocery list item.
abstract class GroceryItem
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  GroceryItem._({
    this.id,
    this.spaceId,
    required this.name,
    required this.normalizedName,
    required this.quantity,
    required this.unit,
    required this.aisle,
    this.sourceRecipeId,
    bool? isChecked,
    required this.createdAt,
    required this.updatedAt,
  }) : isChecked = isChecked ?? false;

  factory GroceryItem({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required String normalizedName,
    required double quantity,
    required String unit,
    required String aisle,
    _is.UuidValue? sourceRecipeId,
    bool? isChecked,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _GroceryItemImpl;

  factory GroceryItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return GroceryItem(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      name: jsonSerialization['name'] as String,
      normalizedName: jsonSerialization['normalizedName'] as String,
      quantity: (jsonSerialization['quantity'] as num).toDouble(),
      unit: jsonSerialization['unit'] as String,
      aisle: jsonSerialization['aisle'] as String,
      sourceRecipeId: jsonSerialization['sourceRecipeId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['sourceRecipeId'],
            ),
      isChecked: jsonSerialization['isChecked'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isChecked']),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = GroceryItemTable();

  static const db = GroceryItemRepository._();

  @override
  _is.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Display name of the grocery item.
  String name;

  /// Lowercase trimmed canonical name used for deduplication and pantry matching.
  String normalizedName;

  /// Quantity needed to purchase.
  double quantity;

  /// Measurement unit: g, kg, ml, l, tsp, tbsp, cup, or pcs.
  String unit;

  /// Grocery aisle: Produce, Dairy, Pantry, Spices, Protein, Bakery, or Other.
  String aisle;

  /// Optional source recipe ID if generated from a recipe.
  _is.UuidValue? sourceRecipeId;

  /// Whether the item has been checked off during shopping.
  bool isChecked;

  /// Timestamp when the grocery item was created.
  DateTime createdAt;

  /// Timestamp when the grocery item was last updated.
  DateTime updatedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [GroceryItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  GroceryItem copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    int? spaceId,
    String? name,
    String? normalizedName,
    double? quantity,
    String? unit,
    String? aisle,
    _is.UuidValue? sourceRecipeId = const _is.$UndefinedUuidValue(),
    bool? isChecked,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GroceryItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'normalizedName': normalizedName,
      'quantity': quantity,
      'unit': unit,
      'aisle': aisle,
      if (sourceRecipeId != null) 'sourceRecipeId': sourceRecipeId?.toJson(),
      'isChecked': isChecked,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GroceryItem',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'name': name,
      'normalizedName': normalizedName,
      'quantity': quantity,
      'unit': unit,
      'aisle': aisle,
      if (sourceRecipeId != null) 'sourceRecipeId': sourceRecipeId?.toJson(),
      'isChecked': isChecked,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static GroceryItemInclude include() {
    return GroceryItemInclude._();
  }

  static GroceryItemIncludeList includeList({
    _is.WhereExpressionBuilder<GroceryItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroceryItemTable>? orderBy,
    _is.OrderByListBuilder<GroceryItemTable>? orderByList,
    GroceryItemInclude? include,
  }) {
    return GroceryItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GroceryItem.t),
      orderByList: orderByList?.call(GroceryItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GroceryItemImpl extends GroceryItem {
  _GroceryItemImpl({
    _is.UuidValue? id,
    int? spaceId,
    required String name,
    required String normalizedName,
    required double quantity,
    required String unit,
    required String aisle,
    _is.UuidValue? sourceRecipeId,
    bool? isChecked,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         name: name,
         normalizedName: normalizedName,
         quantity: quantity,
         unit: unit,
         aisle: aisle,
         sourceRecipeId: sourceRecipeId,
         isChecked: isChecked,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [GroceryItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  GroceryItem copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? name,
    String? normalizedName,
    double? quantity,
    String? unit,
    String? aisle,
    _is.UuidValue? sourceRecipeId = const _is.$UndefinedUuidValue(),
    bool? isChecked,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GroceryItem(
      id: id is _is.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      aisle: aisle ?? this.aisle,
      sourceRecipeId: sourceRecipeId is _is.UndefinedSentinel
          ? this.sourceRecipeId
          : sourceRecipeId,
      isChecked: isChecked ?? this.isChecked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class GroceryItemUpdateTable extends _is.UpdateTable<GroceryItemTable> {
  GroceryItemUpdateTable(super.table);

  _is.ColumnValue<int, int> spaceId(int? value) => _is.ColumnValue(
    table.spaceId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> normalizedName(String value) =>
      _is.ColumnValue(
        table.normalizedName,
        value,
      );

  _is.ColumnValue<double, double> quantity(double value) => _is.ColumnValue(
    table.quantity,
    value,
  );

  _is.ColumnValue<String, String> unit(String value) => _is.ColumnValue(
    table.unit,
    value,
  );

  _is.ColumnValue<String, String> aisle(String value) => _is.ColumnValue(
    table.aisle,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> sourceRecipeId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.sourceRecipeId,
    value,
  );

  _is.ColumnValue<bool, bool> isChecked(bool value) => _is.ColumnValue(
    table.isChecked,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class GroceryItemTable extends _is.Table<_is.UuidValue?> {
  GroceryItemTable({super.tableRelation}) : super(tableName: 'grocery_items') {
    updateTable = GroceryItemUpdateTable(this);
    spaceId = _is.ColumnInt(
      'spaceId',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    normalizedName = _is.ColumnString(
      'normalizedName',
      this,
    );
    quantity = _is.ColumnDouble(
      'quantity',
      this,
    );
    unit = _is.ColumnString(
      'unit',
      this,
    );
    aisle = _is.ColumnString(
      'aisle',
      this,
    );
    sourceRecipeId = _is.ColumnUuid(
      'sourceRecipeId',
      this,
    );
    isChecked = _is.ColumnBool(
      'isChecked',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final GroceryItemUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _is.ColumnInt spaceId;

  /// Display name of the grocery item.
  late final _is.ColumnString name;

  /// Lowercase trimmed canonical name used for deduplication and pantry matching.
  late final _is.ColumnString normalizedName;

  /// Quantity needed to purchase.
  late final _is.ColumnDouble quantity;

  /// Measurement unit: g, kg, ml, l, tsp, tbsp, cup, or pcs.
  late final _is.ColumnString unit;

  /// Grocery aisle: Produce, Dairy, Pantry, Spices, Protein, Bakery, or Other.
  late final _is.ColumnString aisle;

  /// Optional source recipe ID if generated from a recipe.
  late final _is.ColumnUuid sourceRecipeId;

  /// Whether the item has been checked off during shopping.
  late final _is.ColumnBool isChecked;

  /// Timestamp when the grocery item was created.
  late final _is.ColumnDateTime createdAt;

  /// Timestamp when the grocery item was last updated.
  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    spaceId,
    name,
    normalizedName,
    quantity,
    unit,
    aisle,
    sourceRecipeId,
    isChecked,
    createdAt,
    updatedAt,
  ];
}

class GroceryItemInclude extends _is.IncludeObject {
  GroceryItemInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => GroceryItem.t;
}

class GroceryItemIncludeList extends _is.IncludeList {
  GroceryItemIncludeList._({
    _is.WhereExpressionBuilder<GroceryItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GroceryItem.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => GroceryItem.t;
}

class GroceryItemRepository {
  const GroceryItemRepository._();

  /// Returns a list of [GroceryItem]s matching the given query parameters.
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
  Future<List<GroceryItem>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroceryItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroceryItemTable>? orderBy,
    _is.OrderByListBuilder<GroceryItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GroceryItem>(
      where: where?.call(GroceryItem.t),
      orderBy: orderBy?.call(GroceryItem.t),
      orderByList: orderByList?.call(GroceryItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [GroceryItem]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `GroceryItem.t`.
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
  _ida.Stream<List<GroceryItem>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroceryItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroceryItemTable>? orderBy,
    _is.OrderByListBuilder<GroceryItemTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<GroceryItem>(
      where: where?.call(GroceryItem.t),
      orderBy: orderBy?.call(GroceryItem.t),
      orderByList: orderByList?.call(GroceryItem.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [GroceryItem] matching the given query parameters.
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
  Future<GroceryItem?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroceryItemTable>? where,
    int? offset,
    _is.OrderByBuilder<GroceryItemTable>? orderBy,
    _is.OrderByListBuilder<GroceryItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GroceryItem>(
      where: where?.call(GroceryItem.t),
      orderBy: orderBy?.call(GroceryItem.t),
      orderByList: orderByList?.call(GroceryItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GroceryItem] by its [id] or null if no such row exists.
  Future<GroceryItem?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GroceryItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GroceryItem]s in the list and returns the inserted rows.
  ///
  /// The returned [GroceryItem]s will have their `id` fields set.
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
  Future<List<GroceryItem>> insert(
    _is.DatabaseSession session,
    List<GroceryItem> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<GroceryItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [GroceryItem] and returns the inserted row.
  ///
  /// The returned [GroceryItem] will have its `id` field set.
  Future<GroceryItem> insertRow(
    _is.DatabaseSession session,
    GroceryItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<GroceryItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [GroceryItem]s in the list and returns the resulting rows.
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
  /// The returned [GroceryItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroceryItem>> upsert(
    _is.DatabaseSession session,
    List<GroceryItem> rows, {
    required _is.ColumnSelections<GroceryItemTable> conflictColumns,
    _is.ColumnSelections<GroceryItemTable>? updateColumns,
    _is.WhereExpressionBuilder<GroceryItemTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<GroceryItem>(
      rows,
      conflictColumns: conflictColumns(GroceryItem.t),
      updateColumns: updateColumns?.call(GroceryItem.t),
      updateWhere: updateWhere?.call(GroceryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [GroceryItem] and returns the resulting row.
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
  /// The returned [GroceryItem] will have its `id` field set.
  Future<GroceryItem?> upsertRow(
    _is.DatabaseSession session,
    GroceryItem row, {
    required _is.ColumnSelections<GroceryItemTable> conflictColumns,
    _is.ColumnSelections<GroceryItemTable>? updateColumns,
    _is.WhereExpressionBuilder<GroceryItemTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<GroceryItem>(
      row,
      conflictColumns: conflictColumns(GroceryItem.t),
      updateColumns: updateColumns?.call(GroceryItem.t),
      updateWhere: updateWhere?.call(GroceryItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [GroceryItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroceryItem>> update(
    _is.DatabaseSession session,
    List<GroceryItem> rows, {
    _is.ColumnSelections<GroceryItemTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<GroceryItem>(
      rows,
      columns: columns?.call(GroceryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [GroceryItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GroceryItem> updateRow(
    _is.DatabaseSession session,
    GroceryItem row, {
    _is.ColumnSelections<GroceryItemTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<GroceryItem>(
      row,
      columns: columns?.call(GroceryItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GroceryItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GroceryItem?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<GroceryItemUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<GroceryItem>(
      id,
      columnValues: columnValues(GroceryItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GroceryItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroceryItem>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<GroceryItemUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<GroceryItemTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GroceryItemTable>? orderBy,
    _is.OrderByListBuilder<GroceryItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<GroceryItem>(
      columnValues: columnValues(GroceryItem.t.updateTable),
      where: where(GroceryItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GroceryItem.t),
      orderByList: orderByList?.call(GroceryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [GroceryItem]s in the list and returns the deleted rows.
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
  Future<List<GroceryItem>> delete(
    _is.DatabaseSession session,
    List<GroceryItem> rows, {
    _is.OrderByBuilder<GroceryItemTable>? orderBy,
    _is.OrderByListBuilder<GroceryItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<GroceryItem>(
      rows,
      orderBy: orderBy?.call(GroceryItem.t),
      orderByList: orderByList?.call(GroceryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [GroceryItem].
  Future<GroceryItem> deleteRow(
    _is.DatabaseSession session,
    GroceryItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GroceryItem>(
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
  Future<List<GroceryItem>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GroceryItemTable> where,
    _is.OrderByBuilder<GroceryItemTable>? orderBy,
    _is.OrderByListBuilder<GroceryItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<GroceryItem>(
      where: where(GroceryItem.t),
      orderBy: orderBy?.call(GroceryItem.t),
      orderByList: orderByList?.call(GroceryItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GroceryItemTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<GroceryItem>(
      where: where?.call(GroceryItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GroceryItem] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GroceryItemTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GroceryItem>(
      where: where(GroceryItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
