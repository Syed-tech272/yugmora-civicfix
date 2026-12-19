// CivicFix — Departments view. One queue per city department, sorted by risk.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../data/mock_data.dart';
import '../data/complaint_store.dart';

class DepartmentsScreen extends StatelessWidget {
  const DepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final all = ComplaintStore.instance.items;
    return Container(
      color: AppColors.canvas,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Departments', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 2),
            const Text('Each complaint is auto-routed to one of four city departments.',
                style: TextStyle(color: AppColors.low)),
            const SizedBox(height: 18),
            LayoutBuilder(builder: (context, c) {
              final perRow = c.maxWidth > 1150 ? 2 : 1;
              const gap = 16.0;
              final w = (c.maxWidth - gap * (perRow - 1)) / perRow;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final d in departments)
                    SizedBox(width: w, child: _deptCard(d, all)),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _deptCard(String dept, List<Complaint> all) {
    final items = all.where((c) => c.department == dept).toList()
      ..sort((a, b) => b.riskScore.compareTo(a.riskScore));
    final open = items.where((c) => c.status != 'resolved').length;
    final overdue = items.where((c) => c.overdue).length;
    final color = departmentColor(dept);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(11)),
            child: Icon(departmentIcon(dept), color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(dept, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 2),
              Text('$open open · $overdue overdue',
                  style: const TextStyle(color: AppColors.low, fontSize: 12.5)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
            child: Text('${items.length} total',
                style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ]),
        const Divider(height: 24),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No complaints in this department right now.',
                style: TextStyle(color: AppColors.low, fontSize: 13)),
          )
        else
          for (final c in items.take(4)) _row(c, color),
      ]),
    );
  }

  Widget _row(Complaint c, Color color) {
    final sc = statusColor(c.status);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
              color: sc.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(9)),
          child: Icon(typeIcon(c.type), color: sc, size: 17),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
            const SizedBox(height: 2),
            Row(children: [
              Text(c.area, style: const TextStyle(color: AppColors.low, fontSize: 11.5)),
              if (c.reportsCount > 1) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                      color: AppColors.unassigned.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999)),
                  child: Text('${c.reportsCount}× reported',
                      style: const TextStyle(
                          color: AppColors.unassigned, fontSize: 10.5, fontWeight: FontWeight.w700)),
                ),
              ],
            ]),
          ]),
        ),
        _riskPill(c),
      ]),
    );
  }

  Widget _riskPill(Complaint c) {
    final col = c.riskScore >= 70
        ? AppColors.overdue
        : c.riskScore >= 45
            ? AppColors.high
            : c.riskScore >= 25
                ? AppColors.medium
                : AppColors.low;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: col.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.speed_rounded, size: 13, color: col),
        const SizedBox(width: 4),
        Text('${c.riskScore}',
            style: TextStyle(
                color: col,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
  }
}
