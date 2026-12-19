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

abstract class Complaint
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Complaint._({
    this.id,
    required this.type,
    required this.description,
    this.photoUrl,
    required this.lat,
    required this.lng,
    this.area,
    this.department,
    required this.status,
    this.team,
    this.priority,
    this.riskScore,
    this.affectedPeople,
    required this.reportsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Complaint({
    int? id,
    required String type,
    required String description,
    String? photoUrl,
    required double lat,
    required double lng,
    String? area,
    String? department,
    required String status,
    String? team,
    String? priority,
    int? riskScore,
    int? affectedPeople,
    required int reportsCount,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ComplaintImpl;

  factory Complaint.fromJson(Map<String, dynamic> jsonSerialization) {
    return Complaint(
      id: jsonSerialization['id'] as int?,
      type: jsonSerialization['type'] as String,
      description: jsonSerialization['description'] as String,
      photoUrl: jsonSerialization['photoUrl'] as String?,
      lat: (jsonSerialization['lat'] as num).toDouble(),
      lng: (jsonSerialization['lng'] as num).toDouble(),
      area: jsonSerialization['area'] as String?,
      department: jsonSerialization['department'] as String?,
      status: jsonSerialization['status'] as String,
      team: jsonSerialization['team'] as String?,
      priority: jsonSerialization['priority'] as String?,
      riskScore: jsonSerialization['riskScore'] as int?,
      affectedPeople: jsonSerialization['affectedPeople'] as int?,
      reportsCount: jsonSerialization['reportsCount'] as int,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String type;

  String description;

  String? photoUrl;

  double lat;

  double lng;

  String? area;

  String? department;

  String status;

  String? team;

  String? priority;

  int? riskScore;

  int? affectedPeople;

  int reportsCount;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Complaint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Complaint copyWith({
    int? id,
    String? type,
    String? description,
    String? photoUrl,
    double? lat,
    double? lng,
    String? area,
    String? department,
    String? status,
    String? team,
    String? priority,
    int? riskScore,
    int? affectedPeople,
    int? reportsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Complaint',
      if (id != null) 'id': id,
      'type': type,
      'description': description,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'lat': lat,
      'lng': lng,
      if (area != null) 'area': area,
      if (department != null) 'department': department,
      'status': status,
      if (team != null) 'team': team,
      if (priority != null) 'priority': priority,
      if (riskScore != null) 'riskScore': riskScore,
      if (affectedPeople != null) 'affectedPeople': affectedPeople,
      'reportsCount': reportsCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Complaint',
      if (id != null) 'id': id,
      'type': type,
      'description': description,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'lat': lat,
      'lng': lng,
      if (area != null) 'area': area,
      if (department != null) 'department': department,
      'status': status,
      if (team != null) 'team': team,
      if (priority != null) 'priority': priority,
      if (riskScore != null) 'riskScore': riskScore,
      if (affectedPeople != null) 'affectedPeople': affectedPeople,
      'reportsCount': reportsCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ComplaintImpl extends Complaint {
  _ComplaintImpl({
    int? id,
    required String type,
    required String description,
    String? photoUrl,
    required double lat,
    required double lng,
    String? area,
    String? department,
    required String status,
    String? team,
    String? priority,
    int? riskScore,
    int? affectedPeople,
    required int reportsCount,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         type: type,
         description: description,
         photoUrl: photoUrl,
         lat: lat,
         lng: lng,
         area: area,
         department: department,
         status: status,
         team: team,
         priority: priority,
         riskScore: riskScore,
         affectedPeople: affectedPeople,
         reportsCount: reportsCount,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Complaint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Complaint copyWith({
    Object? id = _Undefined,
    String? type,
    String? description,
    Object? photoUrl = _Undefined,
    double? lat,
    double? lng,
    Object? area = _Undefined,
    Object? department = _Undefined,
    String? status,
    Object? team = _Undefined,
    Object? priority = _Undefined,
    Object? riskScore = _Undefined,
    Object? affectedPeople = _Undefined,
    int? reportsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Complaint(
      id: id is int? ? id : this.id,
      type: type ?? this.type,
      description: description ?? this.description,
      photoUrl: photoUrl is String? ? photoUrl : this.photoUrl,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      area: area is String? ? area : this.area,
      department: department is String? ? department : this.department,
      status: status ?? this.status,
      team: team is String? ? team : this.team,
      priority: priority is String? ? priority : this.priority,
      riskScore: riskScore is int? ? riskScore : this.riskScore,
      affectedPeople: affectedPeople is int?
          ? affectedPeople
          : this.affectedPeople,
      reportsCount: reportsCount ?? this.reportsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
