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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A blocked (or flagged) intrusion attempt, shown live on the staff
/// "Security Wall". Not a database table — the server keeps the recent ones
/// in memory and serves them to the dashboard.
abstract class SecurityEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SecurityEvent._({
    required this.reason,
    required this.message,
    required this.ip,
    required this.blocked,
    required this.createdAt,
  });

  factory SecurityEvent({
    required String reason,
    required String message,
    required String ip,
    required bool blocked,
    required DateTime createdAt,
  }) = _SecurityEventImpl;

  factory SecurityEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return SecurityEvent(
      reason: jsonSerialization['reason'] as String,
      message: jsonSerialization['message'] as String,
      ip: jsonSerialization['ip'] as String,
      blocked: _isc.BoolJsonExtension.fromJson(jsonSerialization['blocked']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  String reason;

  String message;

  String ip;

  bool blocked;

  DateTime createdAt;

  /// Returns a shallow copy of this [SecurityEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SecurityEvent copyWith({
    String? reason,
    String? message,
    String? ip,
    bool? blocked,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SecurityEvent',
      'reason': reason,
      'message': message,
      'ip': ip,
      'blocked': blocked,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SecurityEvent',
      'reason': reason,
      'message': message,
      'ip': ip,
      'blocked': blocked,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SecurityEventImpl extends SecurityEvent {
  _SecurityEventImpl({
    required String reason,
    required String message,
    required String ip,
    required bool blocked,
    required DateTime createdAt,
  }) : super._(
         reason: reason,
         message: message,
         ip: ip,
         blocked: blocked,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SecurityEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SecurityEvent copyWith({
    String? reason,
    String? message,
    String? ip,
    bool? blocked,
    DateTime? createdAt,
  }) {
    return SecurityEvent(
      reason: reason ?? this.reason,
      message: message ?? this.message,
      ip: ip ?? this.ip,
      blocked: blocked ?? this.blocked,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
