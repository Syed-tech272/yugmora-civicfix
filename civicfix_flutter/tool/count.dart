import 'package:civicfix_client/civicfix_client.dart';

Future<void> main() async {
  final client = Client('https://civicfix.api.serverpod.space/');
  try {
    final list = await client.complaint.listComplaints();
    print('DB count: ${list.length}');
    for (final c in list.take(6)) {
      print('  #${c.id} ${c.type}/${c.department} area=${c.area} '
          'status=${c.status} priority=${c.priority} ${c.createdAt}');
    }
  } catch (e) {
    print('ERROR: $e');
  }
}
