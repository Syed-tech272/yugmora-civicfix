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

abstract class Complaint
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = ComplaintTable();

  static const db = ComplaintRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Complaint]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static ComplaintInclude include() {
    return ComplaintInclude._();
  }

  static ComplaintIncludeList includeList({
    _is.WhereExpressionBuilder<ComplaintTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ComplaintTable>? orderBy,
    _is.OrderByListBuilder<ComplaintTable>? orderByList,
    ComplaintInclude? include,
  }) {
    return ComplaintIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Complaint.t),
      orderByList: orderByList?.call(Complaint.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class ComplaintUpdateTable extends _is.UpdateTable<ComplaintTable> {
  ComplaintUpdateTable(super.table);

  _is.ColumnValue<String, String> type(String value) => _is.ColumnValue(
    table.type,
    value,
  );

  _is.ColumnValue<String, String> description(String value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<String, String> photoUrl(String? value) => _is.ColumnValue(
    table.photoUrl,
    value,
  );

  _is.ColumnValue<double, double> lat(double value) => _is.ColumnValue(
    table.lat,
    value,
  );

  _is.ColumnValue<double, double> lng(double value) => _is.ColumnValue(
    table.lng,
    value,
  );

  _is.ColumnValue<String, String> area(String? value) => _is.ColumnValue(
    table.area,
    value,
  );

  _is.ColumnValue<String, String> department(String? value) => _is.ColumnValue(
    table.department,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> team(String? value) => _is.ColumnValue(
    table.team,
    value,
  );

  _is.ColumnValue<String, String> priority(String? value) => _is.ColumnValue(
    table.priority,
    value,
  );

  _is.ColumnValue<int, int> riskScore(int? value) => _is.ColumnValue(
    table.riskScore,
    value,
  );

  _is.ColumnValue<int, int> affectedPeople(int? value) => _is.ColumnValue(
    table.affectedPeople,
    value,
  );

  _is.ColumnValue<int, int> reportsCount(int value) => _is.ColumnValue(
    table.reportsCount,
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

class ComplaintTable extends _is.Table<int?> {
  ComplaintTable({super.tableRelation}) : super(tableName: 'complaints') {
    updateTable = ComplaintUpdateTable(this);
    type = _is.ColumnString(
      'type',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    photoUrl = _is.ColumnString(
      'photoUrl',
      this,
    );
    lat = _is.ColumnDouble(
      'lat',
      this,
    );
    lng = _is.ColumnDouble(
      'lng',
      this,
    );
    area = _is.ColumnString(
      'area',
      this,
    );
    department = _is.ColumnString(
      'department',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    team = _is.ColumnString(
      'team',
      this,
    );
    priority = _is.ColumnString(
      'priority',
      this,
    );
    riskScore = _is.ColumnInt(
      'riskScore',
      this,
    );
    affectedPeople = _is.ColumnInt(
      'affectedPeople',
      this,
    );
    reportsCount = _is.ColumnInt(
      'reportsCount',
      this,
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

  late final ComplaintUpdateTable updateTable;

  late final _is.ColumnString type;

  late final _is.ColumnString description;

  late final _is.ColumnString photoUrl;

  late final _is.ColumnDouble lat;

  late final _is.ColumnDouble lng;

  late final _is.ColumnString area;

  late final _is.ColumnString department;

  late final _is.ColumnString status;

  late final _is.ColumnString team;

  late final _is.ColumnString priority;

  late final _is.ColumnInt riskScore;

  late final _is.ColumnInt affectedPeople;

  late final _is.ColumnInt reportsCount;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    type,
    description,
    photoUrl,
    lat,
    lng,
    area,
    department,
    status,
    team,
    priority,
    riskScore,
    affectedPeople,
    reportsCount,
    createdAt,
    updatedAt,
  ];
}

class ComplaintInclude extends _is.IncludeObject {
  ComplaintInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Complaint.t;
}

class ComplaintIncludeList extends _is.IncludeList {
  ComplaintIncludeList._({
    _is.WhereExpressionBuilder<ComplaintTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Complaint.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Complaint.t;
}

class ComplaintRepository {
  const ComplaintRepository._();

  /// Returns a list of [Complaint]s matching the given query parameters.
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
  Future<List<Complaint>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ComplaintTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ComplaintTable>? orderBy,
    _is.OrderByListBuilder<ComplaintTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Complaint>(
      where: where?.call(Complaint.t),
      orderBy: orderBy?.call(Complaint.t),
      orderByList: orderByList?.call(Complaint.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Complaint]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Complaint.t`.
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
  _ida.Stream<List<Complaint>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ComplaintTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ComplaintTable>? orderBy,
    _is.OrderByListBuilder<ComplaintTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Complaint>(
      where: where?.call(Complaint.t),
      orderBy: orderBy?.call(Complaint.t),
      orderByList: orderByList?.call(Complaint.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Complaint] matching the given query parameters.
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
  Future<Complaint?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ComplaintTable>? where,
    int? offset,
    _is.OrderByBuilder<ComplaintTable>? orderBy,
    _is.OrderByListBuilder<ComplaintTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Complaint>(
      where: where?.call(Complaint.t),
      orderBy: orderBy?.call(Complaint.t),
      orderByList: orderByList?.call(Complaint.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Complaint] by its [id] or null if no such row exists.
  Future<Complaint?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Complaint>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Complaint]s in the list and returns the inserted rows.
  ///
  /// The returned [Complaint]s will have their `id` fields set.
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
  Future<List<Complaint>> insert(
    _is.DatabaseSession session,
    List<Complaint> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Complaint>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Complaint] and returns the inserted row.
  ///
  /// The returned [Complaint] will have its `id` field set.
  Future<Complaint> insertRow(
    _is.DatabaseSession session,
    Complaint row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Complaint>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Complaint]s in the list and returns the resulting rows.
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
  /// The returned [Complaint]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Complaint>> upsert(
    _is.DatabaseSession session,
    List<Complaint> rows, {
    required _is.ColumnSelections<ComplaintTable> conflictColumns,
    _is.ColumnSelections<ComplaintTable>? updateColumns,
    _is.WhereExpressionBuilder<ComplaintTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Complaint>(
      rows,
      conflictColumns: conflictColumns(Complaint.t),
      updateColumns: updateColumns?.call(Complaint.t),
      updateWhere: updateWhere?.call(Complaint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Complaint] and returns the resulting row.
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
  /// The returned [Complaint] will have its `id` field set.
  Future<Complaint?> upsertRow(
    _is.DatabaseSession session,
    Complaint row, {
    required _is.ColumnSelections<ComplaintTable> conflictColumns,
    _is.ColumnSelections<ComplaintTable>? updateColumns,
    _is.WhereExpressionBuilder<ComplaintTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Complaint>(
      row,
      conflictColumns: conflictColumns(Complaint.t),
      updateColumns: updateColumns?.call(Complaint.t),
      updateWhere: updateWhere?.call(Complaint.t),
      transaction: transaction,
    );
  }

  /// Updates all [Complaint]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Complaint>> update(
    _is.DatabaseSession session,
    List<Complaint> rows, {
    _is.ColumnSelections<ComplaintTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Complaint>(
      rows,
      columns: columns?.call(Complaint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Complaint]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Complaint> updateRow(
    _is.DatabaseSession session,
    Complaint row, {
    _is.ColumnSelections<ComplaintTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Complaint>(
      row,
      columns: columns?.call(Complaint.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Complaint] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Complaint?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ComplaintUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Complaint>(
      id,
      columnValues: columnValues(Complaint.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Complaint]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Complaint>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ComplaintUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ComplaintTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ComplaintTable>? orderBy,
    _is.OrderByListBuilder<ComplaintTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Complaint>(
      columnValues: columnValues(Complaint.t.updateTable),
      where: where(Complaint.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Complaint.t),
      orderByList: orderByList?.call(Complaint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Complaint]s in the list and returns the deleted rows.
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
  Future<List<Complaint>> delete(
    _is.DatabaseSession session,
    List<Complaint> rows, {
    _is.OrderByBuilder<ComplaintTable>? orderBy,
    _is.OrderByListBuilder<ComplaintTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Complaint>(
      rows,
      orderBy: orderBy?.call(Complaint.t),
      orderByList: orderByList?.call(Complaint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Complaint].
  Future<Complaint> deleteRow(
    _is.DatabaseSession session,
    Complaint row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Complaint>(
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
  Future<List<Complaint>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ComplaintTable> where,
    _is.OrderByBuilder<ComplaintTable>? orderBy,
    _is.OrderByListBuilder<ComplaintTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Complaint>(
      where: where(Complaint.t),
      orderBy: orderBy?.call(Complaint.t),
      orderByList: orderByList?.call(Complaint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ComplaintTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Complaint>(
      where: where?.call(Complaint.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Complaint] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ComplaintTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Complaint>(
      where: where(Complaint.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
