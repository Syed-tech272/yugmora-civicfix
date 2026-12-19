// CivicFix — full-screen Live Map of all complaints, with a public heat view.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';
import '../data/mock_data.dart';
import '../data/complaint_store.dart';

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});
  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  bool _heat = false; // false = pins, true = heat map
  bool _satellite = true; // true = realistic satellite imagery, false = street

  @override
  Widget build(BuildContext context) {
    final all = ComplaintStore.instance.items;

    return Container(
      color: AppColors.canvas,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, bc) {
              final title = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Live Map', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 2),
                Text(
                    _heat
                        ? 'Heat view — the brighter the glow, the more reports from that spot.'
                        : 'Every open report across the city, in real time.',
                    style: const TextStyle(color: AppColors.low)),
              ]);
              if (bc.maxWidth < 720) {
                // Mobile: title on top, toggles scroll horizontally below.
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  title,
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [_baseToggle(), const SizedBox(width: 10), _toggle()]),
                  ),
                ]);
              }
              return Row(children: [
                Expanded(child: title),
                _baseToggle(),
                const SizedBox(width: 10),
                _toggle(),
              ]);
            },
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
                          urlTemplate: _satellite
                              ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                              : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.civicfix.app',
                        ),
                        // Street names overlay on top of satellite imagery.
                        if (_satellite)
                          TileLayer(
                            urlTemplate:
                                'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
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
                              return Marker(
                                point: LatLng(c.lat, c.lng),
                                width: 150,
                                height: 46,
                                alignment: Alignment.topCenter,
                                child: _pinChip(c),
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
                                for (final d in departments) _legend(departmentColor(d), d),
                                _legend(AppColors.low, 'Resolved'),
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

  // A labeled map pin: a department-coloured chip (icon + short issue name)
  // over a small pointer, so anyone can read "Drainage", "Pothole", etc. at a glance.
  Widget _pinChip(Complaint c) {
    final col = departmentColor(c.department);
    final resolved = c.status == 'resolved';
    final chipColor = resolved ? AppColors.low : col;
    final label = typeLabel(c.type);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: chipColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: c.recurring ? AppColors.recurring : Colors.white,
                width: c.recurring ? 2.5 : 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (c.recurring) ...[
                const Icon(Icons.autorenew_rounded, size: 13, color: Colors.white),
                const SizedBox(width: 3),
              ],
              Icon(typeIcon(c.type), size: 14, color: Colors.white),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ),
              if (c.reportsCount > 1) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('×${c.reportsCount}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10)),
                ),
              ],
            ],
          ),
        ),
        // pointer
        Container(
          width: 2.5,
          height: 10,
          color: chipColor,
        ),
      ],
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

  Widget _baseToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(children: [
        _toggleBtn('Satellite', Icons.satellite_alt_rounded, _satellite, () => setState(() => _satellite = true)),
        _toggleBtn('Street', Icons.map_rounded, !_satellite, () => setState(() => _satellite = false)),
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
