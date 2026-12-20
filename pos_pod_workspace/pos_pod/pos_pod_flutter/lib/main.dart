import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'screens/pos_shell.dart';
import 'screens/sign_in_screen.dart';
import 'services/pos_sync_service.dart';
import 'theme/pos_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const PosPodApp());
}

/// Root widget for PosPod configuring the dark-mode retail-terminal theme,
/// Serverpod email OTP auth gate, and local-first SQLite CRDT workspace.
class PosPodApp extends StatelessWidget {
  const PosPodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PosPod — Local-First Retail POS',
      debugShowCheckedModeBanner: false,
      theme: PosTheme.dark(),
      darkTheme: PosTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const SignInScreen(
        child: _AuthenticatedPosWorkspace(),
      ),
    );
  }
}

class _AuthenticatedPosWorkspace extends StatefulWidget {
  const _AuthenticatedPosWorkspace();

  @override
  State<_AuthenticatedPosWorkspace> createState() =>
      _AuthenticatedPosWorkspaceState();
}

class _AuthenticatedPosWorkspaceState
    extends State<_AuthenticatedPosWorkspace> {
  late final PosSyncService _service;
  Object? _initError;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _service = PosSyncService(client: client);
    unawaited(_boot());
  }

  Future<void> _boot() async {
    try {
      await _service.initialize();
      if (!mounted) return;
      setState(() {
        _ready = true;
        _initError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initError = e;
      });
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) {
      return Scaffold(
        backgroundColor: PosColors.bgObsidian,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(PosSpacing.xl),
              decoration: PosDecorations.panel(
                borderColor: PosColors.crimsonBorder,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 36,
                    color: PosColors.crimson,
                  ),
                  const SizedBox(height: PosSpacing.md),
                  const Text(
                    'Could not open local SQLite vault',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: PosColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: PosSpacing.sm),
                  Text(
                    '$_initError',
                    textAlign: TextAlign.center,
                    style: PosTypography.code.copyWith(
                      color: PosColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: PosSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => unawaited(client.auth.signOutDevice()),
                        child: const Text('Sign Out'),
                      ),
                      const SizedBox(width: PosSpacing.sm),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() => _initError = null);
                          unawaited(_boot());
                        },
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Retry'),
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

    if (!_ready) {
      return const Scaffold(
        backgroundColor: PosColors.bgObsidian,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: PosColors.emerald,
                ),
              ),
              SizedBox(height: PosSpacing.md),
              Text(
                'Opening local SQLite vault...',
                style: TextStyle(
                  fontSize: 13,
                  color: PosColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return PosShell(
      controller: _service,
      onSignOut: () => unawaited(client.auth.signOutDevice()),
    );
  }
}
