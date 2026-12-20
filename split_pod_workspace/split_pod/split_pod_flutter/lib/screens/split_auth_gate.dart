import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../services/split_sync_service.dart';
import '../theme/split_theme.dart';
import 'split_shell.dart';

/// Auth + local-first CRDT lifecycle gate for SplitPod.
///
/// - When signed out: renders Serverpod's email OTP `SignInWidget` inside the
///   obsidian dark finance theme (verification codes are printed to the local
///   Serverpod server console in dev mode).
/// - When signed in: opens the user's local SQLite CRDT session via
///   [SplitSyncService], runs `syncOnce` → demo seed (if empty) →
///   `syncContinuously`, and renders [SplitShell].
/// - Also offers a subtle "Sign out" action passed down through the shell or
///   available when re-authenticating.
class SplitAuthGate extends StatefulWidget {
  const SplitAuthGate({super.key});

  @override
  State<SplitAuthGate> createState() => _SplitAuthGateState();
}

class _SplitAuthGateState extends State<SplitAuthGate> {
  SplitSyncService? _syncService;
  UuidValue? _activeUserId;
  Object? _initError;

  @override
  void initState() {
    super.initState();
    client.auth.authInfoListenable.addListener(_handleAuthChange);
    _handleAuthChange();
  }

  @override
  void dispose() {
    client.auth.authInfoListenable.removeListener(_handleAuthChange);
    _syncService?.dispose();
    super.dispose();
  }

  void _handleAuthChange() {
    final authInfo = client.auth.isAuthenticated ? client.auth.authInfo : null;
    final nextUserId = authInfo?.authUserId;

    if (nextUserId == _activeUserId) return;

    // Tear down previous user's sync stream and local SQLite handle.
    final oldService = _syncService;
    _syncService = null;
    _activeUserId = nextUserId;
    _initError = null;
    oldService?.dispose();

    if (nextUserId != null) {
      final service = SplitSyncService(
        client: client,
        authUserId: nextUserId,
      );
      _syncService = service;
      unawaited(
        service.initialize().catchError((Object error) {
          if (!mounted || _syncService != service) return;
          setState(() => _initError = error);
        }),
      );
    }

    if (mounted) setState(() {});
  }

  Future<void> _signOut() async {
    final service = _syncService;
    _syncService = null;
    _activeUserId = null;
    service?.dispose();
    await client.auth.signOutDevice();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final service = _syncService;
    if (service == null) {
      return _ObsidianSignInView(
        onAuthenticated: _handleAuthChange,
      );
    }

    if (_initError != null) {
      return Scaffold(
        backgroundColor: SplitColors.obsidian,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(SplitSpacing.lg),
              decoration: SplitDecorations.card(
                color: SplitColors.surface,
                borderColor: SplitColors.crimsonBorder,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.storage_rounded,
                    color: SplitColors.crimson,
                    size: 32,
                  ),
                  const SizedBox(height: SplitSpacing.sm),
                  Text(
                    'Could not open local SQLite vault',
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: SplitSpacing.xs),
                  Text(
                    '$_initError',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: SplitSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: _signOut,
                        child: const Text('Sign Out'),
                      ),
                      const SizedBox(width: SplitSpacing.xs),
                      ElevatedButton(
                        onPressed: () {
                          final userId = _activeUserId;
                          if (userId == null) return;
                          setState(() {
                            _activeUserId = null;
                            _initError = null;
                          });
                          _handleAuthChange();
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

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        if (!service.isInitialized) {
          return const Scaffold(
            backgroundColor: SplitColors.obsidian,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: SplitColors.emerald),
                  SizedBox(height: SplitSpacing.md),
                  Text(
                    'Opening local offline vault…',
                    style: TextStyle(color: SplitColors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        }

        return SplitShell(
          controller: service,
          onSignOut: _signOut,
        );
      },
    );
  }
}

class _ObsidianSignInView extends StatelessWidget {
  const _ObsidianSignInView({required this.onAuthenticated});

  final VoidCallback onAuthenticated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: SplitColors.obsidian,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(SplitSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Brand Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: SplitColors.emeraldSoft,
                        borderRadius: SplitRadii.cardRadius,
                        border: Border.all(color: SplitColors.emeraldBorder),
                      ),
                      child: const Icon(
                        Icons.call_split_rounded,
                        size: 24,
                        color: SplitColors.emerald,
                      ),
                    ),
                    const SizedBox(width: SplitSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SplitPod',
                          style: theme.textTheme.headlineMedium,
                        ),
                        Text(
                          'Offline-first CRDT expense splitter',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: SplitSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(SplitSpacing.lg),
                  decoration: SplitDecorations.card(
                    color: SplitColors.surface,
                    borderColor: SplitColors.borderStrong,
                  ),
                  child: SignInWidget(
                    client: client,
                    onAuthenticated: onAuthenticated,
                    onError: (error) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Authentication failed: $error',
                            style: const TextStyle(color: SplitColors.crimson),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: SplitSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SplitSpacing.sm,
                    vertical: SplitSpacing.xs + 2,
                  ),
                  decoration: SplitDecorations.card(
                    color: SplitColors.amberSoft,
                    borderColor: SplitColors.amberBorder,
                    radius: SplitRadii.sm,
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.terminal_rounded,
                        size: 16,
                        color: SplitColors.amber,
                      ),
                      SizedBox(width: SplitSpacing.xs),
                      Expanded(
                        child: Text(
                          'Local dev: email OTP verification codes print directly to the Serverpod server console.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: SplitColors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
