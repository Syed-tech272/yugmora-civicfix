// CivicFix — shared complaint model + synthetic demo data.
// Synthetic only (no real people). Swap _seed for the Serverpod client later.
class Complaint {
  final int id;
  final String title; // short headline, e.g. "Pothole on 4th & Main"
  final String category; // Roads | Sanitation | Infrastructure
  final String type; // pothole | garbage | streetlight | other
  final String team; // Roads | Sanitation | Electricity
  final String status; // open | in_progress | resolved
  final String priority; // high | medium | low
  final bool assigned;
  final int hoursLeft; // SLA hours remaining (negative = overdue)
  final double lat;
  final double lng;
  final String area;
  final DateTime createdAt;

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
  });

  bool get overdue => hoursLeft < 0 && status != 'resolved';
}

/// Synthetic Hyderabad complaints for the demo.
List<Complaint> demoComplaints() {
  final now = DateTime.now();
  return [
    Complaint(id: 1048, title: 'Pothole on Banjara Hills Rd 3', category: 'Roads', type: 'pothole', team: 'Roads', status: 'in_progress', priority: 'high', assigned: true, hoursLeft: 7, lat: 17.4156, lng: 78.4347, area: 'Banjara Hills', createdAt: now.subtract(const Duration(hours: 7))),
    Complaint(id: 1047, title: 'Broken streetlight — Elm St', category: 'Infrastructure', type: 'streetlight', team: 'Electricity', status: 'open', priority: 'medium', assigned: false, hoursLeft: 2, lat: 17.4375, lng: 78.4483, area: 'Ameerpet', createdAt: now.subtract(const Duration(hours: 9))),
    Complaint(id: 1046, title: 'Graffiti on wall — Park Ave', category: 'Sanitation', type: 'other', team: 'Sanitation', status: 'open', priority: 'low', assigned: false, hoursLeft: 139, lat: 17.4239, lng: 78.4738, area: 'Punjagutta', createdAt: now.subtract(const Duration(hours: 5))),
    Complaint(id: 1045, title: 'Overflowing bin — Market St', category: 'Sanitation', type: 'garbage', team: 'Sanitation', status: 'resolved', priority: 'medium', assigned: true, hoursLeft: 0, lat: 17.4504, lng: 78.3820, area: 'Miyapur', createdAt: now.subtract(const Duration(hours: 22))),
    Complaint(id: 1044, title: 'Damaged sign — Hwy 12', category: 'Roads', type: 'pothole', team: 'Roads', status: 'in_progress', priority: 'high', assigned: true, hoursLeft: 7, lat: 17.3850, lng: 78.4867, area: 'Abids', createdAt: now.subtract(const Duration(hours: 7))),
    Complaint(id: 1043, title: 'Garbage dumped at market corner', category: 'Sanitation', type: 'garbage', team: 'Sanitation', status: 'in_progress', priority: 'medium', assigned: true, hoursLeft: 12, lat: 17.4411, lng: 78.3910, area: 'Kukatpally', createdAt: now.subtract(const Duration(hours: 3))),
    Complaint(id: 1042, title: 'Street light out near park gate', category: 'Infrastructure', type: 'streetlight', team: 'Electricity', status: 'open', priority: 'high', assigned: false, hoursLeft: -2, lat: 17.4126, lng: 78.4430, area: 'Khairatabad', createdAt: now.subtract(const Duration(hours: 26))),
    Complaint(id: 1041, title: 'Road caved in after rain', category: 'Roads', type: 'pothole', team: 'Roads', status: 'resolved', priority: 'high', assigned: true, hoursLeft: 0, lat: 17.4065, lng: 78.4772, area: 'Lakdikapul', createdAt: now.subtract(const Duration(days: 1))),
  ];
}
