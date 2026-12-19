// CivicFix — Staff Dashboard
// Self-contained + mock-first so it runs immediately (no backend needed yet).
// Live KPIs, status filters, a selectable list wired to the map, and a detail
// card. To use the REAL backend later: see the TODO in _fetchComplaints().
import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';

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
  String _filter = 'all'; // 'all' or a status
  int? _selectedId;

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
    final seed = <Complaint>[
      Complaint(id: 1, type: 'pothole', description: 'Huge pothole on the main road near the school', team: 'Roads', status: 'routed', lat: 17.4411, lng: 78.3910, area: 'Kukatpally', createdAt: now.subtract(const Duration(minutes: 9))),
      Complaint(id: 2, type: 'garbage', description: 'Garbage dumped at the market corner for days', team: 'Sanitation', status: 'in_progress', lat: 17.4375, lng: 78.4483, area: 'Ameerpet', createdAt: now.subtract(const Duration(minutes: 22))),
      Complaint(id: 3, type: 'streetlight', description: 'Street light near the park not working at night', team: 'Electricity', status: 'escalated', lat: 17.4239, lng: 78.4738, area: 'Punjagutta', createdAt: now.subtract(const Duration(minutes: 41))),
      Complaint(id: 4, type: 'pothole', description: 'Road caved in after the rain near the bus stop', team: 'Roads', status: 'resolved', lat: 17.3850, lng: 78.4867, area: 'Abids', createdAt: now.subtract(const Duration(hours: 2))),
    ];
    final extra = <Complaint>[
      Complaint(id: 5, type: 'garbage', description: 'Overflowing bin outside the hospital gate', team: 'Sanitation', status: 'received', lat: 17.4504, lng: 78.3820, area: 'Miyapur', createdAt: now),
      Complaint(id: 6, type: 'streetlight', description: 'Two lamp posts flickering on the flyover', team: 'Electricity', status: 'routed', lat: 17.4126, lng: 78.4430, area: 'Khairatabad', createdAt: now),
    ];
    final reveal = (now.second ~/ 6) % (extra.length + 1);
    return [...extra.take(reveal), ...seed];
  }

  List<Complaint> get _visible =>
      _filter == 'all' ? _complaints : _complaints.where((c) => c.status == _filter).toList();

  Complaint? get _selected {
    for (final c in _complaints) {
      if (c.id == _selectedId) return c;
    }
    return null;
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
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.brand,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.location_city_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('CivicFix',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text('Staff',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Row(
                children: [
                  const _LiveDot(),
                  const SizedBox(width: 6),
                  Text('${_complaints.length} live',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _statsRow(),
          _filterChips(),
          const Divider(height: 1),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth > 820;
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 5, child: _list()),
                      const VerticalDivider(width: 1),
                      Expanded(flex: 6, child: _mapWithDetail()),
                    ],
                  );
                }
                return Column(
                  children: [
                    SizedBox(height: 240, child: _mapWithDetail()),
                    const Divider(height: 1),
                    Expanded(child: _list()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- KPI stat row ----------------------------------------------------------
  Widget _statsRow() {
    int count(String s) => _complaints.where((c) => c.status == s).length;
    final tiles = <Widget>[
      _StatTile(label: 'Total', value: _complaints.length, color: AppColors.ink, filled: true),
      _StatTile(label: 'Routed', value: count('routed'), color: AppColors.routed),
      _StatTile(label: 'In progress', value: count('in_progress'), color: AppColors.inProgress),
      _StatTile(label: 'Escalated', value: count('escalated'), color: AppColors.escalated),
      _StatTile(label: 'Resolved', value: count('resolved'), color: AppColors.resolved),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Row(
        children: [
          for (final t in tiles) Padding(padding: const EdgeInsets.only(right: 10), child: t),
        ],
      ),
    );
  }

  // --- status filter chips ---------------------------------------------------
  Widget _filterChips() {
    final items = <MapEntry<String, String>>[
      const MapEntry('all', 'All'),
      const MapEntry('received', 'Received'),
      const MapEntry('routed', 'Routed'),
      const MapEntry('in_progress', 'In progress'),
      const MapEntry('escalated', 'Escalated'),
      const MapEntry('resolved', 'Resolved'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Row(
        children: [
          for (final e in items)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterChip(
                label: e.value,
                color: e.key == 'all' ? AppColors.brand : statusColor(e.key),
                selected: _filter == e.key,
                onTap: () => setState(() => _filter = e.key),
              ),
            ),
        ],
      ),
    );
  }

  // --- list ------------------------------------------------------------------
  Widget _list() {
    final items = _visible;
    if (items.isEmpty) {
      return const Center(child: Text('No complaints match this filter.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final c = items[i];
        final color = statusColor(c.status);
        final selected = c.id == _selectedId;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _selectedId = selected ? null : c.id),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? AppColors.brand : Theme.of(context).dividerColor,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(typeIcon(c.type), color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.description,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                height: 1.25)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _StatusPill(status: c.status),
                            _TeamBadge(team: c.team),
                            Text('${c.area}  ·  ${_ago(c.createdAt)}',
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontSize: 12.5)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- map + detail overlay --------------------------------------------------
  Widget _mapWithDetail() {
    final items = _visible;
    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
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
                markers: items.map((c) {
                  final color = statusColor(c.status);
                  final selected = c.id == _selectedId;
                  return Marker(
                    point: LatLng(c.lat, c.lng),
                    width: selected ? 46 : 34,
                    height: selected ? 46 : 34,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedId = c.id),
                      child: _MapPin(color: color, selected: selected),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        // Attribution (OSM requires credit).
        const Positioned(
          right: 6,
          bottom: 4,
          child: Text('© OpenStreetMap',
              style: TextStyle(fontSize: 10, color: Colors.black54)),
        ),
        if (_selected case final sel?)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: _DetailCard(
              c: sel,
              ago: _ago(sel.createdAt),
              onClose: () => setState(() => _selectedId = null),
            ),
          ),
      ],
    );
  }
}

// ===========================================================================
// Small presentational widgets
// ===========================================================================

class _LiveDot extends StatefulWidget {
  const _LiveDot();
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_ctrl),
      child: const Icon(Icons.circle, size: 10, color: AppColors.resolved),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    this.filled = false,
  });
  final String label;
  final int value;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: filled ? color : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: filled ? color : Theme.of(context).dividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!filled)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 6),
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: filled
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: filled
                  ? Colors.white.withValues(alpha: 0.85)
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? color : Theme.of(context).dividerColor,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        statusLabel(status),
        style: TextStyle(
            color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

class _TeamBadge extends StatelessWidget {
  const _TeamBadge({required this.team});
  final String team;
  @override
  Widget build(BuildContext context) {
    final onVar = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(teamIcon(team), size: 15, color: onVar),
        const SizedBox(width: 4),
        Text(team,
            style: TextStyle(
                color: onVar, fontSize: 12.5, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.color, required this.selected});
  final Color color;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (selected)
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.22),
            ),
          ),
        Icon(Icons.location_on,
            color: color, size: selected ? 40 : 30),
        if (selected)
          const Positioned(
            top: 7,
            child: Icon(Icons.circle, color: Colors.white, size: 8),
          ),
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.c, required this.ago, required this.onClose});
  final Complaint c;
  final String ago;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(c.status);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(typeIcon(c.type), color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('CFX-${c.id.toString().padLeft(4, '0')}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(c.description,
              style: const TextStyle(fontSize: 14.5, height: 1.3)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _StatusPill(status: c.status),
              _TeamBadge(team: c.team),
              Text('${c.area}  ·  ${c.lat.toStringAsFixed(4)}, ${c.lng.toStringAsFixed(4)}',
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12.5)),
              Text(ago,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12.5)),
            ],
          ),
        ],
      ),
    );
  }
}
