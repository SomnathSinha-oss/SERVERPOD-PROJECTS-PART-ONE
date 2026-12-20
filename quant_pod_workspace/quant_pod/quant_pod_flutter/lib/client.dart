import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:quant_pod_client/quant_pod_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

/// Global Serverpod client shared across the QuantPod Flutter app.
late final Client client;

Future<String> _resolveServerUrl() async {
  final raw = (await getServerUrl()).trim();
  if (raw.isEmpty) return 'http://localhost:8080/';
  return raw.endsWith('/') ? raw : '$raw/';
}

/// Initializes the Serverpod [Client] with `FlutterConnectivityMonitor` and
/// `FlutterAuthSessionManager`, restoring any cached auth session offline-safe.
Future<void> initializeClient() async {
  final url = await _resolveServerUrl();
  client = Client(url)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();

  try {
    await client.auth.initialize();
  } catch (e, stack) {
    debugPrint('[QuantPod Auth] Offline startup session restore skipped: $e');
    debugPrint('$stack');
  }
}
