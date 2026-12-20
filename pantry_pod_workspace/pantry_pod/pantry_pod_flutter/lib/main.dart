// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'models/pantry_controller.dart';
import 'screens/pantry_shell.dart';
import 'screens/sign_in_screen.dart';
import 'services/pantry_sync_service.dart';
import 'theme/pantry_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const PantryPodApp());
}

class PantryPodApp extends StatelessWidget {
  const PantryPodApp({super.key, this.controller});

  /// Optional controller override (used for widget tests or offline preview).
  final PantryController? controller;

  @override
  Widget build(BuildContext context) {
    final injected = controller;
    return MaterialApp(
      title: 'PantryPod — Recipe Vault & Smart Grocery',
      debugShowCheckedModeBanner: false,
      theme: PantryTheme.dark(),
      darkTheme: PantryTheme.dark(),
      themeMode: ThemeMode.dark,
      home: injected != null
          ? PantryShell(controller: injected)
          : const SignInScreen(
              child: _AuthenticatedPantryHost(),
            ),
    );
  }
}

/// Manages the lifecycle of [PantrySyncService] bound to the signed-in user's
/// local SQLite CRDT database and continuous sync stream.
class _AuthenticatedPantryHost extends StatefulWidget {
  const _AuthenticatedPantryHost();

  @override
  State<_AuthenticatedPantryHost> createState() =>
      _AuthenticatedPantryHostState();
}

class _AuthenticatedPantryHostState extends State<_AuthenticatedPantryHost> {
  PantrySyncService? _service;
  UuidValue? _boundUserId;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    client.auth.authInfoListenable.addListener(_syncUserSession);
    _syncUserSession();
  }

  @override
  void dispose() {
    client.auth.authInfoListenable.removeListener(_syncUserSession);
    _service?.dispose();
    super.dispose();
  }

  void _syncUserSession() {
    final userId = client.auth.authInfo?.authUserId;
    if (userId == null) {
      _service?.dispose();
      _service = null;
      _boundUserId = null;
      if (mounted) {
        setState(() {
          _loading = false;
          _error = null;
        });
      }
      return;
    }

    if (_boundUserId == userId && _service != null) return;
    _initForUser(userId);
  }

  Future<void> _initForUser(UuidValue userId) async {
    _service?.dispose();
    _boundUserId = userId;
    final nextService = PantrySyncService(
      client: client,
      userId: userId,
    );
    _service = nextService;

    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      await nextService.initialize();
      if (!mounted || _service != nextService) return;
      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted || _service != nextService) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = _service;
    if (_loading || service == null) {
      return Scaffold(
        backgroundColor: PantryColors.canvas,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: PantryColors.emerald,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'INITIALIZING LOCAL SQLITE VAULT',
                style: PantryTypography.badge(
                  color: PantryColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: PantryColors.canvas,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: PantryColors.surface,
                borderRadius: BorderRadius.circular(PantryTheme.radiusMd),
                border: Border.all(
                  color: PantryColors.crimson.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: PantryColors.crimson,
                    size: 28,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to open local vault',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_error',
                    style: PantryTypography.mono(
                      fontSize: 11.5,
                      color: PantryColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => client.auth.signOutDevice(),
                        child: const Text('Sign Out'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: () {
                          final userId = _boundUserId;
                          if (userId != null) _initForUser(userId);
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

    return PantryShell(
      controller: service,
      onSignOut: () async {
        await client.auth.signOutDevice();
      },
    );
  }
}
