// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../theme/pantry_theme.dart';
import '../widgets/telemetry_widgets.dart';

/// Auth gate that displays Serverpod's local Email OTP sign-in/registration
/// flow styled inside PantryPod's dark culinary-telemetry shell.
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    client.auth.authInfoListenable.addListener(_updateSignedInState);
    _isSignedIn = client.auth.isAuthenticated;
  }

  @override
  void dispose() {
    client.auth.authInfoListenable.removeListener(_updateSignedInState);
    super.dispose();
  }

  void _updateSignedInState() {
    if (!mounted) return;
    setState(() {
      _isSignedIn = client.auth.isAuthenticated;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isSignedIn) {
      return widget.child;
    }

    return Scaffold(
      backgroundColor: PantryColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: PantryColors.surface,
                  borderRadius: BorderRadius.circular(PantryTheme.radiusLg),
                  border: const Border.fromBorderSide(
                    BorderSide(color: PantryColors.borderStrong, width: 1),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: PantryColors.emeraldContainer,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: PantryColors.emerald.withValues(
                                alpha: 0.5,
                              ),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            size: 20,
                            color: PantryColors.emerald,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PantryPod',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                              Text(
                                'LOCAL-FIRST RECIPE & PANTRY VAULT',
                                style: PantryTypography.badge(
                                  fontSize: 9.5,
                                  color: PantryColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const TelemetryBadge(
                      label: 'EMAIL OTP • LOCAL SQLITE + CRDT SYNC',
                      foreground: PantryColors.cyan,
                      background: PantryColors.cyanContainer,
                      icon: Icons.verified_user_outlined,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Sign in or register with your email. During local development, OTP verification codes are printed to the server console.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: PantryColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    const SizedBox(height: 20),
                    SignInWidget(
                      client: client,
                      onAuthenticated: () {
                        context.showSnackBar(
                          message: 'Authenticated. Opening local vault...',
                          backgroundColor: PantryColors.emeraldContainer,
                          foregroundColor: PantryColors.emerald,
                        );
                      },
                      onError: (error) {
                        context.showSnackBar(
                          message: 'Authentication failed: $error',
                          backgroundColor: PantryColors.crimsonContainer,
                          foregroundColor: PantryColors.crimson,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on BuildContext {
  void showSnackBar({
    required String message,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: PantryTypography.mono(
              fontSize: 12.5,
              color: foregroundColor,
            ),
          ),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 4),
        ),
      );
  }
}
