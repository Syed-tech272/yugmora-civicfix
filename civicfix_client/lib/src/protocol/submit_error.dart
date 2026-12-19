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

/// Thrown by ComplaintEndpoint.submitComplaint when a request is refused.
/// Serializable so the client sees the real reason + a friendly message
/// instead of an opaque HTTP 500. `reason` is a stable machine code; `message`
/// is safe to show a citizen.
abstract class SubmitError
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  SubmitError._({
    required this.message,
    required this.reason,
  });

  factory SubmitError({
    required String message,
    required String reason,
  }) = _SubmitErrorImpl;

  factory SubmitError.fromJson(Map<String, dynamic> jsonSerialization) {
    return SubmitError(
      message: jsonSerialization['message'] as String,
      reason: jsonSerialization['reason'] as String,
    );
  }

  String message;

  String reason;

  /// Returns a shallow copy of this [SubmitError]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SubmitError copyWith({
    String? message,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SubmitError',
      'message': message,
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SubmitError',
      'message': message,
      'reason': reason,
    };
  }

  @override
  String toString() {
    return 'SubmitError(message: $message, reason: $reason)';
  }
}

class _SubmitErrorImpl extends SubmitError {
  _SubmitErrorImpl({
    required String message,
    required String reason,
  }) : super._(
         message: message,
         reason: reason,
       );

  /// Returns a shallow copy of this [SubmitError]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SubmitError copyWith({
    String? message,
    String? reason,
  }) {
    return SubmitError(
      message: message ?? this.message,
      reason: reason ?? this.reason,
    );
  }
}
