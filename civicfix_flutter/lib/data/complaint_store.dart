// A single in-memory list of complaints shared by every screen, so a report
// the citizen submits shows up instantly on the staff dashboard, map and
// queues. Seeded with the synthetic demo load; new reports are prepended.
// (The same submit also calls the Serverpod backend, which persists it and
// triggers the n8n email workflow — this store is just the live UI copy.)
import 'package:flutter/foundation.dart';

import 'mock_data.dart';

class ComplaintStore extends ChangeNotifier {
  ComplaintStore._() {
    _items = demoComplaints();
  }
  static final ComplaintStore instance = ComplaintStore._();

  late List<Complaint> _items;
  int _nextId = 9000;

  /// Newest first.
  List<Complaint> get items => List.unmodifiable(_items);

  /// Add a freshly submitted citizen report so it appears live everywhere.
  Complaint addReport({
    required String title,
    required String category, // Roads | Drainage | Garbage | Streetlight
    required double lat,
    required double lng,
    required String area,
    required int riskScore,
    required int affectedPeople,
  }) {
    final m = _map(category);
    final priority = riskScore >= 45 ? 'high' : (riskScore >= 30 ? 'medium' : 'low');
    final c = Complaint(
      id: _nextId++,
      title: title,
      category: m.$4,
      type: m.$1,
      team: m.$2,
      department: m.$3,
      status: 'open',
      priority: priority,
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
    _items = [c, ..._items];
    notifyListeners();
    return c;
  }

  // category -> (type, team, department, model-category)
  (String, String, String, String) _map(String cat) => switch (cat) {
        'Drainage' => ('drainage', 'Drainage', 'Drainage & Sewage', 'Infrastructure'),
        'Garbage' => ('garbage', 'Sanitation', 'Garbage & Sanitation', 'Sanitation'),
        'Streetlight' => ('streetlight', 'Electricity', 'Streetlights', 'Infrastructure'),
        _ => ('pothole', 'Roads', 'Roads', 'Roads'),
      };
}
