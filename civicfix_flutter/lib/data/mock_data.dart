// CivicFix — shared complaint model + synthetic demo data.
// Synthetic only (no real people). Swap _seed for the Serverpod client later.
class Complaint {
  final int id;
  final String title; // short headline, e.g. "Pothole on 4th & Main"
  final String category; // Roads | Sanitation | Infrastructure
  final String type; // pothole | garbage | streetlight | drainage | other
  final String team; // Roads | Sanitation | Electricity | Drainage
  final String department; // Roads | Garbage & Sanitation | Drainage & Sewage | Streetlights
  final String status; // open | in_progress | resolved
  final String priority; // high | medium | low
  final bool assigned;
  final int hoursLeft; // SLA hours remaining (negative = overdue)
  final double lat;
  final double lng;
  final String area;
  final DateTime createdAt;
  final int reportsCount; // how many citizens reported this same issue (dedup cluster size)
  final int affectedPeople; // estimated people affected (feeds the risk score)

  const Complaint({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.team,
    required this.status,
    required this.priority,
    required this.assigned,
    required this.hoursLeft,
    required this.lat,
    required this.lng,
    required this.area,
    required this.createdAt,
    this.department = 'General',
    this.reportsCount = 1,
    this.affectedPeople = 0,
  });

  bool get overdue => hoursLeft < 0 && status != 'resolved';

  /// Risk-based triage score (0–100). Higher = serve first.
  /// Combines severity, how many people are affected, how many reported it,
  /// and whether it has blown its SLA. This is what sorts the queue — not
  /// first-come-first-served.
  int get riskScore {
    var s = 0;
    s += switch (priority) { 'high' => 45, 'medium' => 25, _ => 10 };
    s += (affectedPeople / 50).clamp(0, 25).round(); // up to +25 for reach
    s += (reportsCount * 4).clamp(0, 20); // up to +20 for repeat reports
    if (overdue) s += 10;
    return s.clamp(0, 100);
  }

  String get riskBand => riskScore >= 70
      ? 'Critical'
      : riskScore >= 45
          ? 'High'
          : riskScore >= 25
              ? 'Medium'
              : 'Low';
}

/// The four city departments complaints route to.
const departments = <String>[
  'Roads',
  'Drainage & Sewage',
  'Garbage & Sanitation',
  'Streetlights',
];

/// Synthetic Hyderabad complaints for the demo.
List<Complaint> demoComplaints() {
  final now = DateTime.now();
  return [
    Complaint(id: 1048, title: 'Pothole on Banjara Hills Rd 3', category: 'Roads', type: 'pothole', team: 'Roads', department: 'Roads', status: 'in_progress', priority: 'high', assigned: true, hoursLeft: 7, lat: 17.4156, lng: 78.4347, area: 'Banjara Hills', reportsCount: 6, affectedPeople: 900, createdAt: now.subtract(const Duration(hours: 7))),
    Complaint(id: 1047, title: 'Broken streetlight — Elm St', category: 'Infrastructure', type: 'streetlight', team: 'Electricity', department: 'Streetlights', status: 'open', priority: 'medium', assigned: false, hoursLeft: 2, lat: 17.4375, lng: 78.4483, area: 'Ameerpet', reportsCount: 2, affectedPeople: 120, createdAt: now.subtract(const Duration(hours: 9))),
    Complaint(id: 1046, title: 'Open drain overflowing near school', category: 'Sanitation', type: 'drainage', team: 'Drainage', department: 'Drainage & Sewage', status: 'open', priority: 'high', assigned: false, hoursLeft: -4, lat: 17.4239, lng: 78.4738, area: 'Punjagutta', reportsCount: 9, affectedPeople: 1400, createdAt: now.subtract(const Duration(hours: 28))),
    Complaint(id: 1045, title: 'Overflowing bin — Market St', category: 'Sanitation', type: 'garbage', team: 'Sanitation', department: 'Garbage & Sanitation', status: 'resolved', priority: 'medium', assigned: true, hoursLeft: 0, lat: 17.4504, lng: 78.3820, area: 'Miyapur', reportsCount: 3, affectedPeople: 300, createdAt: now.subtract(const Duration(hours: 22))),
    Complaint(id: 1044, title: 'Damaged road sign — Hwy 12', category: 'Roads', type: 'pothole', team: 'Roads', department: 'Roads', status: 'in_progress', priority: 'high', assigned: true, hoursLeft: 7, lat: 17.3850, lng: 78.4867, area: 'Abids', reportsCount: 1, affectedPeople: 500, createdAt: now.subtract(const Duration(hours: 7))),
    Complaint(id: 1043, title: 'Garbage dumped at market corner', category: 'Sanitation', type: 'garbage', team: 'Sanitation', department: 'Garbage & Sanitation', status: 'in_progress', priority: 'medium', assigned: true, hoursLeft: 12, lat: 17.4411, lng: 78.3910, area: 'Kukatpally', reportsCount: 4, affectedPeople: 250, createdAt: now.subtract(const Duration(hours: 3))),
    Complaint(id: 1042, title: 'Street light out near park gate', category: 'Infrastructure', type: 'streetlight', team: 'Electricity', department: 'Streetlights', status: 'open', priority: 'high', assigned: false, hoursLeft: -2, lat: 17.4126, lng: 78.4430, area: 'Khairatabad', reportsCount: 2, affectedPeople: 180, createdAt: now.subtract(const Duration(hours: 26))),
    Complaint(id: 1041, title: 'Road caved in after rain', category: 'Roads', type: 'pothole', team: 'Roads', department: 'Roads', status: 'resolved', priority: 'high', assigned: true, hoursLeft: 0, lat: 17.4065, lng: 78.4772, area: 'Lakdikapul', reportsCount: 5, affectedPeople: 700, createdAt: now.subtract(const Duration(days: 1))),
    Complaint(id: 1040, title: 'Sewage backup in lane', category: 'Sanitation', type: 'drainage', team: 'Drainage', department: 'Drainage & Sewage', status: 'in_progress', priority: 'high', assigned: true, hoursLeft: 5, lat: 17.4350, lng: 78.4010, area: 'Kukatpally', reportsCount: 7, affectedPeople: 600, createdAt: now.subtract(const Duration(hours: 11))),
    Complaint(id: 1039, title: 'Bin not cleared for 3 days', category: 'Sanitation', type: 'garbage', team: 'Sanitation', department: 'Garbage & Sanitation', status: 'resolved', priority: 'low', assigned: true, hoursLeft: 0, lat: 17.4480, lng: 78.3910, area: 'Miyapur', reportsCount: 2, affectedPeople: 90, createdAt: now.subtract(const Duration(days: 2))),
    Complaint(id: 1038, title: 'Dark stretch — no streetlights', category: 'Infrastructure', type: 'streetlight', team: 'Electricity', department: 'Streetlights', status: 'resolved', priority: 'medium', assigned: true, hoursLeft: 0, lat: 17.4300, lng: 78.4500, area: 'Ameerpet', reportsCount: 3, affectedPeople: 220, createdAt: now.subtract(const Duration(days: 2))),
    Complaint(id: 1037, title: 'Waterlogging at underpass', category: 'Sanitation', type: 'drainage', team: 'Drainage', department: 'Drainage & Sewage', status: 'resolved', priority: 'high', assigned: true, hoursLeft: 0, lat: 17.4000, lng: 78.4700, area: 'Lakdikapul', reportsCount: 8, affectedPeople: 1100, createdAt: now.subtract(const Duration(days: 3))),
  ];
}
