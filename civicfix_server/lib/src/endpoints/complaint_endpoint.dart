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

  // Live "Security Wall" feed: the most recent blocked/flagged attempts, kept
  // in memory (newest last) and shown on the staff dashboard. Capped so it
  // can't grow without bound during a flood.
  static final List<SecurityEvent> _securityLog = [];

  void _flag(Session session, String reason, String message, bool blocked) {
    final ip = _clientIp(session);
    _securityLog.add(
      SecurityEvent(
        reason: reason,
        message: message,
        ip: ip.isEmpty ? 'unknown' : ip,
        blocked: blocked,
        createdAt: DateTime.now(),
      ),
    );
    if (_securityLog.length > 200) _securityLog.removeAt(0);
    session.log('SECURITY [$reason] $message', level: LogLevel.info);
  }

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

  // Real client IP behind the Serverpod Cloud load balancer. We trust ONLY the
  // x-forwarded-for header (the true client); we deliberately do NOT fall back
  // to the socket address, which behind the LB is shared by everyone and would
  // make the IP guard block all users at once. Returns '' when there is no XFF
  // (e.g. local dev) so the IP guard simply stays off there. Never throws.
  String _clientIp(Session session) {
    try {
      final req = session.request;
      if (req == null) return '';
      final xff = req.headers['x-forwarded-for'];
      if (xff != null && xff.isNotEmpty) {
        return xff.first.split(',').first.trim();
      }
    } catch (_) {}
    return '';
  }

  // Security layer 1c — bot protection (no paid service / CAPTCHA needed).
  // honeypot: a hidden field humans never fill; any value = a bot.
  // formAgeMs: how long the form was open before submit; near-instant = a bot.
  void _botGuard(Session session, String honeypot, int formAgeMs) {
    if (honeypot.trim().isNotEmpty) {
      _flag(session, 'bot_honeypot', 'Hidden honeypot field was filled', true);
      throw SubmitError(
        reason: 'bot_honeypot',
        message: 'Automated submission detected.',
      );
    }
    if (formAgeMs > 0 && formAgeMs < 1500) {
      _flag(session, 'bot_too_fast', 'Form submitted in ${formAgeMs}ms', true);
      throw SubmitError(
        reason: 'bot_too_fast',
        message: 'Submitted too fast to be a person.',
      );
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

  // Keyword classification from the description. A citizen can just describe the
  // problem ("mosquitoes everywhere", "garbage piling up", "sewage overflow")
  // and still reach the right department, whatever the form's category guessed.
  static const Map<String, List<String>> _keywords = {
    'drainage': [
      'sewage',
      'sewer',
      'drain',
      'waterlog',
      'water log',
      'flood',
      'overflow',
      'manhole',
      'stagnant',
      'standing water',
    ],
    'garbage': [
      'garbage',
      'trash',
      'bin',
      'waste',
      'dump',
      'litter',
      'rubbish',
      'mosquito',
      'mosquitoes',
      'dengue',
      'malaria',
      'breeding',
      'fogging',
      'pest',
      'sanitation',
      'stink',
    ],
    'streetlight': [
      'streetlight',
      'street light',
      'street lamp',
      'lamp post',
      'light pole',
      'dark street',
      'no light',
    ],
    'pothole': [
      'pothole',
      'crater',
      'speed breaker',
      'asphalt',
      'broken road',
      'road damage',
    ],
  };

  // Decide the issue type: the description wins when it clearly names an issue,
  // otherwise fall back to the form's category, otherwise 'other'.
  String _classify(String desc, String formType) {
    final d = desc.toLowerCase();
    for (final entry in _keywords.entries) {
      for (final word in entry.value) {
        if (d.contains(word)) return entry.key;
      }
    }
    return _deptFor.containsKey(formType) ? formType : 'other';
  }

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
    _botGuard(session, honeypot, formAgeMs);

    // Security layer 1b: per-IP flood guard (beats device-id rotation).
    if (_ipFlooded(_clientIp(session))) {
      _flag(
        session,
        'rate_ip',
        'Too many requests from this IP (20/min cap)',
        true,
      );
      throw SubmitError(
        reason: 'rate_ip',
        message:
            'Too many reports from this network. Please wait a minute and try again.',
      );
    }

    // Security layer 1: per-device throttle.
    if (_rateLimited(deviceId)) {
      _flag(
        session,
        'rate_device',
        'Device "$deviceId" over its rate limit',
        true,
      );
      throw SubmitError(
        reason: 'rate_device',
        message:
            'Too many reports in a short time. Please wait a minute and try again.',
      );
    }

    // Security layer 2: input validation.
    // HTML/script tags have no place in a complaint — a real citizen never
    // types them. Treat any as an injection attack: block it (so it never
    // reaches the dashboard) and flag it on the Security Wall. Control chars
    // are stripped silently.
    if (RegExp(r'[<>]').hasMatch(description)) {
      _flag(
        session,
        'injection',
        'HTML/script injection attempt blocked',
        true,
      );
      throw SubmitError(
        reason: 'injection',
        message: 'HTML or script tags are not allowed in a report.',
      );
    }
    final desc = description
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
        .trim();
    if (desc.isEmpty) {
      throw SubmitError(
        reason: 'empty',
        message: 'Please describe the problem.',
      );
    }
    if (desc.length > 2000) {
      _flag(
        session,
        'too_long',
        'Oversized payload (${desc.length} chars)',
        true,
      );
      throw SubmitError(
        reason: 'too_long',
        message: 'Description is too long (max 2000 characters).',
      );
    }
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      _flag(
        session,
        'bad_location',
        'Out-of-range coordinates ($lat, $lng)',
        true,
      );
      throw SubmitError(
        reason: 'bad_location',
        message: 'Location is out of range.',
      );
    }
    final cleanType = _classify(desc, type);
    // Accept the email only if it looks valid; otherwise drop it (no email sent).
    final cleanEmail =
        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())
        ? email.trim()
        : '';
    // Accept a photo only as an inline image data-URI or an https URL, and cap
    // its size (~3 MB) so a huge payload can't be used to bloat the database.
    final cleanPhoto =
        (photoUrl != null &&
            photoUrl.length <= 3000000 &&
            (photoUrl.startsWith('data:image/') ||
                photoUrl.startsWith('https://')))
        ? photoUrl
        : null;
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
        final updated = await Complaint.db.updateRow(session, merged);
        // Escalation: a repeat report still notifies n8n, so the department
        // and citizen are emailed again with the raised priority / count.
        await _fireWebhook(session, updated, affects, cleanEmail);
        return updated;
      }
    }

    // New complaint.
    final score = _risk(cleanType, affectedPeople, 1, false);
    final complaint = Complaint(
      type: cleanType,
      description: desc,
      photoUrl: cleanPhoto,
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

    // Hand off to n8n (the AI brain) for classification, geocoding and email.
    await _fireWebhook(session, saved, affects, cleanEmail);

    return saved;
  }

  /// Hand a complaint to the n8n webhook (the AI brain) if it's configured.
  /// Called for a brand-new complaint and for an escalated repeat, so a repeat
  /// report still triggers the department + citizen emails.
  Future<void> _fireWebhook(
    Session session,
    Complaint c,
    String affects,
    String email,
  ) async {
    final webhookUrl = Platform.environment['N8N_WEBHOOK_URL'];
    if (webhookUrl == null || webhookUrl.isEmpty) return;
    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse(webhookUrl));
      request.headers.contentType = ContentType.json;
      request.write(
        jsonEncode({
          'id': c.id,
          'description': c.description,
          'lat': c.lat,
          'lng': c.lng,
          'type': c.type,
          'affects': affects,
          'email': email,
          'reportsCount': c.reportsCount,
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

  /// All complaints, newest first (for the staff dashboard / analytics).
  Future<List<Complaint>> listComplaints(Session session) async {
    return Complaint.db.find(
      session,
      orderByList: (t) => [t.createdAt.desc()],
    );
  }

  /// Recent blocked/flagged intrusion attempts for the staff "Security Wall",
  /// newest first. In-memory, so it resets when the server restarts.
  Future<List<SecurityEvent>> recentSecurityEvents(
    Session session, {
    int limit = 50,
  }) async {
    final n = limit.clamp(1, 200);
    return _securityLog.reversed.take(n).toList();
  }

  /// Clear the Security Wall feed. Gated by the ADMIN_RESET_KEY secret.
  Future<int> clearSecurityEvents(Session session, String key) async {
    final expected = Platform.environment['ADMIN_RESET_KEY'] ?? '';
    if (expected.isEmpty || key != expected) return -1;
    final n = _securityLog.length;
    _securityLog.clear();
    return n;
  }

  /// Maintenance: wipe all complaints. Gated by the ADMIN_RESET_KEY secret,
  /// which lives only in the server's environment (a Serverpod Cloud secret),
  /// never in the code or the repo. If the secret is unset, this always
  /// refuses — so it can't be abused even if someone reads the source.
  /// Returns rows deleted, or -1 if the key is wrong/unset.
  Future<int> clearComplaints(Session session, String key) async {
    final expected = Platform.environment['ADMIN_RESET_KEY'] ?? '';
    if (expected.isEmpty || key != expected) return -1;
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

  /// Staff action: change a complaint's workflow status from the dashboard.
  /// Allowed: open, pending, in_progress, resolved.
  Future<Complaint> setStatus(Session session, int id, String status) async {
    const allowed = {'open', 'pending', 'in_progress', 'resolved'};
    if (!allowed.contains(status)) {
      throw SubmitError(reason: 'bad_status', message: 'Unknown status.');
    }
    final c = await Complaint.db.findById(session, id);
    if (c == null) {
      throw SubmitError(reason: 'not_found', message: 'Complaint not found.');
    }
    return Complaint.db.updateRow(
      session,
      c.copyWith(status: status, updatedAt: DateTime.now()),
    );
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
