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

/// A synced ingredient line item belonging to a recipe.
abstract class RecipeIngredient
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  RecipeIngredient._({
    this.id,
    this.spaceId,
    required this.recipeId,
    required this.name,
    required this.normalizedName,
    required this.quantity,
    required this.unit,
    required this.aisle,
    this.notes,
  });

  factory RecipeIngredient({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue recipeId,
    required String name,
    required String normalizedName,
    required double quantity,
    required String unit,
    required String aisle,
    String? notes,
  }) = _RecipeIngredientImpl;

  factory RecipeIngredient.fromJson(Map<String, dynamic> jsonSerialization) {
    return RecipeIngredient(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      recipeId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['recipeId'],
      ),
      name: jsonSerialization['name'] as String,
      normalizedName: jsonSerialization['normalizedName'] as String,
      quantity: (jsonSerialization['quantity'] as num).toDouble(),
      unit: jsonSerialization['unit'] as String,
      aisle: jsonSerialization['aisle'] as String,
      notes: jsonSerialization['notes'] as String?,
    );
  }

  static final t = RecipeIngredientTable();

  static const db = RecipeIngredientRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  /// Parent recipe ID (deferred FK so out-of-order CRDT merges commit cleanly).
  _isc.UuidValue recipeId;

  /// Display name of the ingredient.
  String name;

  /// Lowercase trimmed canonical name used for pantry and grocery matching.
  String normalizedName;

  /// Baseline quantity for the parent recipe's baseServings.
  double quantity;

  /// Measurement unit: g, kg, ml, l, tsp, tbsp, cup, or pcs.
  String unit;

  /// Grocery aisle: Produce, Dairy, Pantry, Spices, Protein, Bakery, or Other.
  String aisle;

  /// Optional prep or substitution notes.
  String? notes;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [RecipeIngredient]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RecipeIngredient copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? recipeId,
    String? name,
    String? normalizedName,
    double? quantity,
    String? unit,
    String? aisle,
    String? notes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RecipeIngredient',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'recipeId': recipeId.toJson(),
      'name': name,
      'normalizedName': normalizedName,
      'quantity': quantity,
      'unit': unit,
      'aisle': aisle,
      if (notes != null) 'notes': notes,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RecipeIngredient',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'recipeId': recipeId.toJson(),
      'name': name,
      'normalizedName': normalizedName,
      'quantity': quantity,
      'unit': unit,
      'aisle': aisle,
      if (notes != null) 'notes': notes,
    };
  }

  static RecipeIngredientInclude include() {
    return RecipeIngredientInclude._();
  }

  static RecipeIngredientIncludeList includeList({
    _isd.WhereExpressionBuilder<RecipeIngredientTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecipeIngredientTable>? orderBy,
    _isd.OrderByListBuilder<RecipeIngredientTable>? orderByList,
    RecipeIngredientInclude? include,
  }) {
    return RecipeIngredientIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RecipeIngredient.t),
      orderByList: orderByList?.call(RecipeIngredient.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RecipeIngredientImpl extends RecipeIngredient {
  _RecipeIngredientImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue recipeId,
    required String name,
    required String normalizedName,
    required double quantity,
    required String unit,
    required String aisle,
    String? notes,
  }) : super._(
         id: id,
         spaceId: spaceId,
         recipeId: recipeId,
         name: name,
         normalizedName: normalizedName,
         quantity: quantity,
         unit: unit,
         aisle: aisle,
         notes: notes,
       );

  /// Returns a shallow copy of this [RecipeIngredient]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RecipeIngredient copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? recipeId,
    String? name,
    String? normalizedName,
    double? quantity,
    String? unit,
    String? aisle,
    Object? notes = _Undefined,
  }) {
    return RecipeIngredient(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      recipeId: recipeId ?? this.recipeId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      aisle: aisle ?? this.aisle,
      notes: notes is String? ? notes : this.notes,
    );
  }
}

class RecipeIngredientUpdateTable
    extends _isd.UpdateTable<RecipeIngredientTable> {
  RecipeIngredientUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> recipeId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.recipeId,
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

  _isd.ColumnValue<String, String> notes(String? value) => _isd.ColumnValue(
    table.notes,
    value,
  );
}

class RecipeIngredientTable extends _isd.Table<_isc.UuidValue?> {
  RecipeIngredientTable({super.tableRelation})
    : super(tableName: 'recipe_ingredients') {
    updateTable = RecipeIngredientUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    recipeId = _isd.ColumnUuid(
      'recipeId',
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
    notes = _isd.ColumnString(
      'notes',
      this,
    );
  }

  late final RecipeIngredientUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  /// Parent recipe ID (deferred FK so out-of-order CRDT merges commit cleanly).
  late final _isd.ColumnUuid recipeId;

  /// Display name of the ingredient.
  late final _isd.ColumnString name;

  /// Lowercase trimmed canonical name used for pantry and grocery matching.
  late final _isd.ColumnString normalizedName;

  /// Baseline quantity for the parent recipe's baseServings.
  late final _isd.ColumnDouble quantity;

  /// Measurement unit: g, kg, ml, l, tsp, tbsp, cup, or pcs.
  late final _isd.ColumnString unit;

  /// Grocery aisle: Produce, Dairy, Pantry, Spices, Protein, Bakery, or Other.
  late final _isd.ColumnString aisle;

  /// Optional prep or substitution notes.
  late final _isd.ColumnString notes;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    recipeId,
    name,
    normalizedName,
    quantity,
    unit,
    aisle,
    notes,
  ];
}

class RecipeIngredientInclude extends _isd.IncludeObject {
  RecipeIngredientInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => RecipeIngredient.t;
}

class RecipeIngredientIncludeList extends _isd.IncludeList {
  RecipeIngredientIncludeList._({
    _isd.WhereExpressionBuilder<RecipeIngredientTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RecipeIngredient.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => RecipeIngredient.t;
}

class RecipeIngredientRepository {
  const RecipeIngredientRepository._();

  /// Returns a list of [RecipeIngredient]s matching the given query parameters.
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
  Future<List<RecipeIngredient>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecipeIngredientTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecipeIngredientTable>? orderBy,
    _isd.OrderByListBuilder<RecipeIngredientTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RecipeIngredient>(
      where: where?.call(RecipeIngredient.t),
      orderBy: orderBy?.call(RecipeIngredient.t),
      orderByList: orderByList?.call(RecipeIngredient.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RecipeIngredient]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RecipeIngredient.t`.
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
  _ida.Stream<List<RecipeIngredient>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecipeIngredientTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecipeIngredientTable>? orderBy,
    _isd.OrderByListBuilder<RecipeIngredientTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RecipeIngredient>(
      where: where?.call(RecipeIngredient.t),
      orderBy: orderBy?.call(RecipeIngredient.t),
      orderByList: orderByList?.call(RecipeIngredient.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RecipeIngredient] matching the given query parameters.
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
  Future<RecipeIngredient?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecipeIngredientTable>? where,
    int? offset,
    _isd.OrderByBuilder<RecipeIngredientTable>? orderBy,
    _isd.OrderByListBuilder<RecipeIngredientTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RecipeIngredient>(
      where: where?.call(RecipeIngredient.t),
      orderBy: orderBy?.call(RecipeIngredient.t),
      orderByList: orderByList?.call(RecipeIngredient.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RecipeIngredient] by its [id] or null if no such row exists.
  Future<RecipeIngredient?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RecipeIngredient>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RecipeIngredient]s in the list and returns the inserted rows.
  ///
  /// The returned [RecipeIngredient]s will have their `id` fields set.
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
  Future<List<RecipeIngredient>> insert(
    _isd.DatabaseSession session,
    List<RecipeIngredient> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RecipeIngredient>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RecipeIngredient] and returns the inserted row.
  ///
  /// The returned [RecipeIngredient] will have its `id` field set.
  Future<RecipeIngredient> insertRow(
    _isd.DatabaseSession session,
    RecipeIngredient row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<RecipeIngredient>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RecipeIngredient]s in the list and returns the resulting rows.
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
  /// The returned [RecipeIngredient]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RecipeIngredient>> upsert(
    _isd.DatabaseSession session,
    List<RecipeIngredient> rows, {
    required _isd.ColumnSelections<RecipeIngredientTable> conflictColumns,
    _isd.ColumnSelections<RecipeIngredientTable>? updateColumns,
    _isd.WhereExpressionBuilder<RecipeIngredientTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RecipeIngredient>(
      rows,
      conflictColumns: conflictColumns(RecipeIngredient.t),
      updateColumns: updateColumns?.call(RecipeIngredient.t),
      updateWhere: updateWhere?.call(RecipeIngredient.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RecipeIngredient] and returns the resulting row.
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
  /// The returned [RecipeIngredient] will have its `id` field set.
  Future<RecipeIngredient?> upsertRow(
    _isd.DatabaseSession session,
    RecipeIngredient row, {
    required _isd.ColumnSelections<RecipeIngredientTable> conflictColumns,
    _isd.ColumnSelections<RecipeIngredientTable>? updateColumns,
    _isd.WhereExpressionBuilder<RecipeIngredientTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RecipeIngredient>(
      row,
      conflictColumns: conflictColumns(RecipeIngredient.t),
      updateColumns: updateColumns?.call(RecipeIngredient.t),
      updateWhere: updateWhere?.call(RecipeIngredient.t),
      transaction: transaction,
    );
  }

  /// Updates all [RecipeIngredient]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RecipeIngredient>> update(
    _isd.DatabaseSession session,
    List<RecipeIngredient> rows, {
    _isd.ColumnSelections<RecipeIngredientTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RecipeIngredient>(
      rows,
      columns: columns?.call(RecipeIngredient.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RecipeIngredient]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RecipeIngredient> updateRow(
    _isd.DatabaseSession session,
    RecipeIngredient row, {
    _isd.ColumnSelections<RecipeIngredientTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<RecipeIngredient>(
      row,
      columns: columns?.call(RecipeIngredient.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RecipeIngredient] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RecipeIngredient?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<RecipeIngredientUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<RecipeIngredient>(
      id,
      columnValues: columnValues(RecipeIngredient.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RecipeIngredient]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RecipeIngredient>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<RecipeIngredientUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<RecipeIngredientTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<RecipeIngredientTable>? orderBy,
    _isd.OrderByListBuilder<RecipeIngredientTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RecipeIngredient>(
      columnValues: columnValues(RecipeIngredient.t.updateTable),
      where: where(RecipeIngredient.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RecipeIngredient.t),
      orderByList: orderByList?.call(RecipeIngredient.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RecipeIngredient]s in the list and returns the deleted rows.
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
  Future<List<RecipeIngredient>> delete(
    _isd.DatabaseSession session,
    List<RecipeIngredient> rows, {
    _isd.OrderByBuilder<RecipeIngredientTable>? orderBy,
    _isd.OrderByListBuilder<RecipeIngredientTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RecipeIngredient>(
      rows,
      orderBy: orderBy?.call(RecipeIngredient.t),
      orderByList: orderByList?.call(RecipeIngredient.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RecipeIngredient].
  Future<RecipeIngredient> deleteRow(
    _isd.DatabaseSession session,
    RecipeIngredient row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RecipeIngredient>(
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
  Future<List<RecipeIngredient>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<RecipeIngredientTable> where,
    _isd.OrderByBuilder<RecipeIngredientTable>? orderBy,
    _isd.OrderByListBuilder<RecipeIngredientTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RecipeIngredient>(
      where: where(RecipeIngredient.t),
      orderBy: orderBy?.call(RecipeIngredient.t),
      orderByList: orderByList?.call(RecipeIngredient.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<RecipeIngredientTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<RecipeIngredient>(
      where: where?.call(RecipeIngredient.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RecipeIngredient] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<RecipeIngredientTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RecipeIngredient>(
      where: where(RecipeIngredient.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
