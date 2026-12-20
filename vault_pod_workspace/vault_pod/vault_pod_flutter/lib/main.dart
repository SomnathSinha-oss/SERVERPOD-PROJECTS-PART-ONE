import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'controllers/sync_vault_controller.dart';
import 'controllers/vault_controller.dart';
import 'screens/vault_shell.dart';
import 'services/vault_sync_service.dart';
import 'theme/vault_theme.dart';
import 'widgets/vault_auth_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const VaultPodApp());
}

class VaultPodApp extends StatefulWidget {
  const VaultPodApp({super.key, this.controller});

  /// Optional controller override for testing or custom wiring.
  final VaultController? controller;

  @override
  State<VaultPodApp> createState() => _VaultPodAppState();
}

class _VaultPodAppState extends State<VaultPodApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  VaultSyncService? _syncService;
  VaultController? _controller;
  late final bool _ownsController;

  bool _initializing = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _ownsController = false;
      _controller = widget.controller;
      return;
    }

    _ownsController = true;
    final syncService = VaultSyncService(client: client);
    _syncService = syncService;
    _controller = SyncVaultController(syncService: syncService);
    client.auth.authInfoListenable.addListener(_onAuthChanged);
    unawaited(_initializeSyncSession());
  }

  void _onAuthChanged() {
    unawaited(_initializeSyncSession());
  }

  Future<void> _initializeSyncSession() async {
    final service = _syncService;
    if (service == null || !mounted) return;

    setState(() {
      _initializing = true;
      _initError = null;
    });

    try {
      await _controller?.flushPendingSaves();
      final authUserId = client.auth.isAuthenticated
          ? client.auth.authInfo?.authUserId
          : null;
      await service.initialize(authenticatedUserId: authUserId);
      if (mounted) {
        setState(() => _initializing = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _initializing = false;
          _initError = '$e';
        });
      }
    }
  }

  Future<void> _handleRequestSignIn() async {
    final navContext = _navigatorKey.currentContext;
    if (navContext == null) return;
    await showVaultAuthDialog(navContext);
  }

  Future<void> _handleSignOut() async {
    await _controller?.flushPendingSaves();
    await client.auth.signOutDevice();
  }

  @override
  void dispose() {
    if (_ownsController) {
      client.auth.authInfoListenable.removeListener(_onAuthChanged);
      final controller = _controller;
      final syncService = _syncService;
      if (controller != null && syncService != null) {
        unawaited(
          controller.flushPendingSaves().whenComplete(
            () => syncService.dispose(),
          ),
        );
      }
      controller?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'VaultPod',
      debugShowCheckedModeBanner: false,
      theme: VaultTheme.dark(),
      darkTheme: VaultTheme.dark(),
      themeMode: ThemeMode.dark,
      home: _initError != null
          ? _VaultInitErrorScreen(
              message: _initError!,
              onRetry: _initializeSyncSession,
            )
          : (_initializing && (controller?.notes.isEmpty ?? true))
          ? const _VaultBootScreen()
          : VaultShell(
              controller: controller!,
              onRequestSignIn: _ownsController ? _handleRequestSignIn : null,
              onSignOut: _ownsController ? _handleSignOut : null,
            ),
    );
  }
}

class _VaultBootScreen extends StatelessWidget {
  const _VaultBootScreen();

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Scaffold(
      backgroundColor: v.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: v.accent,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Opening local VaultPod database…',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: v.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VaultInitErrorScreen extends StatelessWidget {
  const _VaultInitErrorScreen({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final v = context.vault;
    return Scaffold(
      backgroundColor: v.canvas,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: v.panelDecoration,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 32, color: v.syncError),
                const SizedBox(height: 12),
                Text(
                  'Unable to open local vault',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: v.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
