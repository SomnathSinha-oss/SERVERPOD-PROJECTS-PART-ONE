// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../theme/vault_theme.dart';

/// Opens a dark-mode modal hosting Serverpod's [SignInWidget] so users can
/// authenticate and enable continuous CRDT cloud sync without leaving the
/// VaultPod workspace.
Future<bool?> showVaultAuthDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (dialogContext) => const _VaultAuthDialog(),
  );
}

class _VaultAuthDialog extends StatelessWidget {
  const _VaultAuthDialog();

  @override
  Widget build(BuildContext context) {
    final v = context.vault;

    return Dialog(
      backgroundColor: v.surface,
      shape: RoundedRectangleBorder(
        borderRadius: VaultRadii.lgAll,
        side: BorderSide(color: v.borderStrong, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.cloud_sync_rounded, color: v.accent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Sync Your Vault',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Sign in to replicate your local SQLite vault across devices using Serverpod CRDT sync.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: v.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              SignInWidget(
                client: client,
                onAuthenticated: () {
                  if (context.mounted) {
                    Navigator.of(context).pop(true);
                  }
                },
                onError: (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Sign-in failed: $error'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Continue offline in local vault'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
