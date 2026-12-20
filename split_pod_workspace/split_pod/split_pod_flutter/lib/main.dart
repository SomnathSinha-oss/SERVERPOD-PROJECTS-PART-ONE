// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'screens/split_auth_gate.dart';
import 'theme/split_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const SplitPodApp());
}

class SplitPodApp extends StatelessWidget {
  const SplitPodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SplitPod — Offline-First Expense Splitter',
      debugShowCheckedModeBanner: false,
      theme: SplitTheme.dark,
      darkTheme: SplitTheme.dark,
      themeMode: ThemeMode.dark,
      home: const SplitAuthGate(),
    );
  }
}
