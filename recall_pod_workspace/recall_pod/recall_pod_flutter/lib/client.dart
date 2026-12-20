import 'dart:async';

import 'package:recall_pod_client/recall_pod_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

/// Default Serverpod backend URL for local development.
const String defaultServerUrl = 'http://localhost:8080/';

/// Shared Serverpod RPC client used across RecallPod screens.
late final Client client;

/// Initializes [client], preferring `SERVER_URL` / `assets/config.json` when
/// configured and falling back to [defaultServerUrl].
Future<void> initializeClient() async {
  String resolvedUrl = defaultServerUrl;
  try {
    final configured = await getServerUrl();
    if (configured.trim().isNotEmpty) {
      resolvedUrl = configured.endsWith('/') ? configured : '$configured/';
    }
  } catch (_) {
    resolvedUrl = defaultServerUrl;
  }

  client = Client(resolvedUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
  unawaited(client.auth.initialize());
}
