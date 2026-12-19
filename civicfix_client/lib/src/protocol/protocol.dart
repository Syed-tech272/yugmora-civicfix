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
import 'package:civicfix_client/src/protocol/complaint.dart' as _ira1suih;
import 'package:civicfix_client/src/protocol/security_event.dart' as _i4qhx588;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'complaint.dart' as _icywt77n;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'security_event.dart' as _icajbv2v;
import 'submit_error.dart' as _in35jsfi;
export 'complaint.dart';
export 'greetings/greeting.dart';
export 'security_event.dart';
export 'submit_error.dart';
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
          _isc.getType<_icywt77n.Complaint>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_icajbv2v.SecurityEvent>,
          _isc.getType<_in35jsfi.SubmitError>,
          _isc.getType<_icywt77n.Complaint?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_icajbv2v.SecurityEvent?>,
          _isc.getType<_in35jsfi.SubmitError?>,
          _isc.getType<List<_ira1suih.Complaint>>,
          _isc.getType<List<_i4qhx588.SecurityEvent>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Complaint',
          'Greeting',
          'SecurityEvent',
          'SubmitError',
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

    if (t == _icywt77n.Complaint) {
      return _icywt77n.Complaint.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _icajbv2v.SecurityEvent) {
      return _icajbv2v.SecurityEvent.fromJson(data) as T;
    }
    if (t == _in35jsfi.SubmitError) {
      return _in35jsfi.SubmitError.fromJson(data) as T;
    }
    if (t == _isc.getType<_icywt77n.Complaint?>()) {
      return (data != null ? _icywt77n.Complaint.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icajbv2v.SecurityEvent?>()) {
      return (data != null ? _icajbv2v.SecurityEvent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_in35jsfi.SubmitError?>()) {
      return (data != null ? _in35jsfi.SubmitError.fromJson(data) : null) as T;
    }
    if (t == List<_ira1suih.Complaint>) {
      return (data as List)
              .map((e) => deserialize<_ira1suih.Complaint>(e))
              .toList()
          as T;
    }
    if (t == List<_i4qhx588.SecurityEvent>) {
      return (data as List)
              .map((e) => deserialize<_i4qhx588.SecurityEvent>(e))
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
      _icywt77n.Complaint => 'Complaint',
      _izw8z7ou.Greeting => 'Greeting',
      _icajbv2v.SecurityEvent => 'SecurityEvent',
      _in35jsfi.SubmitError => 'SubmitError',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('civicfix.', '');
    }

    switch (data) {
      case _icywt77n.Complaint():
        return 'Complaint';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _icajbv2v.SecurityEvent():
        return 'SecurityEvent';
      case _in35jsfi.SubmitError():
        return 'SubmitError';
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
    if (dataClassName == 'Complaint') {
      return deserialize<_icywt77n.Complaint>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'SecurityEvent') {
      return deserialize<_icajbv2v.SecurityEvent>(data['data']);
    }
    if (dataClassName == 'SubmitError') {
      return deserialize<_in35jsfi.SubmitError>(data['data']);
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
    _iaic.Protocol().registerHostProtocol('civicfix', this);
    _iacc.Protocol().registerHostProtocol('civicfix', this);
  }

  @override
  String getModuleName() => 'civicfix';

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
