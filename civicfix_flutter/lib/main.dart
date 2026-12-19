// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'data/complaint_store.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  // Start pulling real complaints from the backend (and keep polling) so the
  // staff board shows reports submitted from any device.
  ComplaintStore.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The URL picks the door: /staff opens the operations console, anything
    // else opens the citizen app. The sidebar toggle can still switch either way.
    final startStaff = Uri.base.path.toLowerCase().contains('staff');
    return MaterialApp(
      title: 'CivicFix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light,
      home: AppShell(initialRole: startStaff ? Role.staff : Role.citizen),
    );
  }
}
