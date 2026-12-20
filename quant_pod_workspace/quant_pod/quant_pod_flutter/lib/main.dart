// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'controllers/quant_pod_controller.dart';
import 'screens/quant_shell.dart';
import 'services/quant_sync_service.dart';
import 'theme/quant_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();

  final syncService = QuantSyncService(client: client);
  await syncService.initialize();

  runApp(
    QuantPodApp(
      controller: syncService,
      authContentBuilder: (context, onAuthenticated, onError) {
        return SignInWidget(
          client: client,
          onAuthenticated: onAuthenticated,
          onError: onError,
        );
      },
    ),
  );
}

/// Root QuantPod application shell.
class QuantPodApp extends StatelessWidget {
  const QuantPodApp({
    super.key,
    required this.controller,
    this.authContentBuilder,
  });

  final QuantPodController controller;
  final Widget Function(
    BuildContext context,
    VoidCallback onAuthenticated,
    ValueChanged<Object> onError,
  )?
  authContentBuilder;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuantPod — Offline CSV Strategy Backtester',
      debugShowCheckedModeBanner: false,
      theme: QuantTheme.darkTheme,
      darkTheme: QuantTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: QuantShell(
        controller: controller,
        authContentBuilder: authContentBuilder,
      ),
    );
  }
}
