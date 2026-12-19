// CivicFix — Operations Center (staff overview), ops-center styling.
import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';
import '../data/mock_data.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});
  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  List<Complaint> _all = demoComplaints();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => _all = demoComplaints());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _open => _all.where((c) => c.status != 'resolved').length;
  int get _overdue => _all.where((c) => c.overdue).length;
  int get _unassigned => _all.where((c) => !c.assigned && c.status != 'resolved').length;
  int get _recurring => _all.where((c) => c.recurring && c.status != 'resolved').length;

  /// The worst live items a supervisor should act on now, worst first.
  List<Complaint> get _attentionList {
    final list = _all.where((c) => c.needsAttention).toList()
      ..sort((a, b) => b.riskScore.compareTo(a.riskScore));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final date = _todayLabel();
    return Container(
      color: AppColors.canvas,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Operations Center',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 2),
                      const Text("Here's what's happening in your city today.",
                          style: TextStyle(color: AppColors.low)),
                    ],
                  ),
                ),
                _chip(Icons.calendar_today_rounded, date),
                const SizedBox(width: 10),
                Stack(
                  children: [
                    _chip(Icons.notifications_none_rounded, null),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                            color: AppColors.overdue, shape: BoxShape.circle),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            _attentionBanner(),
            const SizedBox(height: 16),
            _kpiRow(),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth > 900;
                final list = _priorityCard();
                final map = _mapCard();
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: list),
                      const SizedBox(width: 16),
                      Expanded(flex: 5, child: map),
                    ],
                  );
                }
                return Column(children: [list, const SizedBox(height: 16), map]);
              },
            ),
            const SizedBox(height: 16),
            _recentTable(),
          ],
        ),
      ),
    );
  }

  // --- Needs Attention banner ---
  Widget _attentionBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.attnBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.attnLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notifications_active_rounded, color: AppColors.attn, size: 20),
              const SizedBox(width: 8),
              const Text('Needs attention',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: AppColors.attn, borderRadius: BorderRadius.circular(999)),
                child: const Text('ACTION REQUIRED',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final cards = [
                _attnCard(Icons.warning_amber_rounded, AppColors.overdue,
                    '$_overdue overdue', 'Past their SLA window — resolve first.', 'Resolve now'),
                _attnCard(Icons.autorenew_rounded, AppColors.recurring,
                    '$_recurring recurring', 'Fixed before, came back — chronic spot.', 'Investigate'),
                _attnCard(Icons.person_add_alt_1_rounded, AppColors.attn,
                    '$_unassigned unassigned', 'Needs an owner to start the clock.', 'Assign now'),
              ];
              if (c.maxWidth > 760) {
                return Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      Expanded(child: cards[i]),
                      if (i < cards.length - 1) const SizedBox(width: 12),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    cards[i],
                    if (i < cards.length - 1) const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          _attentionList.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  children: [
                    for (final c in _attentionList.take(4)) _attentionRow(c),
                  ],
                ),
        ],
      ),
    );
  }

  // One row in the "needs attention now" list: issue + why + jump action.
  Widget _attentionRow(Complaint c) {
    final reason = c.attentionReason;
    final reasonColor = c.recurring
        ? AppColors.recurring
        : (c.overdue ? AppColors.overdue : AppColors.attn);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Icon(typeIcon(c.type), size: 18, color: departmentColor(c.department)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(c.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    ),
                    if (c.recurring) ...[
                      const SizedBox(width: 6),
                      _tag('RECURRING', AppColors.recurring),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text('${c.area} · ${c.reportsCount}× reported',
                    style: const TextStyle(color: AppColors.low, fontSize: 11.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: reasonColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(reason,
                style: TextStyle(color: reasonColor, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(5)),
      child: Text(text,
          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
    );
  }

  Widget _attnCard(IconData icon, Color color, String title, String body, String cta) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: AppColors.low, fontSize: 12.5, height: 1.3)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              child: Text(cta),
            ),
          ),
        ],
      ),
    );
  }

  // --- KPI row ---
  Widget _kpiRow() {
    final tiles = <Widget>[
      _Kpi(icon: Icons.description_outlined, label: 'Open issues', value: '$_open', trend: '8% vs last week', up: true, color: AppColors.brand),
      _Kpi(icon: Icons.schedule_rounded, label: 'Overdue', value: '$_overdue', trend: '15% vs last week', up: true, color: AppColors.overdue),
      _Kpi(icon: Icons.person_add_alt_1_rounded, label: 'Unassigned', value: '$_unassigned', trend: '20% vs last week', up: true, color: AppColors.unassigned),
      _Kpi(icon: Icons.bolt_rounded, label: 'Avg response', value: '10h 24m', trend: '5% vs last week', up: false, color: AppColors.inProgress),
      _Kpi(icon: Icons.verified_outlined, label: 'Avg resolution', value: '18h 42m', trend: '7% vs last week', up: false, color: AppColors.resolved),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final perRow = c.maxWidth > 1100 ? 5 : (c.maxWidth > 720 ? 3 : 2);
        final gap = 12.0;
        final w = (c.maxWidth - gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final t in tiles) SizedBox(width: w, child: t)],
        );
      },
    );
  }

  // --- high-priority list ---
  Widget _priorityCard() {
    final items = _all.where((c) => c.priority == 'high' || c.status != 'resolved').take(5).toList();
    return _Panel(
      title: 'High-priority issues',
      trailing: const Text('View all', style: TextStyle(color: AppColors.brandDark, fontWeight: FontWeight.w600, fontSize: 13)),
      child: Column(
        children: [
          for (final c in items) _priorityRow(c),
        ],
      ),
    );
  }

  Widget _priorityRow(Complaint c) {
    final sc = statusColor(c.status);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: sc.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(typeIcon(c.type), color: sc, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                    if (c.recurring) ...[
                      const SizedBox(width: 6),
                      _tag('RECURRING', AppColors.recurring),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text('${c.lat.toStringAsFixed(4)}, ${c.lng.toStringAsFixed(4)}',
                    style: const TextStyle(color: AppColors.low, fontSize: 11.5)),
              ],
            ),
          ),
          _priorityPill(c.priority),
          const SizedBox(width: 8),
          Text(c.overdue ? 'overdue' : '${c.hoursLeft}h left',
              style: TextStyle(
                  color: c.overdue ? AppColors.overdue : AppColors.low,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 10),
          _statusPill(c.status),
        ],
      ),
    );
  }

  // --- map card + legend ---
  Widget _mapCard() {
    int cnt(String s) => _all.where((c) => c.status == s).length;
    return _Panel(
      title: 'Live map',
      trailing: const Text('View full map', style: TextStyle(color: AppColors.brandDark, fontWeight: FontWeight.w600, fontSize: 13)),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 260,
              child: FlutterMap(
                options: MapOptions(initialCenter: const LatLng(17.42, 78.45), initialZoom: 11),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.civicfix.app',
                  ),
                  MarkerLayer(
                    markers: _all.map((c) {
                      final col = c.assigned ? statusColor(c.status) : AppColors.unassigned;
                      return Marker(
                        point: LatLng(c.lat, c.lng),
                        width: 30,
                        height: 30,
                        child: Icon(Icons.location_on, color: col, size: 30),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _legend(AppColors.open, '${cnt('open')} Open'),
              _legend(AppColors.inProgress, '${cnt('in_progress')} In progress'),
              _legend(AppColors.unassigned, '$_unassigned Unassigned'),
              _legend(AppColors.resolved, '${cnt('resolved')} Resolved'),
            ],
          ),
        ],
      ),
    );
  }

  // --- recent reports table ---
  Widget _recentTable() {
    return _Panel(
      title: 'Recent reports',
      trailing: const Text('View all', style: TextStyle(color: AppColors.brandDark, fontWeight: FontWeight.w600, fontSize: 13)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 28,
          headingRowHeight: 40,
          dataRowMinHeight: 44,
          dataRowMaxHeight: 52,
          headingTextStyle: const TextStyle(
              color: AppColors.low, fontWeight: FontWeight.w700, fontSize: 12),
          columns: const [
            DataColumn(label: Text('ISSUE')),
            DataColumn(label: Text('LOCATION')),
            DataColumn(label: Text('CATEGORY')),
            DataColumn(label: Text('STATUS')),
            DataColumn(label: Text('PRIORITY')),
            DataColumn(label: Text('AGE')),
          ],
          rows: [
            for (final c in _all)
              DataRow(cells: [
                DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                  if (c.recurring) ...[
                    const Icon(Icons.autorenew_rounded, size: 14, color: AppColors.recurring),
                    const SizedBox(width: 5),
                  ],
                  Text(c.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                ])),
                DataCell(Text(c.area)),
                DataCell(Row(children: [
                  Icon(categoryIcon(c.category), size: 15, color: AppColors.low),
                  const SizedBox(width: 6),
                  Text(c.category),
                ])),
                DataCell(_statusPill(c.status)),
                DataCell(_priorityPill(c.priority)),
                DataCell(Text(_age(c.createdAt), style: const TextStyle(color: AppColors.low))),
              ]),
          ],
        ),
      ),
    );
  }

  // --- small bits ---
  Widget _statusPill(String s) {
    final c = statusColor(s);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
      child: Text(statusLabel(s), style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 11.5)),
    );
  }

  Widget _priorityPill(String p) {
    final c = priorityColor(p);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text('${p[0].toUpperCase()}${p.substring(1)}',
            style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
      ],
    );
  }

  Widget _legend(Color c, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _chip(IconData icon, String? text) {
    return Container(
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: text == null ? 10 : 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.low),
          if (text != null) ...[
            const SizedBox(width: 8),
            Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ],
      ),
    );
  }

  String _age(DateTime d) {
    final m = DateTime.now().difference(d).inMinutes;
    if (m < 60) return '${m}m';
    if (m < 60 * 24) return '${(m / 60).floor()}h';
    return '${(m / 60 / 24).floor()}d';
  }

  String _todayLabel() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final n = DateTime.now();
    return '${days[n.weekday - 1]}, ${months[n.month - 1]} ${n.day}';
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.icon, required this.label, required this.value, required this.trend, required this.up, required this.color});
  final IconData icon;
  final String label, value, trend;
  final bool up;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 17, color: color),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(value,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()])),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppColors.low, fontSize: 12.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(up ? Icons.north_east_rounded : Icons.south_east_rounded,
                  size: 13, color: up ? AppColors.overdue : AppColors.resolved),
              const SizedBox(width: 3),
              Flexible(
                child: Text(trend,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11.5,
                        color: up ? AppColors.overdue : AppColors.resolved,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
