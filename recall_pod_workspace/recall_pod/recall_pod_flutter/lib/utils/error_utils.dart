// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:recall_pod_client/recall_pod_client.dart';

import '../theme/app_theme.dart';

/// Extracts a readable error message from Serverpod or general exceptions.
String formatRecallError(Object error) {
  if (error is RecallException) {
    return error.message;
  }
  final text = error.toString();
  if (text.contains('Failed to fetch') ||
      text.contains('SocketException') ||
      text.contains('ClientException') ||
      text.contains('Connection refused')) {
    return 'Unable to reach RecallPod server. Check that the backend is running.';
  }
  if (text.startsWith('Exception: ')) {
    return text.substring('Exception: '.length);
  }
  return text;
}

/// Displays a dark-themed floating snackbar styled for RecallPod.
void showRecallSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final accent = isError ? AppColors.ratingAgain : AppColors.ratingGood;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceHighest,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: accent.withValues(alpha: 0.45)),
        ),
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline,
              size: 18,
              color: accent,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
}
