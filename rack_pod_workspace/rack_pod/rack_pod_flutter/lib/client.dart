import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rack_pod_client/rack_pod_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

/// Default local Serverpod endpoint when no override is configured.
const String defaultLocalServerUrl = 'http://localhost:8080/';

/// Global Serverpod client shared by authentication and CRDT offline sync.
late final Client client;

Future<void> initializeClient() async {
  var resolvedUrl = defaultLocalServerUrl;
  try {
    final configured = await getServerUrl();
    if (configured.trim().isNotEmpty) {
      resolvedUrl = configured.endsWith('/') ? configured : '$configured/';
    }
  } catch (error) {
    debugPrint('[RackPod] Falling back to $defaultLocalServerUrl ($error)');
  }

  client = Client(resolvedUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
  await client.auth.initialize();
}
