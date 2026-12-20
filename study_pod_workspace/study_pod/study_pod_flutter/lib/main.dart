// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'controllers/study_controller.dart';
import 'screens/sign_in_screen.dart';
import 'screens/study_shell.dart';
import 'services/study_sync_service.dart';
import 'theme/study_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const StudyPodApp());
}

/// Root widget for the StudyPod local-first academic Q&A forum.
///
/// When [controller] is omitted, gates on Serverpod email OTP sign-in (with an
/// optional offline SQLite vault escape hatch) and boots [StudySyncService]
/// against `client.createSyncSession(...)`.
class StudyPodApp extends StatelessWidget {
  const StudyPodApp({super.key, this.controller});

  final StudyController? controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyPod — Peer Doubt Forum',
      debugShowCheckedModeBanner: false,
      theme: StudyTheme.dark,
      darkTheme: StudyTheme.dark,
      themeMode: ThemeMode.dark,
      home: controller != null
          ? StudyShell(controller: controller!)
          : const _StudyPodSessionGate(),
    );
  }
}

class _StudyPodSessionGate extends StatefulWidget {
  const _StudyPodSessionGate();

  @override
  State<_StudyPodSessionGate> createState() => _StudyPodSessionGateState();
}

class _StudyPodSessionGateState extends State<_StudyPodSessionGate> {
  bool _useOfflineVault = false;

  @override
  Widget build(BuildContext context) {
    if (_useOfflineVault) {
      return _SyncedWorkspaceHost(
        key: const ValueKey('offline-vault'),
        userId: localOfflineVaultUserId,
        remoteSyncEnabled: false,
        onSignOut: () => setState(() => _useOfflineVault = false),
      );
    }

    return SignInScreen(
      onContinueOffline: () => setState(() => _useOfflineVault = true),
      child: _AuthenticatedWorkspace(
        onSignOut: () async {
          await client.auth.signOutDevice();
        },
      ),
    );
  }
}

class _AuthenticatedWorkspace extends StatelessWidget {
  const _AuthenticatedWorkspace({required this.onSignOut});

  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final authUserId = client.auth.authInfo?.authUserId;
    if (authUserId == null) {
      return const Scaffold(
        backgroundColor: StudyColors.canvas,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return _SyncedWorkspaceHost(
      key: ValueKey(authUserId.uuid),
      userId: authUserId,
      remoteSyncEnabled: true,
      onSignOut: () => onSignOut(),
    );
  }
}

class _SyncedWorkspaceHost extends StatefulWidget {
  const _SyncedWorkspaceHost({
    super.key,
    required this.userId,
    required this.remoteSyncEnabled,
    required this.onSignOut,
  });

  final UuidValue userId;
  final bool remoteSyncEnabled;
  final VoidCallback onSignOut;

  @override
  State<_SyncedWorkspaceHost> createState() => _SyncedWorkspaceHostState();
}

class _SyncedWorkspaceHostState extends State<_SyncedWorkspaceHost> {
  late StudySyncService _service;
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _createAndInitService();
  }

  void _createAndInitService() {
    _service = StudySyncService(
      client: client,
      userId: widget.userId,
      remoteSyncEnabled: widget.remoteSyncEnabled,
    );
    _initFuture = _service.initialize();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: StudyColors.canvas,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Opening local SQLite CRDT vault...',
                    style: StudyTypography.meta(
                      color: StudyColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: StudyColors.canvas,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(22),
                  decoration: StudyDecorations.panel(
                    borderColor: StudyColors.crimsonBorder,
                    radius: StudyRadii.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Could not initialize local database',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: StudyColors.crimson),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error}',
                        style: StudyTypography.monoCode(
                          color: StudyColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: widget.onSignOut,
                            child: const Text('Back'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              _service.dispose();
                              setState(_createAndInitService);
                            },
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

        return StudyShell(
          controller: _service,
          onSignOut: widget.onSignOut,
        );
      },
    );
  }
}
