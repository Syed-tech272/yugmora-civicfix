// CivicFix — full-screen Live Map of all complaints.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';
import '../data/mock_data.dart';

class LiveMapScreen extends StatelessWidget {
  const LiveMapScreen({super.key});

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
          Text('Live Map', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 2),
          const Text('Every open report across the city, in real time.',
              style: TextStyle(color: AppColors.low)),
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
                        MarkerLayer(
                          markers: all.map((c) {
                            final col = c.assigned ? statusColor(c.status) : AppColors.unassigned;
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
                      child: Wrap(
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
