// CivicFix — full-screen Live Map of all complaints, with a public heat view.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';
import '../data/mock_data.dart';

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});
  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  bool _heat = false; // false = pins, true = heat map

  @override
  Widget build(BuildContext context) {
    final all = demoComplaints();
    int cnt(String s) => all.where((c) => c.status == s).length;
    final unassigned = all.where((c) => !c.assigned && c.status != 'resolved').length;

    return Container(
      color: AppColors.canvas,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Live Map', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                      _heat
                          ? 'Heat view — the brighter the glow, the more reports from that spot.'
                          : 'Every open report across the city, in real time.',
                      style: const TextStyle(color: AppColors.low)),
                ]),
              ),
              _toggle(),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: const LatLng(17.42, 78.45),
                        initialZoom: 11.5,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.civicfix.app',
                        ),
                        if (_heat)
                          CircleLayer(
                            circles: [
                              // layered translucent circles → glow at hotspots
                              for (final c in all)
                                CircleMarker(
                                  point: LatLng(c.lat, c.lng),
                                  radius: 14 + c.reportsCount * 5.0,
                                  color: _heatColor(c.reportsCount).withValues(alpha: 0.35),
                                  borderStrokeWidth: 0,
                                ),
                            ],
                          )
                        else
                          MarkerLayer(
                            markers: all.map((c) {
                              final col =
                                  c.assigned ? statusColor(c.status) : AppColors.unassigned;
                              return Marker(
                                point: LatLng(c.lat, c.lng),
                                width: 34,
                                height: 34,
                                child: Icon(Icons.location_on, color: col, size: 34),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: _heat
                          ? Row(mainAxisSize: MainAxisSize.min, children: [
                              _legend(_heatColor(1), 'Few'),
                              const SizedBox(width: 14),
                              _legend(_heatColor(5), 'Several'),
                              const SizedBox(width: 14),
                              _legend(_heatColor(9), 'Many reports'),
                            ])
                          : Wrap(
                              spacing: 14,
                              runSpacing: 6,
                              children: [
                                _legend(AppColors.open, '${cnt('open')} Open'),
                                _legend(AppColors.inProgress, '${cnt('in_progress')} In progress'),
                                _legend(AppColors.unassigned, '$unassigned Unassigned'),
                                _legend(AppColors.resolved, '${cnt('resolved')} Resolved'),
                              ],
                            ),
                    ),
                  ),
                  const Positioned(
                    right: 8,
                    bottom: 6,
                    child: Text('© OpenStreetMap',
                        style: TextStyle(fontSize: 10, color: Colors.black54)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(children: [
        _toggleBtn('Pins', Icons.location_on_rounded, !_heat, () => setState(() => _heat = false)),
        _toggleBtn('Heat', Icons.local_fire_department_rounded, _heat, () => setState(() => _heat = true)),
      ]),
    );
  }

  Widget _toggleBtn(String label, IconData icon, bool on, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: on ? AppColors.brand : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(children: [
          Icon(icon, size: 16, color: on ? AppColors.navy : AppColors.low),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: on ? AppColors.navy : AppColors.low,
                  fontWeight: FontWeight.w700,
                  fontSize: 13)),
        ]),
      ),
    );
  }

  // yellow → orange → red as reports pile up
  Color _heatColor(int reports) {
    if (reports >= 7) return const Color(0xFFDC2626); // red
    if (reports >= 4) return const Color(0xFFEA580C); // orange
    if (reports >= 2) return const Color(0xFFF59E0B); // amber
    return const Color(0xFFFACC15); // yellow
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
}
