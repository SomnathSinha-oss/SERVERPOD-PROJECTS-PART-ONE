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
import 'package:recall_pod_client/src/protocol/deck.dart' as _iejasf1y;
import 'package:recall_pod_client/src/protocol/deck_summary.dart' as _isazdvdu;
import 'package:recall_pod_client/src/protocol/flashcard.dart' as _inv9y7gp;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ix4y9oll.Deck>,
          _isc.getType<_ipc3s77j.DeckSummary>,
          _isc.getType<_ivjgw864.Flashcard>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_igzjvicp.RecallException>,
          _isc.getType<_inq6p0sk.ReviewLog>,
          _isc.getType<_ieeid785.ReviewResult>,
          _isc.getType<_ihlwirhl.StudyAnalytics>,
          _isc.getType<_iwxvfy2q.UserStreak>,
          _isc.getType<_ix4y9oll.Deck?>,
          _isc.getType<_ipc3s77j.DeckSummary?>,
          _isc.getType<_ivjgw864.Flashcard?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_igzjvicp.RecallException?>,
          _isc.getType<_inq6p0sk.ReviewLog?>,
          _isc.getType<_ieeid785.ReviewResult?>,
          _isc.getType<_ihlwirhl.StudyAnalytics?>,
          _isc.getType<_iwxvfy2q.UserStreak?>,
          _isc.getType<Map<String, int>>,
          _isc.getType<List<_iejasf1y.Deck>>,
          _isc.getType<List<_inv9y7gp.Flashcard>>,
          _isc.getType<List<_isazdvdu.DeckSummary>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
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

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_ix4y9oll.Deck?>()) {
      return (data != null ? _ix4y9oll.Deck.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ipc3s77j.DeckSummary?>()) {
      return (data != null ? _ipc3s77j.DeckSummary.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ivjgw864.Flashcard?>()) {
      return (data != null ? _ivjgw864.Flashcard.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igzjvicp.RecallException?>()) {
      return (data != null ? _igzjvicp.RecallException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_inq6p0sk.ReviewLog?>()) {
      return (data != null ? _inq6p0sk.ReviewLog.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ieeid785.ReviewResult?>()) {
      return (data != null ? _ieeid785.ReviewResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihlwirhl.StudyAnalytics?>()) {
      return (data != null ? _ihlwirhl.StudyAnalytics.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iwxvfy2q.UserStreak?>()) {
      return (data != null ? _iwxvfy2q.UserStreak.fromJson(data) : null) as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    if (t == List<_iejasf1y.Deck>) {
      return (data as List).map((e) => deserialize<_iejasf1y.Deck>(e)).toList()
          as T;
    }
    if (t == List<_inv9y7gp.Flashcard>) {
      return (data as List)
              .map((e) => deserialize<_inv9y7gp.Flashcard>(e))
              .toList()
          as T;
    }
    if (t == List<_isazdvdu.DeckSummary>) {
      return (data as List)
              .map((e) => deserialize<_isazdvdu.DeckSummary>(e))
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
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('recall_pod', this);
    _iacc.Protocol().registerHostProtocol('recall_pod', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
