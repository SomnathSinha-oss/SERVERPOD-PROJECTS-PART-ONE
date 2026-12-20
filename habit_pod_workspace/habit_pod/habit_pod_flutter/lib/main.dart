// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'controllers/habit_controller.dart';
import 'screens/habit_shell.dart';
import 'screens/sign_in_screen.dart';
import 'services/habit_sync_service.dart';
import 'theme/habit_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const HabitPodApp());
}

class HabitPodApp extends StatelessWidget {
  const HabitPodApp({
    super.key,
    this.controller,
  });

  /// Optional controller override (used by widget tests / offline previews).
  /// When omitted, the app signs in via email OTP and mounts a
  /// [SyncedHabitController] backed by Serverpod 4.2's local SQLite CRDT DB.
  final HabitController? controller;

  @override
  Widget build(BuildContext context) {
    final override = controller;
    return MaterialApp(
      title: 'HabitPod',
      debugShowCheckedModeBanner: false,
      theme: HabitTheme.dark,
      darkTheme: HabitTheme.dark,
      themeMode: ThemeMode.dark,
      home: override != null
          ? HabitShell(controller: override)
          : const SignInScreen(child: _AuthenticatedHabitWorkspace()),
    );
  }
}

class _AuthenticatedHabitWorkspace extends StatefulWidget {
  const _AuthenticatedHabitWorkspace();

  @override
  State<_AuthenticatedHabitWorkspace> createState() =>
      _AuthenticatedHabitWorkspaceState();
}

class _AuthenticatedHabitWorkspaceState
    extends State<_AuthenticatedHabitWorkspace> {
  UuidValue? _activeUserId;
  SyncedHabitController? _controller;

  @override
  void initState() {
    super.initState();
    _ensureController();
  }

  @override
  void didUpdateWidget(covariant _AuthenticatedHabitWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ensureController();
  }

  void _ensureController() {
    final authUserId = client.auth.authInfo?.authUserId;
    if (authUserId == null || authUserId == _activeUserId) return;

    _controller?.dispose();
    _activeUserId = authUserId;
    _controller = SyncedHabitController(
      syncService: HabitSyncService(
        client: client,
        userId: authUserId,
      ),
    );
  }

  Future<void> _handleSignOut() async {
    _controller?.dispose();
    _controller = null;
    _activeUserId = null;
    await client.auth.signOutDevice();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const Scaffold(
        backgroundColor: HabitPalette.background,
        body: Center(
          child: CircularProgressIndicator(color: HabitPalette.emerald),
        ),
      );
    }

    final shortUser = _activeUserId == null
        ? null
        : 'Vault ${_activeUserId!.uuid.substring(0, 8)}';

    return HabitShell(
      controller: controller,
      accountLabel: shortUser,
      onSignOut: _handleSignOut,
    );
  }
}
