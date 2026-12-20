// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../theme/pos_theme.dart';

/// Auth gate wrapping the authenticated PosPod workspace.
///
/// Renders a dark-mode terminal sign-in card powered by Serverpod's built-in
/// email OTP/password `SignInWidget`. Once authenticated, renders [child].
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.child});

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
      backgroundColor: PosColors.bgObsidian,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PosSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(PosSpacing.xxl),
              decoration: PosDecorations.panel(
                color: PosColors.surfaceCharcoal,
                borderColor: PosColors.borderStrong,
                borderRadius: PosRadii.borderLg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: PosColors.emerald,
                          borderRadius: PosRadii.borderSm,
                        ),
                        child: const Icon(
                          Icons.point_of_sale,
                          size: 22,
                          color: PosColors.textOnAccent,
                        ),
                      ),
                      const SizedBox(width: PosSpacing.md),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'POSPOD',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.6,
                              color: PosColors.textPrimary,
                            ),
                          ),
                          Text(
                            'LOCAL-FIRST RETAIL TERMINAL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.9,
                              color: PosColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: PosSpacing.lg),
                  const Divider(),
                  const SizedBox(height: PosSpacing.lg),
                  SignInWidget(
                    client: client,
                    onAuthenticated: () {
                      context.showToast(
                        message: 'Signed in • Initializing local vault...',
                        accent: PosColors.emerald,
                      );
                    },
                    onError: (error) {
                      context.showToast(
                        message: 'Authentication failed: $error',
                        accent: PosColors.crimson,
                      );
                    },
                  ),
                  const SizedBox(height: PosSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PosSpacing.md,
                      vertical: PosSpacing.sm,
                    ),
                    decoration: PosDecorations.elevatedPanel(),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.terminal,
                          size: 14,
                          color: PosColors.cyan,
                        ),
                        SizedBox(width: PosSpacing.sm),
                        Expanded(
                          child: Text(
                            'Local dev: email OTP codes print in the Serverpod server console.',
                            style: TextStyle(
                              fontSize: 11,
                              color: PosColors.textSecondary,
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
      ),
    );
  }
}

extension on BuildContext {
  void showToast({
    required String message,
    required Color accent,
  }) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: PosSpacing.sm),
              Expanded(child: Text(message)),
            ],
          ),
          duration: const Duration(seconds: 4),
        ),
      );
  }
}
