// CivicFix — app shell with a labelled navy sidebar (ops-center layout).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../screens/report_screen.dart';
import '../screens/overview_screen.dart';
import '../screens/live_map_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/departments_screen.dart';

enum Section { overview, report, map, complaints, departments, analytics, help }

class _NavItem {
  final Section section;
  final IconData icon;
  final String label;
  const _NavItem(this.section, this.icon, this.label);
}

const _navItems = <_NavItem>[
  _NavItem(Section.overview, Icons.grid_view_rounded, 'Overview'),
  _NavItem(Section.report, Icons.add_circle_outline_rounded, 'Report an Issue'),
  _NavItem(Section.map, Icons.location_on_outlined, 'Live Map'),
  _NavItem(Section.complaints, Icons.layers_outlined, 'My Complaints'),
  _NavItem(Section.departments, Icons.apartment_outlined, 'Departments'),
  _NavItem(Section.analytics, Icons.bar_chart_rounded, 'Analytics'),
  _NavItem(Section.help, Icons.help_outline_rounded, 'Help & Support'),
];

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initial = Section.report});
  final Section initial;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late Section _section = widget.initial;

  void _select(Section s, {bool fromDrawer = false}) {
    setState(() => _section = s);
    if (fromDrawer) Navigator.of(context).maybePop();
  }

  String get _title {
    switch (_section) {
      case Section.overview:
        return 'Overview';
      case Section.report:
        return 'Report an Issue';
      case Section.map:
        return 'Live Map';
      case Section.complaints:
        return 'My Complaints';
      case Section.departments:
        return 'Departments';
      case Section.analytics:
        return 'Analytics';
      case Section.help:
        return 'Help & Support';
    }
  }

  Widget _content() {
    switch (_section) {
      case Section.overview:
        return const OverviewScreen();
      case Section.report:
        return ReportScreen(onGoToOverview: () => _select(Section.overview));
      case Section.map:
        return const LiveMapScreen();
      case Section.analytics:
        return const AnalyticsScreen();
      case Section.departments:
        return const DepartmentsScreen();
      default:
        return _ComingSoon(title: _title);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 1000;
    if (wide) {
      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Sidebar(current: _section, onSelect: (s) => _select(s)),
            Expanded(child: _content()),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      drawer: Drawer(
        backgroundColor: AppColors.navy,
        child: _Sidebar(
          current: _section,
          onSelect: (s) => _select(s, fromDrawer: true),
        ),
      ),
      body: _content(),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.current, required this.onSelect});
  final Section current;
  final ValueChanged<Section> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 252,
      color: AppColors.navy,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.brand,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.location_city_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('CivicFix',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 19)),
                      Text('City Complaint Router',
                          style: TextStyle(
                              color: Color(0xFF93A4BF), fontSize: 11.5)),
                    ],
                  ),
                ],
              ),
            ),
            // Nav
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final item in _navItems)
                    _NavTile(
                      item: item,
                      selected: item.section == current,
                      onTap: () => onSelect(item.section),
                    ),
                ],
              ),
            ),
            // Footer tagline
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Row(
                children: const [
                  Icon(Icons.eco_rounded, color: AppColors.resolved, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text('Together for a cleaner, safer city',
                        style: TextStyle(
                            color: Color(0xFF93A4BF),
                            fontSize: 12,
                            height: 1.3)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.selected, required this.onTap});
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? AppColors.brand : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(item.icon,
                    size: 20,
                    color: selected ? AppColors.navy : const Color(0xFFAEBAD0)),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: TextStyle(
                    color: selected ? AppColors.navy : const Color(0xFFD4DCEA),
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.construction_rounded, size: 48, color: AppColors.low),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          const Text('This section is part of the full build.',
              style: TextStyle(color: AppColors.low)),
        ],
      ),
    );
  }
}
