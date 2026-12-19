// CivicFix — Analytics (city-wide insight for officials). Dependency-free charts.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../data/mock_data.dart';
import '../data/complaint_store.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final all = ComplaintStore.instance.items;
    final total = all.length;
    final resolved = all.where((c) => c.status == 'resolved').length;
    final merged = all.fold<int>(0, (s, c) => s + (c.reportsCount - 1));
    final people = all.fold<int>(0, (s, c) => s + c.affectedPeople);

    return Container(
      color: AppColors.canvas,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Analytics', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 2),
            const Text('Patterns across the city — not just a list of complaints.',
                style: TextStyle(color: AppColors.low)),
            const SizedBox(height: 18),

            // KPI row
            _kpis([
              _K('Total complaints', '$total', Icons.inbox_rounded, AppColors.brand),
              _K('Resolved', '${(resolved / total * 100).round()}%',
                  Icons.verified_rounded, AppColors.resolved),
              _K('Duplicates merged', '$merged', Icons.merge_rounded, AppColors.unassigned),
              _K('People affected', _compact(people), Icons.groups_rounded, AppColors.overdue),
            ]),
            const SizedBox(height: 16),

            // Two columns: dept load + hotspots
            LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth > 900;
              final left = _deptCard(all);
              final right = _hotspotCard(all);
              if (wide) {
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 6, child: left),
                  const SizedBox(width: 16),
                  Expanded(flex: 4, child: right),
                ]);
              }
              return Column(children: [left, const SizedBox(height: 16), right]);
            }),
            const SizedBox(height: 16),

            LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth > 900;
              final left = _statusCard(all);
              final right = _priorityCard(all);
              if (wide) {
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: left),
                  const SizedBox(width: 16),
                  Expanded(child: right),
                ]);
              }
              return Column(children: [left, const SizedBox(height: 16), right]);
            }),
            const SizedBox(height: 16),

            _trendCard(all),
            const SizedBox(height: 16),

            _resolvedCard(all),
          ],
        ),
      ),
    );
  }

  // ---- KPI tiles ----
  Widget _kpis(List<_K> items) {
    return LayoutBuilder(builder: (context, c) {
      final perRow = c.maxWidth > 820 ? 4 : (c.maxWidth > 520 ? 2 : 1);
      const gap = 12.0;
      final w = (c.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final k in items) SizedBox(width: w, child: _kpiTile(k))],
      );
    });
  }

  Widget _kpiTile(_K k) => Container(
        padding: const EdgeInsets.all(16),
        decoration: _box,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
                color: k.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(k.icon, size: 17, color: k.color),
          ),
          const SizedBox(height: 12),
          Text(k.value,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()])),
          const SizedBox(height: 2),
          Text(k.label,
              style: const TextStyle(
                  color: AppColors.low, fontSize: 12.5, fontWeight: FontWeight.w600)),
        ]),
      );

  // ---- Department load (horizontal bars) ----
  Widget _deptCard(List<Complaint> all) {
    final counts = {for (final d in departments) d: all.where((c) => c.department == d).length};
    final maxV = (counts.values.isEmpty ? 1 : counts.values.reduce((a, b) => a > b ? a : b)).clamp(1, 999);
    return _Panel(
      title: 'Workload by department',
      subtitle: 'Which team is carrying the most right now',
      child: Column(children: [
        for (final d in departments) ...[
          _barRow(
            label: d,
            value: counts[d] ?? 0,
            fraction: (counts[d] ?? 0) / maxV,
            color: departmentColor(d),
            icon: departmentIcon(d),
          ),
          const SizedBox(height: 12),
        ],
      ]),
    );
  }

  Widget _barRow({
    required String label,
    required int value,
    required double fraction,
    required Color color,
    required IconData icon,
  }) {
    return Row(children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 10),
      SizedBox(
        width: 150,
        child: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 12,
            color: color.withValues(alpha: 0.14),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: fraction.clamp(0.02, 1.0),
              child: Container(color: color),
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      SizedBox(
        width: 26,
        child: Text('$value',
            textAlign: TextAlign.right,
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()])),
      ),
    ]);
  }

  // ---- Hotspots (top areas) ----
  Widget _hotspotCard(List<Complaint> all) {
    final byArea = <String, int>{};
    for (final c in all) {
      byArea[c.area] = (byArea[c.area] ?? 0) + c.reportsCount;
    }
    final sorted = byArea.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(5).toList();
    final maxV = top.isEmpty ? 1 : top.first.value;
    return _Panel(
      title: 'Complaint hotspots',
      subtitle: 'Most-reported areas (feeds the public heat map)',
      child: Column(children: [
        for (final e in top) ...[
          Row(children: [
            const Icon(Icons.place_rounded, size: 16, color: AppColors.overdue),
            const SizedBox(width: 8),
            SizedBox(
              width: 110,
              child: Text(e.key,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 10,
                  color: AppColors.overdue.withValues(alpha: 0.12),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (e.value / maxV).clamp(0.04, 1.0),
                    child: Container(color: AppColors.overdue),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('${e.value}',
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()])),
          ]),
          const SizedBox(height: 12),
        ],
      ]),
    );
  }

  // ---- Status donut-ish (stacked bar) ----
  Widget _statusCard(List<Complaint> all) {
    int cnt(String s) => all.where((c) => c.status == s).length;
    final seg = [
      _Seg('Open', cnt('open'), AppColors.open),
      _Seg('In progress', cnt('in_progress'), AppColors.inProgress),
      _Seg('Resolved', cnt('resolved'), AppColors.resolved),
    ];
    final total = seg.fold<int>(0, (s, e) => s + e.value).clamp(1, 9999);
    return _Panel(
      title: 'Status mix',
      subtitle: 'Where everything stands',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Row(
            children: [
              for (final s in seg)
                Expanded(
                  flex: (s.value * 100 / total).round().clamp(1, 100),
                  child: Container(height: 16, color: s.color),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final s in seg) ...[
          Row(children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Expanded(child: Text(s.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
            Text('${s.value}',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontFeatures: [FontFeature.tabularFigures()])),
          ]),
          const SizedBox(height: 8),
        ],
      ]),
    );
  }

  // ---- Priority / risk breakdown ----
  Widget _priorityCard(List<Complaint> all) {
    int cnt(String p) => all.where((c) => c.priority == p).length;
    final seg = [
      _Seg('High', cnt('high'), AppColors.high),
      _Seg('Medium', cnt('medium'), AppColors.medium),
      _Seg('Low', cnt('low'), AppColors.low),
    ];
    final maxV = seg.map((e) => e.value).fold<int>(1, (a, b) => a > b ? a : b);
    return _Panel(
      title: 'Risk / priority',
      subtitle: 'Triaged by severity, reach and repeat reports',
      child: Column(children: [
        for (final s in seg) ...[
          _barRow(label: s.label, value: s.value, fraction: s.value / maxV, color: s.color, icon: Icons.flag_rounded),
          const SizedBox(height: 12),
        ],
      ]),
    );
  }

  // ---- 7-day trend (simple column sparkline) ----
  Widget _trendCard(List<Complaint> all) {
    // synthetic 7-day inflow for the demo
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final vals = [5, 8, 6, 11, 9, 14, 12];
    final maxV = vals.reduce((a, b) => a > b ? a : b);
    return _Panel(
      title: 'Complaints this week',
      subtitle: 'New reports received per day',
      child: SizedBox(
        height: 140,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < days.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${vals[i]}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 90 * (vals[i] / maxV),
                          color: AppColors.brand,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(days[i], style: const TextStyle(fontSize: 11, color: AppColors.low)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---- Resolved cases table ----
  Widget _resolvedCard(List<Complaint> all) {
    final resolved = all.where((c) => c.status == 'resolved').toList();
    return _Panel(
      title: 'Recently resolved',
      subtitle: 'Closed cases — proof of work done',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 28,
          headingRowHeight: 40,
          dataRowMinHeight: 44,
          dataRowMaxHeight: 52,
          headingTextStyle:
              const TextStyle(color: AppColors.low, fontWeight: FontWeight.w700, fontSize: 12),
          columns: const [
            DataColumn(label: Text('ISSUE')),
            DataColumn(label: Text('DEPARTMENT')),
            DataColumn(label: Text('AREA')),
            DataColumn(label: Text('REPORTS')),
            DataColumn(label: Text('STATUS')),
          ],
          rows: [
            for (final c in resolved)
              DataRow(cells: [
                DataCell(Text(c.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                DataCell(Row(children: [
                  Icon(departmentIcon(c.department), size: 15, color: departmentColor(c.department)),
                  const SizedBox(width: 6),
                  Text(c.department),
                ])),
                DataCell(Text(c.area)),
                DataCell(Text('${c.reportsCount}')),
                DataCell(Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                      color: AppColors.resolved.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999)),
                  child: const Text('Resolved',
                      style: TextStyle(
                          color: AppColors.resolved, fontWeight: FontWeight.w700, fontSize: 11.5)),
                )),
              ]),
          ],
        ),
      ),
    );
  }

  static String _compact(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }

  static const _box = BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.all(Radius.circular(16)),
    border: Border.fromBorderSide(BorderSide(color: AppColors.line)),
  );
}

class _K {
  final String label, value;
  final IconData icon;
  final Color color;
  _K(this.label, this.value, this.icon, this.color);
}

class _Seg {
  final String label;
  final int value;
  final Color color;
  _Seg(this.label, this.value, this.color);
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: const TextStyle(color: AppColors.low, fontSize: 12.5)),
        ],
        const SizedBox(height: 14),
        child,
      ]),
    );
  }
}
