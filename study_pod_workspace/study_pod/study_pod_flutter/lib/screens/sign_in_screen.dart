// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../theme/study_theme.dart';

/// Dark-mode StudyPod authentication gate wrapping Serverpod's email OTP
/// sign-in/registration flow (`EmailOtpIdpBaseEndpoint`).
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    required this.child,
    this.onContinueOffline,
  });

  final Widget child;
  final VoidCallback? onContinueOffline;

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
    setState(() {
      _isSignedIn = client.auth.isAuthenticated;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isSignedIn) return widget.child;

    return Scaffold(
      backgroundColor: StudyColors.canvas,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Branding header
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: StudyDecorations.pill(
                        backgroundColor: StudyColors.cyanTint,
                        borderColor: StudyColors.cyanBorder,
                        radius: StudyRadii.sm,
                      ),
                      child: Text(
                        'Σ',
                        style: StudyTypography.voteCount(
                          color: StudyColors.cyan,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'StudyPod',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          'LOCAL-FIRST PEER DOUBT FORUM',
                          style: StudyTypography.badge(
                            color: StudyColors.textMuted,
                            fontSize: 9.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                // Serverpod Email OTP Sign-In Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: StudyDecorations.panel(
                    color: StudyColors.surface,
                    borderColor: StudyColors.border,
                    radius: StudyRadii.lg,
                  ),
                  child: SignInWidget(
                    client: client,
                    onAuthenticated: () {
                      context.showStudySnackBar(
                        message: 'Signed in. Starting CRDT sync...',
                        borderColor: StudyColors.emeraldBorder,
                        textColor: StudyColors.emerald,
                      );
                    },
                    onError: (error) {
                      context.showStudySnackBar(
                        message: 'Authentication failed: $error',
                        borderColor: StudyColors.crimsonBorder,
                        textColor: StudyColors.crimson,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: StudyDecorations.panel(
                    color: StudyColors.surfaceElevated,
                    borderColor: StudyColors.borderSubtle,
                    radius: StudyRadii.sm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.terminal_rounded,
                        size: 15,
                        color: StudyColors.amber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Local dev OTP verification codes print directly to the Serverpod server console.',
                          style: StudyTypography.meta(
                            color: StudyColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.onContinueOffline != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: widget.onContinueOffline,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: StudyColors.cyan,
                      side: const BorderSide(color: StudyColors.cyanBorder),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.storage_rounded, size: 16),
                    label: const Text('Open Local Offline Vault'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on BuildContext {
  void showStudySnackBar({
    required String message,
    required Color borderColor,
    required Color textColor,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: textColor)),
        backgroundColor: StudyColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: StudyRadii.mdAll,
          side: BorderSide(color: borderColor, width: 1),
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }
}
