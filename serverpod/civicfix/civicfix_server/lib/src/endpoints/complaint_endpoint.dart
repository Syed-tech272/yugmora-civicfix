import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class ComplaintEndpoint extends Endpoint {
  Future<Complaint> submitComplaint(
    Session session,
    String description,
    double lat,
    double lng, {
    String type = 'other',
    String? photoUrl,
  }) async {
    final now = DateTime.now();

    final complaint = Complaint(
      type: type,
      description: description,
      photoUrl: photoUrl,
      lat: lat,
      lng: lng,
      area: null,
      status: 'received',
      team: null,
      createdAt: now,
      updatedAt: now,
    );

    final savedComplaint = await Complaint.db.insertRow(session, complaint);

    final webhookUrl = Platform.environment['N8N_WEBHOOK_URL'];

    if (webhookUrl != null && webhookUrl.isNotEmpty) {
      final client = HttpClient();

      try {
        final request = await client.postUrl(Uri.parse(webhookUrl));
        request.headers.contentType = ContentType.json;

        request.write(
          jsonEncode({
            'id': savedComplaint.id,
            'description': savedComplaint.description,
            'lat': savedComplaint.lat,
            'lng': savedComplaint.lng,
          }),
        );

        final response = await request.close().timeout(
          const Duration(seconds: 10),
        );

        await response.drain<void>();
      } catch (error) {
        session.log(
          'n8n webhook failed: $error',
          level: LogLevel.warning,
        );
      } finally {
        client.close();
      }
    }

    return savedComplaint;
  }

  // Fetch all complaints.
  Future<List<Complaint>> listComplaints(Session session) async {
    return Complaint.db.find(
      session,
      orderBy: (t) => t.createdAt,
    );
  }

  // Update complaint after AI classification.
  Future<Complaint> applyRouting(
    Session session,
    int id,
    String type,
    String team,
    String area,
  ) async {
    final complaint = await Complaint.db.findById(session, id);

    if (complaint == null) {
      throw Exception('Complaint with ID $id not found');
    }

    final updatedComplaint = complaint.copyWith(
      type: type,
      team: team,
      area: area,
      status: 'routed',
      updatedAt: DateTime.now(),
    );

    return Complaint.db.updateRow(session, updatedComplaint);
  }
}
