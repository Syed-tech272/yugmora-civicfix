// CivicFix — Staff Dashboard
// Self-contained + mock-first so it runs immediately (no backend needed yet).
// To use the REAL backend later: see the TODO in _fetchComplaints().
import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Simple local model (matches the Serverpod `Complaint`).
class Complaint {
  final int id;
  final String type; // pothole | garbage | streetlight | other
  final String description;
  final String team; // Roads | Sanitation | Electricity
  final String status; // received | routed | in_progress | escalated | resolved
  final double lat;
  final double lng;
  final String area;
  final DateTime createdAt;
  Complaint({
    required this.id,
    required this.type,
    required this.description,
    required this.team,
    required this.status,
    required this.lat,
    required this.lng,
    required this.area,
    required this.createdAt,
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Complaint> _complaints = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Poll every 3 seconds so the list stays "live".
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await _fetchComplaints();
    if (mounted) setState(() => _complaints = data);
  }

  // ---------------------------------------------------------------------------
  // TODO (wire the real backend once Anas's Complaint endpoint is deployed):
  //   import '../client.dart';                       // gives the `client`
  //   final list = await client.complaint.listComplaints();
  //   return list.map((c) => Complaint(
  //     id: c.id!, type: c.type, description: c.description, team: c.team ?? '-',
  //     status: c.status, lat: c.lat, lng: c.lng, area: c.area ?? '-',
  //     createdAt: c.createdAt)).toList();
  // Until then, mock data (synthetic — safe, no real people) drives the demo:
  // ---------------------------------------------------------------------------
  Future<List<Complaint>> _fetchComplaints() async {
    await Future.delayed(const Duration(milliseconds: 120));
    final now = DateTime.now();
    // A fixed seed plus a few that "arrive" over time to show live updates.
    final seed = <Complaint>[
      Complaint(id: 1, type: 'pothole', description: 'Huge pothole on the main road near the school', team: 'Roads', status: 'routed', lat: 17.4411, lng: 78.3910, area: 'Kukatpally', createdAt: now.subtract(const Duration(minutes: 9))),
      Complaint(id: 2, type: 'garbage', description: 'Garbage dumped at the market corner for days', team: 'Sanitation', status: 'in_progress', lat: 17.4375, lng: 78.4483, area: 'Ameerpet', createdAt: now.subtract(const Duration(minutes: 22))),
      Complaint(id: 3, type: 'streetlight', description: 'Street light near the park not working at night', team: 'Electricity', status: 'escalated', lat: 17.4239, lng: 78.4738, area: 'Punjagutta', createdAt: now.subtract(const Duration(minutes: 41))),
      Complaint(id: 4, type: 'pothole', description: 'Road caved in after the rain near the bus stop', team: 'Roads', status: 'resolved', lat: 17.3850, lng: 78.4867, area: 'Abids', createdAt: now.subtract(const Duration(hours: 2))),
    ];
    // Reveal extra complaints every ~6 seconds so judges see the list grow live.
    final extra = <Complaint>[
      Complaint(id: 5, type: 'garbage', description: 'Overflowing bin outside the hospital gate', team: 'Sanitation', status: 'received', lat: 17.4504, lng: 78.3820, area: 'Miyapur', createdAt: now),
      Complaint(id: 6, type: 'streetlight', description: 'Two lamp posts flickering on the flyover', team: 'Electricity', status: 'routed', lat: 17.4126, lng: 78.4430, area: 'Khairatabad', createdAt: now),
    ];
    final reveal = (now.second ~/ 6) % (extra.length + 1); // 0..extra.length
    return [...extra.take(reveal), ...seed];
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'received':
        return Colors.blueGrey;
      case 'routed':
        return const Color(0xFF2E7DF6);
      case 'in_progress':
        return const Color(0xFFE6A700);
      case 'escalated':
        return const Color(0xFFE23B3B);
      case 'resolved':
        return const Color(0xFF17A866);
      default:
        return Colors.grey;
    }
  }

  IconData _typeIcon(String t) {
    switch (t) {
      case 'pothole':
        return Icons.dangerous_outlined;
      case 'garbage':
        return Icons.delete_outline;
      case 'streetlight':
        return Icons.lightbulb_outline;
      default:
        return Icons.report_gmailerrorred_outlined;
    }
  }

  String _ago(DateTime d) {
    final m = DateTime.now().difference(d).inMinutes;
    if (m < 1) return 'just now';
    if (m < 60) return '${m}m ago';
    return '${(m / 60).floor()}h ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CivicFix — Staff Dashboard'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                avatar: const Icon(Icons.circle, size: 10, color: Color(0xFF17A866)),
                label: Text('${_complaints.length} live'),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth > 820;
          final list = _buildList();
          final map = _buildMap();
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: list),
                const VerticalDivider(width: 1),
                Expanded(child: map),
              ],
            );
          }
          return Column(
            children: [
              SizedBox(height: 260, child: map),
              const Divider(height: 1),
              Expanded(child: list),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList() {
    if (_complaints.isEmpty) {
      return const Center(child: Text('No complaints yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: _complaints.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final c = _complaints[i];
        final color = _statusColor(c.status);
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: Colors.black12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(_typeIcon(c.type), color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.description,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _pill(c.status.replaceAll('_', ' '), color),
                          Text('${c.team}  ·  ${c.area}',
                              style: const TextStyle(color: Colors.black54, fontSize: 13)),
                          Text(_ago(c.createdAt),
                              style: const TextStyle(color: Colors.black38, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text,
          style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      options: MapOptions(
        initialCenter: const LatLng(17.4200, 78.4400), // Hyderabad
        initialZoom: 11.5,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.civicfix.app',
        ),
        MarkerLayer(
          markers: _complaints.map((c) {
            final color = _statusColor(c.status);
            return Marker(
              point: LatLng(c.lat, c.lng),
              width: 36,
              height: 36,
              child: Icon(Icons.location_on, color: color, size: 34),
            );
          }).toList(),
        ),
      ],
    );
  }
}
