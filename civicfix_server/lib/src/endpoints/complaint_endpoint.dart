import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Handles citizen complaints: validation, abuse protection, duplicate merging,
/// risk-based triage, department routing, and the n8n hand-off.
class ComplaintEndpoint extends Endpoint {
  // ---------------------------------------------------------------------------
  // Security layer 1 — simple in-memory rate limiter.
  // Keyed by a client-supplied deviceId (the app sends one); unknown devices
  // share a coarse bucket so a flood still gets throttled. Protects the insert
  // path and the downstream AI call from spam.
  // ---------------------------------------------------------------------------
  static final Map<String, List<DateTime>> _hits = {};
  static final Map<String, List<DateTime>> _ipHits = {};

  bool _rateLimited(String deviceId) {
    final key = deviceId.trim().isEmpty ? '_anon' : deviceId.trim();
    final cap = key == '_anon' ? 30 : 5; // per minute
    final now = DateTime.now();
    final list = _hits.putIfAbsent(key, () => <DateTime>[]);
    list.removeWhere((t) => now.difference(t) > const Duration(minutes: 1));
    if (list.length >= cap) return true;
    list.add(now);
    return false;
  }

  // Security layer 1b — IP-based flood guard. A script that rotates the
  // device id still shares one IP, so this catches it. 20 req/min per IP.
  bool _ipFlooded(String ip) {
    if (ip.isEmpty) return false; // unknown IP: fall back to the device limiter
    final now = DateTime.now();
    final list = _ipHits.putIfAbsent(ip, () => <DateTime>[]);
    list.removeWhere((t) => now.difference(t) > const Duration(minutes: 1));
    if (list.length >= 20) return true;
    list.add(now);
    return false;
  }

  // Best-effort client IP (honours X-Forwarded-For behind the cloud LB).
  // Defensive: never throws, returns '' if it can't be read.
  String _clientIp(Session session) {
    try {
      final req = (session as dynamic).httpRequest;
      if (req != null) {
        final xff = req.headers.value('x-forwarded-for');
        if (xff is String && xff.isNotEmpty) return xff.split(',').first.trim();
        final addr = req.connectionInfo?.remoteAddress?.address;
        if (addr is String && addr.isNotEmpty) return addr;
      }
    } catch (_) {}
    return '';
  }

  // Security layer 1c — bot protection (no paid service / CAPTCHA needed).
  // honeypot: a hidden field humans never fill; any value = a bot.
  // formAgeMs: how long the form was open before submit; near-instant = a bot.
  void _botGuard(String honeypot, int formAgeMs) {
    if (honeypot.trim().isNotEmpty) {
      throw Exception('Rejected: automated submission detected.');
    }
    if (formAgeMs > 0 && formAgeMs < 1500) {
      throw Exception('Rejected: submitted too fast to be a person.');
    }
  }

  // Department + field team per issue type (mirrors the app and n8n).
  static const _deptFor = {
    'pothole': 'Roads',
    'drainage': 'Drainage & Sewage',
    'garbage': 'Garbage & Sanitation',
    'streetlight': 'Streetlights',
    'other': 'Roads',
  };
  static const _teamFor = {
    'pothole': 'Roads',
    'drainage': 'Drainage',
    'garbage': 'Sanitation',
    'streetlight': 'Electricity',
    'other': 'Roads',
  };

  // Risk-based triage score (0–100): severity + reach + repeat reports + overdue.
  int _risk(String type, int affectedPeople, int reportsCount, bool overdue) {
    var s = switch (type) {
      'drainage' || 'pothole' => 45,
      'streetlight' || 'garbage' => 25,
      _ => 10,
    };
    s += math.min(25, (affectedPeople / 50).round());
    s += math.min(20, reportsCount * 4);
    if (overdue) s += 10;
    return s.clamp(0, 100);
  }

  String _band(int s) => s >= 70
      ? 'Critical'
      : s >= 45
      ? 'High'
      : s >= 25
      ? 'Medium'
      : 'Low';

  // Distance between two lat/lng points in metres (haversine).
  double _metres(double la1, double lo1, double la2, double lo2) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLa = rad(la2 - la1);
    final dLo = rad(lo2 - lo1);
    final a =
        math.sin(dLa / 2) * math.sin(dLa / 2) +
        math.cos(rad(la1)) *
            math.cos(rad(la2)) *
            math.sin(dLo / 2) *
            math.sin(dLo / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// Submit a complaint. Returns the saved complaint — or, if it's a duplicate
  /// of a recent nearby report, the existing one with its report count bumped.
  Future<Complaint> submitComplaint(
    Session session,
    String description,
    double lat,
    double lng, {
    String type = 'other',
    String affects = 'street',
    String? photoUrl,
    String deviceId = '',
    String email = '',
    String honeypot = '',
    int formAgeMs = 0,
  }) async {
    // Security layer 1c: bot protection (honeypot + submit timing).
    _botGuard(honeypot, formAgeMs);

    // Security layer 1b: per-IP flood guard (beats device-id rotation).
    if (_ipFlooded(_clientIp(session))) {
      throw Exception(
        'Too many reports from this network. Please wait a minute and try again.',
      );
    }

    // Security layer 1: per-device throttle.
    if (_rateLimited(deviceId)) {
      throw Exception(
        'Too many reports in a short time. Please wait a minute and try again.',
      );
    }

    // Security layer 2: input validation + sanitisation.
    // Strip control chars and angle brackets (defuses HTML/script injection
    // before the text is ever shown in a dashboard).
    final desc = description
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
        .replaceAll(RegExp(r'[<>]'), '')
        .trim();
    if (desc.isEmpty) throw Exception('Please describe the problem.');
    if (desc.length > 2000) {
      throw Exception('Description is too long (max 2000 characters).');
    }
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      throw Exception('Location is out of range.');
    }
    final cleanType = _deptFor.containsKey(type) ? type : 'other';
    // Accept the email only if it looks valid; otherwise drop it (no email sent).
    final cleanEmail =
        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())
        ? email.trim()
        : '';
    final affectedPeople = affects == 'area'
        ? 800
        : (affects == 'me' ? 20 : 150);
    final now = DateTime.now();

    // Duplicate-merge: same type, not resolved, within 150 m, in the last 24 h.
    final recent = await Complaint.db.find(
      session,
      where: (t) => t.type.equals(cleanType) & t.status.notEquals('resolved'),
      orderByList: (t) => [t.createdAt.desc()],
      limit: 50,
    );
    for (final c in recent) {
      if (now.difference(c.createdAt) > const Duration(hours: 24)) continue;
      if (_metres(lat, lng, c.lat, c.lng) <= 150) {
        final newCount = c.reportsCount + 1;
        final score = _risk(
          c.type,
          c.affectedPeople ?? affectedPeople,
          newCount,
          false,
        );
        final merged = c.copyWith(
          reportsCount: newCount,
          riskScore: score,
          priority: _band(score),
          updatedAt: now,
        );
        session.log(
          'Duplicate merged into complaint #${c.id} (now ${newCount}x reported)',
          level: LogLevel.info,
        );
        return Complaint.db.updateRow(session, merged);
      }
    }

    // New complaint.
    final score = _risk(cleanType, affectedPeople, 1, false);
    final complaint = Complaint(
      type: cleanType,
      description: desc,
      photoUrl: photoUrl,
      lat: lat,
      lng: lng,
      area: null,
      department: _deptFor[cleanType],
      status: 'received',
      team: _teamFor[cleanType],
      priority: _band(score),
      riskScore: score,
      affectedPeople: affectedPeople,
      reportsCount: 1,
      createdAt: now,
      updatedAt: now,
    );
    final saved = await Complaint.db.insertRow(session, complaint);

    // Hand off to n8n (the AI brain) if the webhook is configured.
    final webhookUrl = Platform.environment['N8N_WEBHOOK_URL'];
    if (webhookUrl != null && webhookUrl.isNotEmpty) {
      final client = HttpClient();
      try {
        final request = await client.postUrl(Uri.parse(webhookUrl));
        request.headers.contentType = ContentType.json;
        request.write(
          jsonEncode({
            'id': saved.id,
            'description': saved.description,
            'lat': saved.lat,
            'lng': saved.lng,
            'type': saved.type,
            'affects': affects,
            'email': cleanEmail,
          }),
        );
        final response = await request.close().timeout(
          const Duration(seconds: 10),
        );
        await response.drain<void>();
      } catch (error) {
        session.log('n8n webhook failed: $error', level: LogLevel.warning);
      } finally {
        client.close();
      }
    }

    return saved;
  }

  /// All complaints, newest first (for the staff dashboard / analytics).
  Future<List<Complaint>> listComplaints(Session session) async {
    return Complaint.db.find(
      session,
      orderByList: (t) => [t.createdAt.desc()],
    );
  }

  /// Maintenance: wipe all complaints (resets demo data). Guarded by a key so
  /// it can't be triggered casually. Returns how many rows were deleted.
  Future<int> clearComplaints(Session session, String key) async {
    if (key != 'civicfix-reset-2026') return -1;
    final all = await Complaint.db.find(session);
    for (final c in all) {
      await Complaint.db.deleteRow(session, c);
    }
    session.log(
      'clearComplaints removed ${all.length} rows',
      level: LogLevel.info,
    );
    return all.length;
  }

  /// Update a complaint after the AI classifier decides type/team/area.
  Future<Complaint> applyRouting(
    Session session,
    int id,
    String type,
    String team,
    String area,
  ) async {
    if (id <= 0) throw Exception('Invalid complaint id.');
    final complaint = await Complaint.db.findById(session, id);
    if (complaint == null) {
      throw Exception('Complaint with ID $id not found');
    }
    // Validate/clamp the routing inputs — never store arbitrary strings.
    final cleanType = _deptFor.containsKey(type) ? type : (complaint.type);
    final cleanTeam = (_teamFor[cleanType] ?? team).trim();
    final areaStripped = area.replaceAll(RegExp(r'[\x00-\x1F<>]'), '').trim();
    final cleanArea = areaStripped.length > 120
        ? areaStripped.substring(0, 120)
        : areaStripped;
    final dept = _deptFor[cleanType] ?? complaint.department;
    final score = _risk(
      cleanType,
      complaint.affectedPeople ?? 150,
      complaint.reportsCount,
      false,
    );
    final updated = complaint.copyWith(
      type: cleanType,
      team: cleanTeam,
      area: cleanArea,
      department: dept,
      riskScore: score,
      priority: _band(score),
      status: 'routed',
      updatedAt: DateTime.now(),
    );
    return Complaint.db.updateRow(session, updated);
  }
}
