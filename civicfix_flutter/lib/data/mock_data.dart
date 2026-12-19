// CivicFix — shared complaint model + synthetic demo data.
// Synthetic only (no real people). Swap _seed for the Serverpod client later.
class Complaint {
  final int id;
  final String title; // short headline, e.g. "Pothole on 4th & Main"
  final String category; // Roads | Sanitation | Infrastructure
  final String type; // pothole | garbage | streetlight | drainage | other
  final String team; // Roads | Sanitation | Electricity | Drainage
  final String
  department; // Roads | Garbage & Sanitation | Drainage & Sewage | Streetlights
  final String status; // open | in_progress | resolved
  final String priority; // high | medium | low
  final bool assigned;
  final String assignee; // field officer handling it ('' = unassigned)
  final double lat;
  final double lng;
  final String area;
  final DateTime createdAt;
  final int
  reportsCount; // how many citizens reported this same issue (dedup cluster size)
  final int affectedPeople; // estimated people affected (feeds the risk score)
  final bool
  recurring; // same problem came back at the same spot after being fixed
  final int?
  reopenedAfterDays; // if recurring: how many days since the last fix
  final String? photoUrl; // citizen's live photo (data URI or URL); null = none

  const Complaint({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.team,
    required this.status,
    required this.priority,
    required this.assigned,
    required this.lat,
    required this.lng,
    required this.area,
    required this.createdAt,
    this.assignee = '',
    this.department = 'General',
    this.reportsCount = 1,
    this.affectedPeople = 0,
    this.recurring = false,
    this.reopenedAfterDays,
    this.photoUrl,
  });

  /// A copy with some fields changed (used for optimistic status updates).
  Complaint copyWith({String? status}) => Complaint(
    id: id,
    title: title,
    category: category,
    type: type,
    team: team,
    status: status ?? this.status,
    priority: priority,
    assigned: assigned,
    assignee: assignee,
    lat: lat,
    lng: lng,
    area: area,
    createdAt: createdAt,
    department: department,
    reportsCount: reportsCount,
    affectedPeople: affectedPeople,
    recurring: recurring,
    reopenedAfterDays: reopenedAfterDays,
    photoUrl: photoUrl,
  );

  /// Target time to reach/resolve, by priority — this is the promise: fast.
  /// Critical/high get minutes, lower priorities get hours.
  int get slaMinutes => switch (priority) {
    'high' => 45,
    'medium' => 120,
    _ => 1440, // low: 24h
  };

  int get ageMinutes => DateTime.now().difference(createdAt).inMinutes;
  int get dueInMinutes => slaMinutes - ageMinutes;

  bool get overdue => status != 'resolved' && dueInMinutes < 0;

  /// Human SLA label: "due in 22m" / "overdue 35m" / "—" when resolved.
  String get slaText {
    if (status == 'resolved') return '—';
    final m = dueInMinutes;
    String fmt(int mins) =>
        mins >= 60 ? '${mins ~/ 60}h ${mins % 60}m' : '${mins}m';
    return m >= 0 ? 'due in ${fmt(m)}' : 'overdue ${fmt(-m)}';
  }

  /// Risk-based triage score (0–100). Higher = serve first.
  /// Combines severity, how many people are affected, how many reported it,
  /// whether it has blown its SLA, and whether it's a chronic (recurring) issue.
  /// This is what sorts the queue — not first-come-first-served.
  int get riskScore {
    var s = 0;
    s += switch (priority) {
      'high' => 45,
      'medium' => 25,
      _ => 10,
    };
    s += (affectedPeople / 50).clamp(0, 25).round(); // up to +25 for reach
    s += (reportsCount * 4).clamp(0, 20); // up to +20 for repeat reports
    if (overdue) s += 10;
    if (recurring) s += 12; // chronic problems get pushed up
    return s.clamp(0, 100);
  }

  String get riskBand => riskScore >= 70
      ? 'Critical'
      : riskScore >= 45
      ? 'High'
      : riskScore >= 25
      ? 'Medium'
      : 'Low';

  /// Should a supervisor look at this now? True when it's a live issue that is
  /// critical, past its SLA, a chronic repeat, or reported by many people.
  bool get needsAttention =>
      status != 'resolved' &&
      (riskBand == 'Critical' || overdue || recurring || reportsCount >= 5);

  /// Short, human reason it needs attention — most serious first.
  String get attentionReason {
    if (overdue) return 'SLA breached — overdue';
    if (recurring) {
      return reopenedAfterDays == null
          ? 'Recurring — came back after being fixed'
          : 'Recurring — back after ${reopenedAfterDays}d';
    }
    if (riskBand == 'Critical') return 'Critical risk';
    if (reportsCount >= 5) return '$reportsCount citizens reporting';
    return 'Needs attention';
  }
}

/// The four city departments complaints route to.
const departments = <String>[
  'Roads',
  'Drainage & Sewage',
  'Garbage & Sanitation',
  'Streetlights',
];

/// Synthetic Hyderabad complaints for the demo (12 issue types, 16 reports).
/// Officers are synthetic field staff (no real people).
List<Complaint> demoComplaints() {
  final now = DateTime.now();
  DateTime m(int mins) => now.subtract(Duration(minutes: mins));
  return [
    Complaint(
      id: 1048,
      title: 'Pothole on Banjara Hills Rd 3',
      category: 'Roads',
      type: 'pothole',
      team: 'Roads',
      department: 'Roads',
      status: 'in_progress',
      priority: 'high',
      assigned: true,
      assignee: 'R. Verma',
      lat: 17.4156,
      lng: 78.4347,
      area: 'Banjara Hills',
      reportsCount: 6,
      affectedPeople: 900,
      createdAt: m(20),
    ),
    Complaint(
      id: 1047,
      title: 'Open drain overflowing near school',
      category: 'Sanitation',
      type: 'drainage',
      team: 'Drainage',
      department: 'Drainage & Sewage',
      status: 'open',
      priority: 'high',
      assigned: false,
      lat: 17.4260,
      lng: 78.4520,
      area: 'Punjagutta',
      reportsCount: 9,
      affectedPeople: 1400,
      recurring: true,
      reopenedAfterDays: 3,
      createdAt: m(85),
    ),
    Complaint(
      id: 1046,
      title: 'Garbage dumped at market corner',
      category: 'Sanitation',
      type: 'garbage',
      team: 'Sanitation',
      department: 'Garbage & Sanitation',
      status: 'in_progress',
      priority: 'medium',
      assigned: true,
      assignee: 'P. Rao',
      lat: 17.4850,
      lng: 78.4100,
      area: 'Kukatpally',
      reportsCount: 4,
      affectedPeople: 250,
      createdAt: m(40),
    ),
    Complaint(
      id: 1045,
      title: 'Broken streetlight — Elm St',
      category: 'Infrastructure',
      type: 'streetlight',
      team: 'Electricity',
      department: 'Streetlights',
      status: 'open',
      priority: 'medium',
      assigned: false,
      lat: 17.4375,
      lng: 78.4483,
      area: 'Ameerpet',
      reportsCount: 2,
      affectedPeople: 120,
      createdAt: m(35),
    ),
    Complaint(
      id: 1044,
      title: 'Burst water pipe flooding the street',
      category: 'Sanitation',
      type: 'water_leak',
      team: 'Drainage',
      department: 'Drainage & Sewage',
      status: 'open',
      priority: 'high',
      assigned: false,
      lat: 17.4480,
      lng: 78.3915,
      area: 'Madhapur',
      reportsCount: 5,
      affectedPeople: 500,
      createdAt: m(30),
    ),
    Complaint(
      id: 1043,
      title: 'Open manhole, no cover — danger',
      category: 'Sanitation',
      type: 'manhole',
      team: 'Drainage',
      department: 'Drainage & Sewage',
      status: 'open',
      priority: 'high',
      assigned: false,
      lat: 17.3687,
      lng: 78.5247,
      area: 'Dilsukhnagar',
      reportsCount: 7,
      affectedPeople: 800,
      recurring: true,
      reopenedAfterDays: 5,
      createdAt: m(100),
    ),
    Complaint(
      id: 1042,
      title: 'Fallen tree blocking the road',
      category: 'Roads',
      type: 'fallen_tree',
      team: 'Roads',
      department: 'Roads',
      status: 'in_progress',
      priority: 'medium',
      assigned: true,
      assignee: 'R. Verma',
      lat: 17.4300,
      lng: 78.4070,
      area: 'Jubilee Hills',
      reportsCount: 3,
      affectedPeople: 200,
      createdAt: m(25),
    ),
    Complaint(
      id: 1041,
      title: 'Dead animal on roadside',
      category: 'Sanitation',
      type: 'dead_animal',
      team: 'Sanitation',
      department: 'Garbage & Sanitation',
      status: 'open',
      priority: 'low',
      assigned: false,
      lat: 17.4399,
      lng: 78.4983,
      area: 'Secunderabad',
      reportsCount: 2,
      affectedPeople: 60,
      createdAt: m(180),
    ),
    Complaint(
      id: 1040,
      title: 'Construction debris left on footpath',
      category: 'Sanitation',
      type: 'debris',
      team: 'Sanitation',
      department: 'Garbage & Sanitation',
      status: 'open',
      priority: 'low',
      assigned: false,
      lat: 17.4401,
      lng: 78.3489,
      area: 'Gachibowli',
      reportsCount: 1,
      affectedPeople: 90,
      createdAt: m(240),
    ),
    Complaint(
      id: 1039,
      title: 'Stagnant water breeding mosquitoes',
      category: 'Sanitation',
      type: 'mosquito',
      team: 'Sanitation',
      department: 'Garbage & Sanitation',
      status: 'open',
      priority: 'medium',
      assigned: false,
      lat: 17.3410,
      lng: 78.5520,
      area: 'LB Nagar',
      reportsCount: 4,
      affectedPeople: 400,
      createdAt: m(70),
    ),
    Complaint(
      id: 1038,
      title: 'Traffic signal not working at junction',
      category: 'Roads',
      type: 'signal',
      team: 'Roads',
      department: 'Roads',
      status: 'in_progress',
      priority: 'high',
      assigned: true,
      assignee: 'R. Verma',
      lat: 17.3900,
      lng: 78.4760,
      area: 'Abids',
      reportsCount: 5,
      affectedPeople: 700,
      createdAt: m(12),
    ),
    Complaint(
      id: 1037,
      title: 'Damaged road sign near flyover',
      category: 'Roads',
      type: 'sign',
      team: 'Roads',
      department: 'Roads',
      status: 'open',
      priority: 'low',
      assigned: false,
      lat: 17.3960,
      lng: 78.4370,
      area: 'Mehdipatnam',
      reportsCount: 1,
      affectedPeople: 120,
      createdAt: m(300),
    ),
    Complaint(
      id: 1036,
      title: 'Dark stretch — no streetlights',
      category: 'Infrastructure',
      type: 'streetlight',
      team: 'Electricity',
      department: 'Streetlights',
      status: 'open',
      priority: 'high',
      assigned: false,
      lat: 17.4126,
      lng: 78.4630,
      area: 'Khairatabad',
      reportsCount: 2,
      affectedPeople: 180,
      createdAt: m(75),
    ),
    Complaint(
      id: 1035,
      title: 'Road caved in after rain',
      category: 'Roads',
      type: 'pothole',
      team: 'Roads',
      department: 'Roads',
      status: 'resolved',
      priority: 'high',
      assigned: true,
      assignee: 'R. Verma',
      lat: 17.4000,
      lng: 78.4650,
      area: 'Lakdikapul',
      reportsCount: 5,
      affectedPeople: 700,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    Complaint(
      id: 1034,
      title: 'Overflowing bin — Market St',
      category: 'Sanitation',
      type: 'garbage',
      team: 'Sanitation',
      department: 'Garbage & Sanitation',
      status: 'resolved',
      priority: 'medium',
      assigned: true,
      assignee: 'P. Rao',
      lat: 17.4969,
      lng: 78.3910,
      area: 'Miyapur',
      reportsCount: 3,
      affectedPeople: 300,
      createdAt: now.subtract(const Duration(hours: 22)),
    ),
    Complaint(
      id: 1033,
      title: 'Sewage backup in lane',
      category: 'Sanitation',
      type: 'drainage',
      team: 'Drainage',
      department: 'Drainage & Sewage',
      status: 'in_progress',
      priority: 'high',
      assigned: true,
      assignee: 'S. Khan',
      lat: 17.4920,
      lng: 78.3990,
      area: 'Kukatpally',
      reportsCount: 7,
      affectedPeople: 600,
      createdAt: m(18),
    ),
  ];
}
