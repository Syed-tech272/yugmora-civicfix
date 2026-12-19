// CivicFix — Operations Center (staff overview), ops-center styling.
import 'dart:async';
import 'dart:convert';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:web/web.dart' as web;

import '../theme/app_theme.dart';
import '../data/mock_data.dart';
import '../data/complaint_store.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key, this.onOpenMap, this.onOpenDepartments});
  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenDepartments;
  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  final _store = ComplaintStore.instance;
  List<Complaint> get _all => _store.items;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Live: rebuild when a new report is submitted anywhere in the app.
    _store.addListener(_onStore);
    // Keep the SLA / age labels ticking without wiping live data.
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  void _onStore() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _store.removeListener(_onStore);
    _timer?.cancel();
    super.dispose();
  }

  int get _open => _all.where((c) => c.status != 'resolved').length;
  int get _overdue => _all.where((c) => c.overdue).length;
  int get _unassigned =>
      _all.where((c) => !c.assigned && c.status != 'resolved').length;
  int get _recurring =>
      _all.where((c) => c.recurring && c.status != 'resolved').length;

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
                      Text(
                        'Operations Center',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        "Here's what's happening in your city today.",
                        style: TextStyle(color: AppColors.low),
                      ),
                    ],
                  ),
                ),
                _chip(Icons.calendar_today_rounded, date),
                const SizedBox(width: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: widget.onOpenDepartments,
                  child: Stack(
                    children: [
                      _chip(Icons.notifications_none_rounded, null),
                      if (_overdue + _recurring + _unassigned > 0)
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.overdue,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_overdue + _recurring + _unassigned}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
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
                return Column(
                  children: [list, const SizedBox(height: 16), map],
                );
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
              const Icon(
                Icons.notifications_active_rounded,
                color: AppColors.attn,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Needs attention',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.attn,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'ACTION REQUIRED',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final cards = [
                _attnCard(
                  Icons.warning_amber_rounded,
                  AppColors.overdue,
                  '$_overdue overdue',
                  'Past their SLA window — resolve first.',
                  'Resolve now',
                  widget.onOpenMap,
                ),
                _attnCard(
                  Icons.autorenew_rounded,
                  AppColors.recurring,
                  '$_recurring recurring',
                  'Fixed before, came back — chronic spot.',
                  'Investigate',
                  widget.onOpenMap,
                ),
                _attnCard(
                  Icons.person_add_alt_1_rounded,
                  AppColors.attn,
                  '$_unassigned unassigned',
                  'Needs an owner to start the clock.',
                  'Assign now',
                  widget.onOpenDepartments,
                ),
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
          Icon(
            typeIcon(c.type),
            size: 18,
            color: departmentColor(c.department),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        c.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    if (c.recurring) ...[
                      const SizedBox(width: 6),
                      _tag('RECURRING', AppColors.recurring),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${c.area} · ${c.reportsCount}× reported · ${c.assignee.isEmpty ? "Unassigned" : c.assignee}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.low, fontSize: 11.5),
                ),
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
            child: Text(
              reason,
              style: TextStyle(
                color: reasonColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _attnCard(
    IconData icon,
    Color color,
    String title,
    String body,
    String cta,
    VoidCallback? onTap,
  ) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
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
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.low,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                body,
                style: const TextStyle(
                  color: AppColors.low,
                  fontSize: 12.5,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: onTap ?? () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(cta),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- KPI row ---
  Widget _kpiRow() {
    final tiles = <Widget>[
      _Kpi(
        icon: Icons.description_outlined,
        label: 'Open issues',
        value: '$_open',
        trend: 'tap to see all',
        up: true,
        color: AppColors.brand,
        onTap: widget.onOpenDepartments,
      ),
      _Kpi(
        icon: Icons.schedule_rounded,
        label: 'Overdue',
        value: '$_overdue',
        trend: 'past SLA',
        up: true,
        color: AppColors.overdue,
        onTap: widget.onOpenDepartments,
      ),
      _Kpi(
        icon: Icons.person_add_alt_1_rounded,
        label: 'Unassigned',
        value: '$_unassigned',
        trend: 'need an owner',
        up: true,
        color: AppColors.unassigned,
        onTap: widget.onOpenDepartments,
      ),
      _Kpi(
        icon: Icons.bolt_rounded,
        label: 'Avg first response',
        value: '19 min',
        trend: 'within target',
        up: false,
        color: AppColors.inProgress,
      ),
      _Kpi(
        icon: Icons.verified_outlined,
        label: 'Avg resolution',
        value: '2h 40m',
        trend: 'within target',
        up: false,
        color: AppColors.resolved,
      ),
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
    // Sorted by time-to-SLA: most overdue first, then soonest due — so the
    // "overdue 35m / due in 20m / due in 40m" column reads top-to-bottom in order.
    final items = _all.where((c) => c.status != 'resolved').toList()
      ..sort((a, b) => a.dueInMinutes.compareTo(b.dueInMinutes));
    return _Panel(
      title: 'High-priority issues',
      trailing: _linkBtn('View all', widget.onOpenDepartments),
      child: Column(
        children: [
          for (final c in items.take(6)) _priorityRow(c),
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
                      child: Text(
                        c.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (c.recurring) ...[
                      const SizedBox(width: 6),
                      _tag('RECURRING', AppColors.recurring),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${c.area}  ·  ${c.assignee.isEmpty ? "Unassigned" : "Handled by ${c.assignee}"}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.assignee.isEmpty
                        ? AppColors.unassigned
                        : AppColors.low,
                    fontSize: 11.5,
                    fontWeight: c.assignee.isEmpty
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          _priorityPill(c.priority),
          const SizedBox(width: 8),
          Text(
            c.slaText,
            style: TextStyle(
              color: c.overdue ? AppColors.overdue : AppColors.low,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 10),
          _statusPill(c.status),
        ],
      ),
    );
  }

  // --- map card + legend ---
  Widget _mapCard() {
    return _Panel(
      title: 'Live map',
      trailing: _linkBtn('View full map', widget.onOpenMap),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 260,
              child: Stack(
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: const LatLng(17.42, 78.45),
                      initialZoom: 11,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                        userAgentPackageName: 'com.civicfix.app',
                      ),
                      MarkerLayer(
                        markers: _all.map((c) {
                          return Marker(
                            point: LatLng(c.lat, c.lng),
                            width: 140,
                            height: 40,
                            alignment: Alignment.topCenter,
                            child: _miniPin(c),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  // tap-to-open overlay
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(onTap: widget.onOpenMap),
                    ),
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
              for (final d in departments) _legend(departmentColor(d), d),
              _legend(AppColors.low, 'Resolved'),
            ],
          ),
        ],
      ),
    );
  }

  // Compact labeled map pin (dept colour + type + recurring ring).
  Widget _miniPin(Complaint c) {
    final col = c.status == 'resolved'
        ? AppColors.low
        : departmentColor(c.department);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: col,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: c.recurring ? AppColors.recurring : Colors.white,
              width: c.recurring ? 2 : 1.3,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (c.recurring) ...[
                const Icon(
                  Icons.autorenew_rounded,
                  size: 11,
                  color: Colors.white,
                ),
                const SizedBox(width: 2),
              ],
              Icon(typeIcon(c.type), size: 12, color: Colors.white),
              const SizedBox(width: 3),
              Text(
                typeLabel(c.type),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(width: 2, height: 7, color: col),
      ],
    );
  }

  Widget _linkBtn(String text, VoidCallback? onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: const TextStyle(
                color: AppColors.brandDark,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: AppColors.brandDark,
            ),
          ],
        ),
      ),
    );
  }

  // --- recent reports table ---
  // Flex columns so the table fills the whole panel width (no empty space on
  // the right). Sorted newest-first so the AGE column reads in order.
  static const List<int> _recentFlex = [32, 20, 20, 15, 14, 8];

  Widget _recentTable() {
    final rows = _all.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return _Panel(
      title: 'Recent reports',
      trailing: _linkBtn('View all', widget.onOpenDepartments),
      child: LayoutBuilder(
        builder: (context, c) {
          final narrow = c.maxWidth < 620;
          final table = SizedBox(
            width: narrow ? 620 : c.maxWidth,
            child: Column(
              children: [
                _recentHeader(),
                for (final x in rows.take(8)) _recentRow(x),
              ],
            ),
          );
          if (narrow) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: table,
            );
          }
          return table;
        },
      ),
    );
  }

  Widget _recentHeader() {
    const labels = [
      'ISSUE',
      'LOCATION',
      'CATEGORY',
      'STATUS',
      'PRIORITY',
      'AGE',
    ];
    const style = TextStyle(
      color: AppColors.low,
      fontWeight: FontWeight.w700,
      fontSize: 12,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              flex: _recentFlex[i],
              child: Text(labels[i], style: style),
            ),
        ],
      ),
    );
  }

  Widget _recentRow(Complaint c) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: _recentFlex[0],
            child: Row(
              children: [
                _thumb(c.photoUrl),
                if (c.recurring) ...[
                  const Icon(
                    Icons.autorenew_rounded,
                    size: 14,
                    color: AppColors.recurring,
                  ),
                  const SizedBox(width: 5),
                ],
                Expanded(
                  child: Text(
                    c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: _recentFlex[1],
            child: _mapsLink(c),
          ),
          Expanded(
            flex: _recentFlex[2],
            child: Row(
              children: [
                Icon(categoryIcon(c.category), size: 15, color: AppColors.low),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    c.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: _recentFlex[3],
            child: Align(
              alignment: Alignment.centerLeft,
              child: _statusDropdown(c),
            ),
          ),
          Expanded(flex: _recentFlex[4], child: _priorityPill(c.priority)),
          Expanded(
            flex: _recentFlex[5],
            child: Text(
              _age(c.createdAt),
              style: const TextStyle(color: AppColors.low, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  // --- small bits ---
  Widget _statusPill(String s) {
    final c = statusColor(s);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        statusLabel(s),
        style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 11.5),
      ),
    );
  }

  // Citizen's live photo as a small thumbnail; tap to open full size.
  // Accepts a data URI (data:image/...;base64,xxxx) or an https URL.
  Widget _thumb(String? url) {
    if (url == null || url.isEmpty) return const SizedBox.shrink();
    ImageProvider? provider;
    if (url.startsWith('data:image/')) {
      final i = url.indexOf(',');
      if (i != -1) {
        try {
          provider = MemoryImage(base64Decode(url.substring(i + 1)));
        } catch (_) {
          provider = null;
        }
      }
    } else if (url.startsWith('http')) {
      provider = NetworkImage(url);
    }
    if (provider == null) return const SizedBox.shrink();
    final img = provider;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => web.window.open(url, '_blank'),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: AppColors.line),
            image: DecorationImage(image: img, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }

  // Location cell as a clickable Google Maps link (opens at the pin).
  Widget _mapsLink(Complaint c) {
    final url = 'https://www.google.com/maps?q=${c.lat},${c.lng}';
    return InkWell(
      onTap: () => web.window.open(url, '_blank'),
      child: Row(
        children: [
          const Icon(Icons.place_outlined, size: 14, color: AppColors.brand),
          const SizedBox(width: 3),
          Expanded(
            child: Text(
              c.area,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.brand,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.brand,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Status as an editable dropdown; writes through to the store (and backend).
  static const List<String> _statusOptions = [
    'open',
    'pending',
    'in_progress',
    'resolved',
  ];

  Widget _statusDropdown(Complaint c) {
    final value = _statusOptions.contains(c.status) ? c.status : 'open';
    final col = statusColor(value);
    return Container(
      padding: const EdgeInsets.only(left: 9, right: 4),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          borderRadius: BorderRadius.circular(10),
          icon: Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: col),
          style: TextStyle(
            color: col,
            fontWeight: FontWeight.w700,
            fontSize: 11.5,
          ),
          dropdownColor: Colors.white,
          items: [
            for (final s in _statusOptions)
              DropdownMenuItem(
                value: s,
                child: Text(
                  statusLabel(s),
                  style: TextStyle(
                    color: statusColor(s),
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
          ],
          onChanged: (v) {
            if (v != null && v != c.status) {
              ComplaintStore.instance.setStatus(c, v);
            }
          },
        ),
      ),
    );
  }

  Widget _priorityPill(String p) {
    final c = priorityColor(p);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '${p[0].toUpperCase()}${p.substring(1)}',
          style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ],
    );
  }

  Widget _legend(Color c, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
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
            Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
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
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final n = DateTime.now();
    return '${days[n.weekday - 1]}, ${months[n.month - 1]} ${n.day}';
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.icon,
    required this.label,
    required this.value,
    required this.trend,
    required this.up,
    required this.color,
    this.onTap,
  });
  final IconData icon;
  final String label, value, trend;
  final bool up;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final tappable = onTap != null;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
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
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 17, color: color),
                  ),
                  const Spacer(),
                  if (tappable)
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.low,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.low,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  trend,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: tappable ? AppColors.brandDark : AppColors.low,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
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
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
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
