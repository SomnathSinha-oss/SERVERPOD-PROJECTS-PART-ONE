/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:recall_pod_server/src/generated/deck.dart' as _ivdrlcer;
import 'package:recall_pod_server/src/generated/deck_summary.dart' as _ihbh2lzm;
import 'package:recall_pod_server/src/generated/flashcard.dart' as _inwdxfyr;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'deck.dart' as _ix4y9oll;
import 'deck_summary.dart' as _ipc3s77j;
import 'flashcard.dart' as _ivjgw864;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'recall_exception.dart' as _igzjvicp;
import 'review_log.dart' as _inq6p0sk;
import 'review_result.dart' as _ieeid785;
import 'study_analytics.dart' as _ihlwirhl;
import 'user_streak.dart' as _iwxvfy2q;
export 'deck.dart';
export 'deck_summary.dart';
export 'flashcard.dart';
export 'greetings/greeting.dart';
export 'recall_exception.dart';
export 'review_log.dart';
export 'review_result.dart';
export 'study_analytics.dart';
export 'user_streak.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ix4y9oll.Deck>,
          _is.getType<_ipc3s77j.DeckSummary>,
          _is.getType<_ivjgw864.Flashcard>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_igzjvicp.RecallException>,
          _is.getType<_inq6p0sk.ReviewLog>,
          _is.getType<_ieeid785.ReviewResult>,
          _is.getType<_ihlwirhl.StudyAnalytics>,
          _is.getType<_iwxvfy2q.UserStreak>,
          _is.getType<_ix4y9oll.Deck?>,
          _is.getType<_ipc3s77j.DeckSummary?>,
          _is.getType<_ivjgw864.Flashcard?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_igzjvicp.RecallException?>,
          _is.getType<_inq6p0sk.ReviewLog?>,
          _is.getType<_ieeid785.ReviewResult?>,
          _is.getType<_ihlwirhl.StudyAnalytics?>,
          _is.getType<_iwxvfy2q.UserStreak?>,
          _is.getType<Map<String, int>>,
          _is.getType<List<_ivdrlcer.Deck>>,
          _is.getType<List<_inwdxfyr.Flashcard>>,
          _is.getType<List<_ihbh2lzm.DeckSummary>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Deck',
          'DeckSummary',
          'Flashcard',
          'Greeting',
          'RecallException',
          'ReviewLog',
          'ReviewResult',
          'StudyAnalytics',
          'UserStreak',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'decks',
      dartName: 'Deck',
      schema: 'public',
      module: 'recall_pod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'flashcards',
      dartName: 'Flashcard',
      schema: 'public',
      module: 'recall_pod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'deckId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'front',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'back',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'easeFactor',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '2.5',
        ),
        _isp.ColumnDefinition(
          name: 'intervalDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'repetitions',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'nextReviewAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'flashcards_fk_0',
          columns: ['deckId'],
          referenceTable: 'decks',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'flashcard_deck_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'deckId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'flashcard_next_review_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'nextReviewAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'review_logs',
      dartName: 'ReviewLog',
      schema: 'public',
      module: 'recall_pod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'flashcardId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'quality',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reviewedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'review_logs_fk_0',
          columns: ['flashcardId'],
          referenceTable: 'flashcards',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'review_log_flashcard_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'flashcardId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'review_log_reviewed_at_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'reviewedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'user_streaks',
      dartName: 'UserStreak',
      schema: 'public',
      module: 'recall_pod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'currentStreak',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'longestStreak',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'lastStudyDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'totalReviews',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ix4y9oll.Deck) {
      return _ix4y9oll.Deck.fromJson(data) as T;
    }
    if (t == _ipc3s77j.DeckSummary) {
      return _ipc3s77j.DeckSummary.fromJson(data) as T;
    }
    if (t == _ivjgw864.Flashcard) {
      return _ivjgw864.Flashcard.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _igzjvicp.RecallException) {
      return _igzjvicp.RecallException.fromJson(data) as T;
    }
    if (t == _inq6p0sk.ReviewLog) {
      return _inq6p0sk.ReviewLog.fromJson(data) as T;
    }
    if (t == _ieeid785.ReviewResult) {
      return _ieeid785.ReviewResult.fromJson(data) as T;
    }
    if (t == _ihlwirhl.StudyAnalytics) {
      return _ihlwirhl.StudyAnalytics.fromJson(data) as T;
    }
    if (t == _iwxvfy2q.UserStreak) {
      return _iwxvfy2q.UserStreak.fromJson(data) as T;
    }
    if (t == _is.getType<_ix4y9oll.Deck?>()) {
      return (data != null ? _ix4y9oll.Deck.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ipc3s77j.DeckSummary?>()) {
      return (data != null ? _ipc3s77j.DeckSummary.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ivjgw864.Flashcard?>()) {
      return (data != null ? _ivjgw864.Flashcard.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igzjvicp.RecallException?>()) {
      return (data != null ? _igzjvicp.RecallException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_inq6p0sk.ReviewLog?>()) {
      return (data != null ? _inq6p0sk.ReviewLog.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ieeid785.ReviewResult?>()) {
      return (data != null ? _ieeid785.ReviewResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihlwirhl.StudyAnalytics?>()) {
      return (data != null ? _ihlwirhl.StudyAnalytics.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iwxvfy2q.UserStreak?>()) {
      return (data != null ? _iwxvfy2q.UserStreak.fromJson(data) : null) as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    if (t == List<_ivdrlcer.Deck>) {
      return (data as List).map((e) => deserialize<_ivdrlcer.Deck>(e)).toList()
          as T;
    }
    if (t == List<_inwdxfyr.Flashcard>) {
      return (data as List)
              .map((e) => deserialize<_inwdxfyr.Flashcard>(e))
              .toList()
          as T;
    }
    if (t == List<_ihbh2lzm.DeckSummary>) {
      return (data as List)
              .map((e) => deserialize<_ihbh2lzm.DeckSummary>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ix4y9oll.Deck => 'Deck',
      _ipc3s77j.DeckSummary => 'DeckSummary',
      _ivjgw864.Flashcard => 'Flashcard',
      _izw8z7ou.Greeting => 'Greeting',
      _igzjvicp.RecallException => 'RecallException',
      _inq6p0sk.ReviewLog => 'ReviewLog',
      _ieeid785.ReviewResult => 'ReviewResult',
      _ihlwirhl.StudyAnalytics => 'StudyAnalytics',
      _iwxvfy2q.UserStreak => 'UserStreak',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('recall_pod.', '');
    }

    switch (data) {
      case _ix4y9oll.Deck():
        return 'Deck';
      case _ipc3s77j.DeckSummary():
        return 'DeckSummary';
      case _ivjgw864.Flashcard():
        return 'Flashcard';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _igzjvicp.RecallException():
        return 'RecallException';
      case _inq6p0sk.ReviewLog():
        return 'ReviewLog';
      case _ieeid785.ReviewResult():
        return 'ReviewResult';
      case _ihlwirhl.StudyAnalytics():
        return 'StudyAnalytics';
      case _iwxvfy2q.UserStreak():
        return 'UserStreak';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Deck') {
      return deserialize<_ix4y9oll.Deck>(data['data']);
    }
    if (dataClassName == 'DeckSummary') {
      return deserialize<_ipc3s77j.DeckSummary>(data['data']);
    }
    if (dataClassName == 'Flashcard') {
      return deserialize<_ivjgw864.Flashcard>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'RecallException') {
      return deserialize<_igzjvicp.RecallException>(data['data']);
    }
    if (dataClassName == 'ReviewLog') {
      return deserialize<_inq6p0sk.ReviewLog>(data['data']);
    }
    if (dataClassName == 'ReviewResult') {
      return deserialize<_ieeid785.ReviewResult>(data['data']);
    }
    if (dataClassName == 'StudyAnalytics') {
      return deserialize<_ihlwirhl.StudyAnalytics>(data['data']);
    }
    if (dataClassName == 'UserStreak') {
      return deserialize<_iwxvfy2q.UserStreak>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('recall_pod', this);
    _iacs.Protocol().registerHostProtocol('recall_pod', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ix4y9oll.Deck:
        return _ix4y9oll.Deck.t;
      case _ivjgw864.Flashcard:
        return _ivjgw864.Flashcard.t;
      case _inq6p0sk.ReviewLog:
        return _inq6p0sk.ReviewLog.t;
      case _iwxvfy2q.UserStreak:
        return _iwxvfy2q.UserStreak.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'recall_pod';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
