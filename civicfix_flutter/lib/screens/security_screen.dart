// CivicFix — staff "Security Wall". Shows blocked/flagged intrusion attempts
// live (polls the server every few seconds), so an operator can watch attacks
// get stopped in real time.
import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:civicfix_client/civicfix_client.dart' show SecurityEvent;

import '../theme/app_theme.dart';
import '../client.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});
  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  List<SecurityEvent> _events = [];
  bool _loading = true;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final list = await client.complaint.recentSecurityEvents(limit: 100);
      if (!mounted) return;
      setState(() {
        _events = list;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not reach the server.';
      });
    }
  }

  // Per-threat icon + colour + human label.
  static const _meta = <String, (IconData, Color, String)>{
    'bot_honeypot': (Icons.smart_toy_outlined, AppColors.recurring, 'Bot trap'),
    'bot_too_fast': (Icons.bolt_rounded, AppColors.recurring, 'Bot (too fast)'),
    'rate_ip': (Icons.lan_outlined, AppColors.high, 'IP flood blocked'),
    'rate_device': (Icons.devices_other_rounded, AppColors.high, 'Device flood'),
    'injection': (Icons.code_off_rounded, AppColors.unassigned, 'Code injection'),
    'too_long': (Icons.unfold_more_rounded, AppColors.attn, 'Oversized payload'),
    'bad_location': (Icons.wrong_location_outlined, AppColors.attn, 'Bad coordinates'),
  };

  (IconData, Color, String) _m(String r) =>
      _meta[r] ?? (Icons.shield_outlined, AppColors.open, r);

  String _ago(DateTime t) {
    final s = DateTime.now().difference(t).inSeconds;
    if (s < 5) return 'just now';
    if (s < 60) return '${s}s ago';
    final m = s ~/ 60;
    if (m < 60) return '${m}m ago';
    return '${m ~/ 60}h ago';
  }

  @override
  Widget build(BuildContext context) {
    final blocked = _events.where((e) => e.blocked).length;
    final ips = _events.map((e) => e.ip).toSet().length;
    return Container(
      color: AppColors.canvas,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _header(blocked, ips),
          const SizedBox(height: 18),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            _empty(Icons.cloud_off_rounded, _error!, '')
          else if (_events.isEmpty)
            _empty(
              Icons.verified_user_outlined,
              'No attacks detected yet',
              'All clear. Run an attack against the API and it will appear here within seconds.',
            )
          else
            ..._events.map(_row),
        ],
      ),
    );
  }

  Widget _header(int blocked, int ips) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.navyHover],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.brand,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.shield_rounded,
                color: AppColors.navy, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Security Wall',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 22)),
                const SizedBox(height: 3),
                Text(
                  'Live view of attacks the backend has stopped · auto-refreshes',
                  style: TextStyle(
                      color: const Color(0xFF93A4BF), fontSize: 12.5),
                ),
              ],
            ),
          ),
          _stat('$blocked', 'threats\nblocked', AppColors.brand),
          const SizedBox(width: 20),
          _stat('$ips', 'source\nIPs', Colors.white),
        ],
      ),
    );
  }

  Widget _stat(String value, String label, Color c) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: c, fontWeight: FontWeight.w800, fontSize: 28)),
        Text(label,
            textAlign: TextAlign.center,
            style:
                const TextStyle(color: Color(0xFF93A4BF), fontSize: 10.5, height: 1.2)),
      ],
    );
  }

  Widget _row(SecurityEvent e) {
    final (icon, color, label) = _m(e.reason);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(label,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5)),
                    ),
                    const SizedBox(width: 8),
                    if (e.blocked)
                      const Row(children: [
                        Icon(Icons.block_rounded, size: 13, color: AppColors.high),
                        SizedBox(width: 3),
                        Text('BLOCKED',
                            style: TextStyle(
                                color: AppColors.high,
                                fontWeight: FontWeight.w800,
                                fontSize: 10.5,
                                letterSpacing: 0.4)),
                      ]),
                  ],
                ),
                const SizedBox(height: 5),
                Text(e.message,
                    style: const TextStyle(
                        fontSize: 13.5, color: Color(0xFF1F2937))),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.lan_outlined, size: 13, color: AppColors.low),
                    const SizedBox(width: 4),
                    SelectableText(
                      e.ip,
                      style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: AppColors.open,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(_ago(e.createdAt),
              style: const TextStyle(color: AppColors.low, fontSize: 11.5)),
        ],
      ),
    );
  }

  Widget _empty(IconData icon, String title, String sub) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 54, horizontal: 24),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(icon, size: 52, color: AppColors.resolved),
          const SizedBox(height: 14),
          Text(title,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1F2937))),
          if (sub.isNotEmpty) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: 420,
              child: Text(sub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.low, fontSize: 13, height: 1.4)),
            ),
          ],
        ],
      ),
    );
  }
}
