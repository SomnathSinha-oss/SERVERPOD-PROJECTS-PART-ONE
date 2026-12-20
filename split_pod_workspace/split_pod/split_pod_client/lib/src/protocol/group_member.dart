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

/// A member belonging to an expense group.
abstract class GroupMember
    implements _isd.TableRow<_isc.UuidValue?>, _isc.ProtocolSerialization {
  GroupMember._({
    this.id,
    this.spaceId,
    required this.groupId,
    required this.displayName,
    this.email,
    this.avatarColorHex,
  });

  factory GroupMember({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue groupId,
    required String displayName,
    String? email,
    String? avatarColorHex,
  }) = _GroupMemberImpl;

  factory GroupMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return GroupMember(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      spaceId: jsonSerialization['spaceId'] as int?,
      groupId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['groupId'],
      ),
      displayName: jsonSerialization['displayName'] as String,
      email: jsonSerialization['email'] as String?,
      avatarColorHex: jsonSerialization['avatarColorHex'] as String?,
    );
  }

  static final t = GroupMemberTable();

  static const db = GroupMemberRepository._();

  @override
  _isc.UuidValue? id;

  /// The space owning this row. Maintained by the sync engine.
  int? spaceId;

  _isc.UuidValue groupId;

  String displayName;

  String? email;

  String? avatarColorHex;

  @override
  _isd.Table<_isc.UuidValue?> get table => t;

  /// Returns a shallow copy of this [GroupMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  GroupMember copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    int? spaceId,
    _isc.UuidValue? groupId,
    String? displayName,
    String? email,
    String? avatarColorHex,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GroupMember',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'groupId': groupId.toJson(),
      'displayName': displayName,
      if (email != null) 'email': email,
      if (avatarColorHex != null) 'avatarColorHex': avatarColorHex,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GroupMember',
      if (id != null) 'id': id?.toJson(),
      if (spaceId != null) 'spaceId': spaceId,
      'groupId': groupId.toJson(),
      'displayName': displayName,
      if (email != null) 'email': email,
      if (avatarColorHex != null) 'avatarColorHex': avatarColorHex,
    };
  }

  static GroupMemberInclude include() {
    return GroupMemberInclude._();
  }

  static GroupMemberIncludeList includeList({
    _isd.WhereExpressionBuilder<GroupMemberTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<GroupMemberTable>? orderBy,
    _isd.OrderByListBuilder<GroupMemberTable>? orderByList,
    GroupMemberInclude? include,
  }) {
    return GroupMemberIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GroupMember.t),
      orderByList: orderByList?.call(GroupMember.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GroupMemberImpl extends GroupMember {
  _GroupMemberImpl({
    _isc.UuidValue? id,
    int? spaceId,
    required _isc.UuidValue groupId,
    required String displayName,
    String? email,
    String? avatarColorHex,
  }) : super._(
         id: id,
         spaceId: spaceId,
         groupId: groupId,
         displayName: displayName,
         email: email,
         avatarColorHex: avatarColorHex,
       );

  /// Returns a shallow copy of this [GroupMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  GroupMember copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    Object? spaceId = _Undefined,
    _isc.UuidValue? groupId,
    String? displayName,
    Object? email = _Undefined,
    Object? avatarColorHex = _Undefined,
  }) {
    return GroupMember(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      spaceId: spaceId is int? ? spaceId : this.spaceId,
      groupId: groupId ?? this.groupId,
      displayName: displayName ?? this.displayName,
      email: email is String? ? email : this.email,
      avatarColorHex: avatarColorHex is String?
          ? avatarColorHex
          : this.avatarColorHex,
    );
  }
}

class GroupMemberUpdateTable extends _isd.UpdateTable<GroupMemberTable> {
  GroupMemberUpdateTable(super.table);

  _isd.ColumnValue<int, int> spaceId(int? value) => _isd.ColumnValue(
    table.spaceId,
    value,
  );

  _isd.ColumnValue<_isc.UuidValue, _isc.UuidValue> groupId(
    _isc.UuidValue value,
  ) => _isd.ColumnValue(
    table.groupId,
    value,
  );

  _isd.ColumnValue<String, String> displayName(String value) =>
      _isd.ColumnValue(
        table.displayName,
        value,
      );

  _isd.ColumnValue<String, String> email(String? value) => _isd.ColumnValue(
    table.email,
    value,
  );

  _isd.ColumnValue<String, String> avatarColorHex(String? value) =>
      _isd.ColumnValue(
        table.avatarColorHex,
        value,
      );
}

class GroupMemberTable extends _isd.Table<_isc.UuidValue?> {
  GroupMemberTable({super.tableRelation}) : super(tableName: 'group_members') {
    updateTable = GroupMemberUpdateTable(this);
    spaceId = _isd.ColumnInt(
      'spaceId',
      this,
    );
    groupId = _isd.ColumnUuid(
      'groupId',
      this,
    );
    displayName = _isd.ColumnString(
      'displayName',
      this,
    );
    email = _isd.ColumnString(
      'email',
      this,
    );
    avatarColorHex = _isd.ColumnString(
      'avatarColorHex',
      this,
    );
  }

  late final GroupMemberUpdateTable updateTable;

  /// The space owning this row. Maintained by the sync engine.
  late final _isd.ColumnInt spaceId;

  late final _isd.ColumnUuid groupId;

  late final _isd.ColumnString displayName;

  late final _isd.ColumnString email;

  late final _isd.ColumnString avatarColorHex;

  @override
  List<_isd.Column> get columns => [
    id,
    spaceId,
    groupId,
    displayName,
    email,
    avatarColorHex,
  ];
}

class GroupMemberInclude extends _isd.IncludeObject {
  GroupMemberInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<_isc.UuidValue?> get table => GroupMember.t;
}

class GroupMemberIncludeList extends _isd.IncludeList {
  GroupMemberIncludeList._({
    _isd.WhereExpressionBuilder<GroupMemberTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GroupMember.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<_isc.UuidValue?> get table => GroupMember.t;
}

class GroupMemberRepository {
  const GroupMemberRepository._();

  /// Returns a list of [GroupMember]s matching the given query parameters.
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
  Future<List<GroupMember>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<GroupMemberTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<GroupMemberTable>? orderBy,
    _isd.OrderByListBuilder<GroupMemberTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GroupMember>(
      where: where?.call(GroupMember.t),
      orderBy: orderBy?.call(GroupMember.t),
      orderByList: orderByList?.call(GroupMember.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [GroupMember]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `GroupMember.t`.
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
  _ida.Stream<List<GroupMember>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<GroupMemberTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<GroupMemberTable>? orderBy,
    _isd.OrderByListBuilder<GroupMemberTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<GroupMember>(
      where: where?.call(GroupMember.t),
      orderBy: orderBy?.call(GroupMember.t),
      orderByList: orderByList?.call(GroupMember.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [GroupMember] matching the given query parameters.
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
  Future<GroupMember?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<GroupMemberTable>? where,
    int? offset,
    _isd.OrderByBuilder<GroupMemberTable>? orderBy,
    _isd.OrderByListBuilder<GroupMemberTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GroupMember>(
      where: where?.call(GroupMember.t),
      orderBy: orderBy?.call(GroupMember.t),
      orderByList: orderByList?.call(GroupMember.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GroupMember] by its [id] or null if no such row exists.
  Future<GroupMember?> findById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GroupMember>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GroupMember]s in the list and returns the inserted rows.
  ///
  /// The returned [GroupMember]s will have their `id` fields set.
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
  Future<List<GroupMember>> insert(
    _isd.DatabaseSession session,
    List<GroupMember> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<GroupMember>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [GroupMember] and returns the inserted row.
  ///
  /// The returned [GroupMember] will have its `id` field set.
  Future<GroupMember> insertRow(
    _isd.DatabaseSession session,
    GroupMember row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<GroupMember>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [GroupMember]s in the list and returns the resulting rows.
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
  /// The returned [GroupMember]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupMember>> upsert(
    _isd.DatabaseSession session,
    List<GroupMember> rows, {
    required _isd.ColumnSelections<GroupMemberTable> conflictColumns,
    _isd.ColumnSelections<GroupMemberTable>? updateColumns,
    _isd.WhereExpressionBuilder<GroupMemberTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<GroupMember>(
      rows,
      conflictColumns: conflictColumns(GroupMember.t),
      updateColumns: updateColumns?.call(GroupMember.t),
      updateWhere: updateWhere?.call(GroupMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [GroupMember] and returns the resulting row.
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
  /// The returned [GroupMember] will have its `id` field set.
  Future<GroupMember?> upsertRow(
    _isd.DatabaseSession session,
    GroupMember row, {
    required _isd.ColumnSelections<GroupMemberTable> conflictColumns,
    _isd.ColumnSelections<GroupMemberTable>? updateColumns,
    _isd.WhereExpressionBuilder<GroupMemberTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<GroupMember>(
      row,
      conflictColumns: conflictColumns(GroupMember.t),
      updateColumns: updateColumns?.call(GroupMember.t),
      updateWhere: updateWhere?.call(GroupMember.t),
      transaction: transaction,
    );
  }

  /// Updates all [GroupMember]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupMember>> update(
    _isd.DatabaseSession session,
    List<GroupMember> rows, {
    _isd.ColumnSelections<GroupMemberTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<GroupMember>(
      rows,
      columns: columns?.call(GroupMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [GroupMember]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GroupMember> updateRow(
    _isd.DatabaseSession session,
    GroupMember row, {
    _isd.ColumnSelections<GroupMemberTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<GroupMember>(
      row,
      columns: columns?.call(GroupMember.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GroupMember] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GroupMember?> updateById(
    _isd.DatabaseSession session,
    _isc.UuidValue id, {
    required _isd.ColumnValueListBuilder<GroupMemberUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<GroupMember>(
      id,
      columnValues: columnValues(GroupMember.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GroupMember]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GroupMember>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<GroupMemberUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<GroupMemberTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<GroupMemberTable>? orderBy,
    _isd.OrderByListBuilder<GroupMemberTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<GroupMember>(
      columnValues: columnValues(GroupMember.t.updateTable),
      where: where(GroupMember.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GroupMember.t),
      orderByList: orderByList?.call(GroupMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [GroupMember]s in the list and returns the deleted rows.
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
  Future<List<GroupMember>> delete(
    _isd.DatabaseSession session,
    List<GroupMember> rows, {
    _isd.OrderByBuilder<GroupMemberTable>? orderBy,
    _isd.OrderByListBuilder<GroupMemberTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<GroupMember>(
      rows,
      orderBy: orderBy?.call(GroupMember.t),
      orderByList: orderByList?.call(GroupMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [GroupMember].
  Future<GroupMember> deleteRow(
    _isd.DatabaseSession session,
    GroupMember row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GroupMember>(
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
  Future<List<GroupMember>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<GroupMemberTable> where,
    _isd.OrderByBuilder<GroupMemberTable>? orderBy,
    _isd.OrderByListBuilder<GroupMemberTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<GroupMember>(
      where: where(GroupMember.t),
      orderBy: orderBy?.call(GroupMember.t),
      orderByList: orderByList?.call(GroupMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<GroupMemberTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<GroupMember>(
      where: where?.call(GroupMember.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GroupMember] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<GroupMemberTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GroupMember>(
      where: where(GroupMember.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
