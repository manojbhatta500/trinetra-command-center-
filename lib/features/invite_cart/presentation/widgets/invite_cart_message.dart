import 'package:flutter/material.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// Centered icon + message with an optional retry button. Used for the error,
/// empty and "no match" states. Scrollable, so pull to refresh works on it.
class InviteCartMessage extends StatelessWidget {
  const InviteCartMessage({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 80),
      children: [
        Icon(icon, size: 36, color: AppColors.secondaryText),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ),
        ],
      ],
    );
  }
}
