// One shared, LIVE list of complaints for every screen. It pulls real
// complaints from the Serverpod backend (so a report submitted on a phone
// shows up on the staff laptop too) and merges them on top of the synthetic
// demo load so the dashboard always looks populated.
import 'dart:async';

import 'package:civicfix_client/civicfix_client.dart' as api;
import 'package:flutter/foundation.dart';

import '../client.dart';
import 'mock_data.dart';

class ComplaintStore extends ChangeNotifier {
  ComplaintStore._() {
    _demo = demoComplaints();
  }
  static final ComplaintStore instance = ComplaintStore._();

  late List<Complaint> _demo; // synthetic seed (stays for a full-looking board)
  List<Complaint> _live = []; // real complaints from the backend DB
  int _nextId = 9000;
  Timer? _poll;
  bool _started = false;

  /// Real submissions first (newest), then the demo load.
  List<Complaint> get items => [..._live, ..._demo];

  /// Start fetching from the backend and keep polling so the staff board
  /// updates when anyone submits from any device. Safe to call more than once.
  void init() {
    if (_started) return;
    _started = true;
    refresh();
    _poll = Timer.periodic(const Duration(seconds: 8), (_) => refresh());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  /// Pull the authoritative list from the server.
  Future<void> refresh() async {
    try {
      final list = await client.complaint.listComplaints();
      _live = list
          .where(
            (s) => !s.description.trim().toUpperCase().startsWith('SMOKE TEST'),
          )
          .map(_fromApi)
          .toList();
      notifyListeners();
    } catch (_) {
      // Offline / backend cold — keep showing what we have.
    }
  }

  /// Instantly show a just-saved complaint (returned by submitComplaint).
  void addApi(api.Complaint c) {
    _live = [_fromApi(c), ..._live.where((x) => x.id != (c.id ?? -1))];
    notifyListeners();
  }

  /// Fallback when the backend call failed: show a synthetic local copy so the
  /// demo still works (reconciled away on the next successful poll).
  Complaint addReport({
    required String title,
    required String category,
    required double lat,
    required double lng,
    required String area,
    required int riskScore,
    required int affectedPeople,
  }) {
    final m = _map(category);
    final c = Complaint(
      id: _nextId++,
      title: title,
      category: m.$4,
      type: m.$1,
      team: m.$2,
      department: m.$3,
      status: 'open',
      priority: riskScore >= 45 ? 'high' : (riskScore >= 30 ? 'medium' : 'low'),
      assigned: false,
      assignee: '',
      lat: lat,
      lng: lng,
      area: area.isEmpty ? 'Reported location' : area,
      createdAt: DateTime.now(),
      reportsCount: 1,
      affectedPeople: affectedPeople,
      recurring: false,
    );
    _live = [c, ..._live];
    notifyListeners();
    return c;
  }

  // ---- mapping: server Complaint -> UI Complaint ----
  Complaint _fromApi(api.Complaint s) {
    final type = (s.type).isEmpty ? 'other' : s.type;
    final m = _map(_categoryFor(type));
    return Complaint(
      id: s.id ?? _nextId++,
      title: _titleFrom(s.description),
      category: m.$4,
      type: type,
      team: (s.team == null || s.team!.isEmpty) ? m.$2 : s.team!,
      department: (s.department == null || s.department!.isEmpty)
          ? m.$3
          : s.department!,
      status: _statusFor(s.status),
      priority: _priorityFor(s.priority, s.riskScore),
      assigned: false,
      assignee: '',
      lat: s.lat,
      lng: s.lng,
      area: (s.area == null || s.area!.isEmpty) ? 'Reported location' : s.area!,
      createdAt: s.createdAt.toLocal(),
      reportsCount: s.reportsCount,
      affectedPeople: s.affectedPeople ?? 0,
      recurring: false,
      photoUrl: s.photoUrl,
    );
  }

  String _titleFrom(String desc) {
    final t = desc.trim().replaceAll('\n', ' ');
    if (t.isEmpty) return 'Citizen report';
    return t.length <= 48 ? t : '${t.substring(0, 48)}…';
  }

  String _statusFor(String s) => switch (s.toLowerCase()) {
    'resolved' => 'resolved',
    'pending' => 'pending',
    'in_progress' || 'in-progress' || 'assigned' => 'in_progress',
    _ => 'open', // received / routed / new
  };

  /// Staff action: change a complaint's status. Updates the board immediately
  /// (optimistic) and, for a real backend complaint, persists it to the server.
  Future<void> setStatus(Complaint c, String status) async {
    final i = _live.indexWhere((x) => identical(x, c));
    if (i >= 0) {
      _live[i] = c.copyWith(status: status);
      notifyListeners();
      try {
        await client.complaint.setStatus(c.id, status);
      } catch (_) {
        // keep the optimistic value; a later refresh reconciles it
      }
      return;
    }
    final j = _demo.indexWhere((x) => identical(x, c));
    if (j >= 0) {
      _demo[j] = c.copyWith(status: status);
      notifyListeners();
    }
  }

  String _priorityFor(String? p, int? risk) {
    final v = (p ?? '').toLowerCase();
    if (v == 'critical' || v == 'high') return 'high';
    if (v == 'medium') return 'medium';
    if (v == 'low') return 'low';
    final r = risk ?? 0;
    return r >= 45 ? 'high' : (r >= 30 ? 'medium' : 'low');
  }

  String _categoryFor(String type) => switch (type) {
    'drainage' => 'Drainage',
    'garbage' => 'Garbage',
    'streetlight' => 'Streetlight',
    _ => 'Roads',
  };

  // category -> (type, team, department, model-category)
  (String, String, String, String) _map(String cat) => switch (cat) {
    'Drainage' => (
      'drainage',
      'Drainage',
      'Drainage & Sewage',
      'Infrastructure',
    ),
    'Garbage' => (
      'garbage',
      'Sanitation',
      'Garbage & Sanitation',
      'Sanitation',
    ),
    'Streetlight' => (
      'streetlight',
      'Electricity',
      'Streetlights',
      'Infrastructure',
    ),
    _ => ('pothole', 'Roads', 'Roads', 'Roads'),
  };
}
