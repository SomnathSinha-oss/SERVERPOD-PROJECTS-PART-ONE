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

abstract class Habit
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  Habit._({
    this.id,
    this.spaceId,
    required this.title,
    this.description,
    required this.category,
    String? colorHex,
    this.iconName,
    required this.scheduleType,
    int? targetPerPeriod,
    this.targetWeekdays,
    int? freezeAllowancePerMonth,
    bool? isArchived,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : colorHex = colorHex ?? '#00FF66',
       targetPerPeriod = targetPerPeriod ?? 1,
       freezeAllowancePerMonth = freezeAllowancePerMonth ?? 2,
       isArchived = isArchived ?? false,
       sortOrder = sortOrder ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Habit({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    String? description,
    required String category,
    String? colorHex,
    String? iconName,
    required String scheduleType,
    int? targetPerPeriod,
    String? targetWeekdays,
    int? freezeAllowancePerMonth,
    bool? isArchived,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _HabitImpl;

  factory Habit.fromJson(Map<String, dynamic> jsonSerialization) {
    return Habit(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String?,
      category: jsonSerialization['category'] as String,
      colorHex: jsonSerialization['colorHex'] as String?,
      iconName: jsonSerialization['iconName'] as String?,
      scheduleType: jsonSerialization['scheduleType'] as String,
      targetPerPeriod: jsonSerialization['targetPerPeriod'] as int?,
      targetWeekdays: jsonSerialization['targetWeekdays'] as String?,
      freezeAllowancePerMonth:
          jsonSerialization['freezeAllowancePerMonth'] as int?,
      isArchived: jsonSerialization['isArchived'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isArchived']),
      sortOrder: jsonSerialization['sortOrder'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = HabitTable();

  static const db = HabitRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  String title;

  String? description;

  String category;

  String colorHex;

  String? iconName;

  String scheduleType;

  int targetPerPeriod;

  String? targetWeekdays;

  int freezeAllowancePerMonth;

  bool isArchived;

  int sortOrder;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [Habit]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Habit copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    String? title,
    String? description,
    String? category,
    String? colorHex,
    String? iconName,
    String? scheduleType,
    int? targetPerPeriod,
    String? targetWeekdays,
    int? freezeAllowancePerMonth,
    bool? isArchived,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Habit',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      if (description != null) 'description': description,
      'category': category,
      'colorHex': colorHex,
      if (iconName != null) 'iconName': iconName,
      'scheduleType': scheduleType,
      'targetPerPeriod': targetPerPeriod,
      if (targetWeekdays != null) 'targetWeekdays': targetWeekdays,
      'freezeAllowancePerMonth': freezeAllowancePerMonth,
      'isArchived': isArchived,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Habit',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'title': title,
      if (description != null) 'description': description,
      'category': category,
      'colorHex': colorHex,
      if (iconName != null) 'iconName': iconName,
      'scheduleType': scheduleType,
      'targetPerPeriod': targetPerPeriod,
      if (targetWeekdays != null) 'targetWeekdays': targetWeekdays,
      'freezeAllowancePerMonth': freezeAllowancePerMonth,
      'isArchived': isArchived,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static HabitInclude include() {
    return HabitInclude._();
  }

  static HabitIncludeList includeList({
    _isd.WhereExpressionBuilder<HabitTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitTable>? orderBy,
    _isd.OrderByListBuilder<HabitTable>? orderByList,
    HabitInclude? include,
  }) {
    return HabitIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Habit.t),
      orderByList: orderByList?.call(Habit.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HabitImpl extends Habit {
  _HabitImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required String title,
    String? description,
    required String category,
    String? colorHex,
    String? iconName,
    required String scheduleType,
    int? targetPerPeriod,
    String? targetWeekdays,
    int? freezeAllowancePerMonth,
    bool? isArchived,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         spaceId: spaceId,
         title: title,
         description: description,
         category: category,
         colorHex: colorHex,
         iconName: iconName,
         scheduleType: scheduleType,
         targetPerPeriod: targetPerPeriod,
         targetWeekdays: targetWeekdays,
         freezeAllowancePerMonth: freezeAllowancePerMonth,
         isArchived: isArchived,
         sortOrder: sortOrder,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Habit]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Habit copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    String? title,
    Object? description = _Undefined,
    String? category,
    String? colorHex,
    Object? iconName = _Undefined,
    String? scheduleType,
    int? targetPerPeriod,
    Object? targetWeekdays = _Undefined,
    int? freezeAllowancePerMonth,
    bool? isArchived,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Habit(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      title: title ?? this.title,
      description: description is String? ? description : this.description,
      category: category ?? this.category,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName is String? ? iconName : this.iconName,
      scheduleType: scheduleType ?? this.scheduleType,
      targetPerPeriod: targetPerPeriod ?? this.targetPerPeriod,
      targetWeekdays: targetWeekdays is String?
          ? targetWeekdays
          : this.targetWeekdays,
      freezeAllowancePerMonth:
          freezeAllowancePerMonth ?? this.freezeAllowancePerMonth,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class HabitUpdateTable extends _isd.UpdateTable<HabitTable> {
  HabitUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<String, String> title(String value) => _isd.ColumnValue(
    table.title,
    value,
  );

  _isd.ColumnValue<String, String> description(String? value) =>
      _isd.ColumnValue(
        table.description,
        value,
      );

  _isd.ColumnValue<String, String> category(String value) => _isd.ColumnValue(
    table.category,
    value,
  );

  _isd.ColumnValue<String, String> colorHex(String value) => _isd.ColumnValue(
    table.colorHex,
    value,
  );

  _isd.ColumnValue<String, String> iconName(String? value) => _isd.ColumnValue(
    table.iconName,
    value,
  );

  _isd.ColumnValue<String, String> scheduleType(String value) =>
      _isd.ColumnValue(
        table.scheduleType,
        value,
      );

  _isd.ColumnValue<int, int> targetPerPeriod(int value) => _isd.ColumnValue(
    table.targetPerPeriod,
    value,
  );

  _isd.ColumnValue<String, String> targetWeekdays(String? value) =>
      _isd.ColumnValue(
        table.targetWeekdays,
        value,
      );

  _isd.ColumnValue<int, int> freezeAllowancePerMonth(int value) =>
      _isd.ColumnValue(
        table.freezeAllowancePerMonth,
        value,
      );

  _isd.ColumnValue<bool, bool> isArchived(bool value) => _isd.ColumnValue(
    table.isArchived,
    value,
  );

  _isd.ColumnValue<int, int> sortOrder(int value) => _isd.ColumnValue(
    table.sortOrder,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _isd.ColumnValue(
        table.createdAt,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class HabitTable extends _isd.Table<_isc.UuidValue?> {
  HabitTable({super.tableRelation}) : super(tableName: 'habits') {
    updateTable = HabitUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    title = _isd.ColumnString(
      'title',
      this,
    );
    description = _isd.ColumnString(
      'description',
      this,
    );
    category = _isd.ColumnString(
      'category',
      this,
    );
    colorHex = _isd.ColumnString(
      'colorHex',
      this,
      hasDefault: true,
    );
    iconName = _isd.ColumnString(
      'iconName',
      this,
    );
    scheduleType = _isd.ColumnString(
      'scheduleType',
      this,
    );
    targetPerPeriod = _isd.ColumnInt(
      'targetPerPeriod',
      this,
      hasDefault: true,
    );
    targetWeekdays = _isd.ColumnString(
      'targetWeekdays',
      this,
    );
    freezeAllowancePerMonth = _isd.ColumnInt(
      'freezeAllowancePerMonth',
      this,
      hasDefault: true,
    );
    isArchived = _isd.ColumnBool(
      'isArchived',
      this,
      hasDefault: true,
    );
    sortOrder = _isd.ColumnInt(
      'sortOrder',
      this,
      hasDefault: true,
    );
    createdAt = _isd.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final HabitUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnString title;

  late final _isd.ColumnString description;

  late final _isd.ColumnString category;

  late final _isd.ColumnString colorHex;

  late final _isd.ColumnString iconName;

  late final _isd.ColumnString scheduleType;

  late final _isd.ColumnInt targetPerPeriod;

  late final _isd.ColumnString targetWeekdays;

  late final _isd.ColumnInt freezeAllowancePerMonth;

  late final _isd.ColumnBool isArchived;

  late final _isd.ColumnInt sortOrder;

  late final _isd.ColumnDateTime createdAt;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    title,
    description,
    category,
    colorHex,
    iconName,
    scheduleType,
    targetPerPeriod,
    targetWeekdays,
    freezeAllowancePerMonth,
    isArchived,
    sortOrder,
    createdAt,
    updatedAt,
  ];
}

class HabitInclude extends _isd.IncludeObject {
  HabitInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Habit.t;
}

class HabitIncludeList extends _isd.IncludeList {
  HabitIncludeList._({
    _isd.WhereExpressionBuilder<HabitTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Habit.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => Habit.t;
}

class HabitRepository {
  const HabitRepository._();

  /// Returns a list of [Habit]s matching the given query parameters.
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
  Future<List<Habit>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitTable>? orderBy,
    _isd.OrderByListBuilder<HabitTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Habit>(
      where: where?.call(Habit.t),
      orderBy: orderBy?.call(Habit.t),
      orderByList: orderByList?.call(Habit.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Habit]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Habit.t`.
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
  _ida.Stream<List<Habit>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitTable>? orderBy,
    _isd.OrderByListBuilder<HabitTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Habit>(
      where: where?.call(Habit.t),
      orderBy: orderBy?.call(Habit.t),
      orderByList: orderByList?.call(Habit.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Habit] matching the given query parameters.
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
  Future<Habit?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitTable>? where,
    int? offset,
    _isd.OrderByBuilder<HabitTable>? orderBy,
    _isd.OrderByListBuilder<HabitTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Habit>(
      where: where?.call(Habit.t),
      orderBy: orderBy?.call(Habit.t),
      orderByList: orderByList?.call(Habit.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Habit] by its [id] or null if no such row exists.
  Future<Habit?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Habit>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Habit]s in the list and returns the inserted rows.
  ///
  /// The returned [Habit]s will have their `id` fields set.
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
  Future<List<Habit>> insert(
    _isd.DatabaseSession session,
    List<Habit> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Habit>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Habit] and returns the inserted row.
  ///
  /// The returned [Habit] will have its `id` field set.
  Future<Habit> insertRow(
    _isd.DatabaseSession session,
    Habit row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<Habit>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Habit]s in the list and returns the resulting rows.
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
  /// The returned [Habit]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Habit>> upsert(
    _isd.DatabaseSession session,
    List<Habit> rows, {
    required _isd.ColumnSelections<HabitTable> conflictColumns,
    _isd.ColumnSelections<HabitTable>? updateColumns,
    _isd.WhereExpressionBuilder<HabitTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Habit>(
      rows,
      conflictColumns: conflictColumns(Habit.t),
      updateColumns: updateColumns?.call(Habit.t),
      updateWhere: updateWhere?.call(Habit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Habit] and returns the resulting row.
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
  /// The returned [Habit] will have its `id` field set.
  Future<Habit?> upsertRow(
    _isd.DatabaseSession session,
    Habit row, {
    required _isd.ColumnSelections<HabitTable> conflictColumns,
    _isd.ColumnSelections<HabitTable>? updateColumns,
    _isd.WhereExpressionBuilder<HabitTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Habit>(
      row,
      conflictColumns: conflictColumns(Habit.t),
      updateColumns: updateColumns?.call(Habit.t),
      updateWhere: updateWhere?.call(Habit.t),
      transaction: transaction,
    );
  }

  /// Updates all [Habit]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Habit>> update(
    _isd.DatabaseSession session,
    List<Habit> rows, {
    _isd.ColumnSelections<HabitTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Habit>(
      rows,
      columns: columns?.call(Habit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Habit]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Habit> updateRow(
    _isd.DatabaseSession session,
    Habit row, {
    _isd.ColumnSelections<HabitTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<Habit>(
      row,
      columns: columns?.call(Habit.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Habit] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Habit?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<HabitUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<Habit>(
      id,
      columnValues: columnValues(Habit.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Habit]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Habit>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<HabitUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<HabitTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<HabitTable>? orderBy,
    _isd.OrderByListBuilder<HabitTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Habit>(
      columnValues: columnValues(Habit.t.updateTable),
      where: where(Habit.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Habit.t),
      orderByList: orderByList?.call(Habit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Habit]s in the list and returns the deleted rows.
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
  Future<List<Habit>> delete(
    _isd.DatabaseSession session,
    List<Habit> rows, {
    _isd.OrderByBuilder<HabitTable>? orderBy,
    _isd.OrderByListBuilder<HabitTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Habit>(
      rows,
      orderBy: orderBy?.call(Habit.t),
      orderByList: orderByList?.call(Habit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Habit].
  Future<Habit> deleteRow(
    _isd.DatabaseSession session,
    Habit row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Habit>(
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
  Future<List<Habit>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<HabitTable> where,
    _isd.OrderByBuilder<HabitTable>? orderBy,
    _isd.OrderByListBuilder<HabitTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Habit>(
      where: where(Habit.t),
      orderBy: orderBy?.call(Habit.t),
      orderByList: orderByList?.call(Habit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<HabitTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<Habit>(
      where: where?.call(Habit.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Habit] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<HabitTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Habit>(
      where: where(Habit.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
