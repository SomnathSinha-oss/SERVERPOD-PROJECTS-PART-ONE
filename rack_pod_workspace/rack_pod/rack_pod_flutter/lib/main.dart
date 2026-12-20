import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'controllers/rack_controller.dart';
import 'screens/rack_shell.dart';
import 'screens/sign_in_screen.dart';
import 'services/rack_sync_service.dart';
import 'theme/rack_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const RackPodApp());
}

class RackPodApp extends StatelessWidget {
  const RackPodApp({super.key, this.controller});

  /// Optional controller override for widget tests or local previews.
  final RackController? controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RackPod — Home-Lab & IPAM',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: RackTheme.dark(),
      theme: RackTheme.dark(),
      home: controller != null
          ? RackShell(controller: controller!)
          : const SignInScreen(child: _SyncedRackWorkspace()),
    );
  }
}

class _SyncedRackWorkspace extends StatefulWidget {
  const _SyncedRackWorkspace();

  @override
  State<_SyncedRackWorkspace> createState() => _SyncedRackWorkspaceState();
}

class _SyncedRackWorkspaceState extends State<_SyncedRackWorkspace> {
  late RackSyncService _syncService;
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _syncService = RackSyncService(client: client);
    _initFuture = _syncService.initialize();
  }

  @override
  void dispose() {
    _syncService.dispose();
    super.dispose();
  }

  void _retryInit() {
    _syncService.dispose();
    setState(() {
      _syncService = RackSyncService(client: client);
      _initFuture = _syncService.initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: RackColors.canvas,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: RackColors.accentCyan),
                  SizedBox(height: 14),
                  Text(
                    'Opening local SQLite CRDT vault...',
                    style: TextStyle(
                      fontSize: 13,
                      color: RackColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: RackColors.canvas,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: RackColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: RackColors.neonCrimson),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: RackColors.neonCrimson,
                        size: 36,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Failed to open local CRDT vault',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: RackColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: RackColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              unawaited(client.auth.signOutDevice());
                            },
                            child: const Text('Sign Out'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: _retryInit,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return RackShell(
          controller: _syncService,
          onSignOut: () => unawaited(client.auth.signOutDevice()),
        );
      },
    );
  }
}
