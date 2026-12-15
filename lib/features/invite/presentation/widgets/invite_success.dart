import 'package:flutter/material.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// Shown in place of the form after an invite is sent.
class InviteSuccess extends StatelessWidget {
  const InviteSuccess({
    super.key,
    required this.message,
    required this.onInviteAnother,
    this.onDone,
  });

  final String message;
  final VoidCallback onInviteAnother;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.commandBlue.withAlpha(28),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_rounded,
            color: AppColors.deepBlue,
            size: 30,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Invite sent',
          style: TextStyle(
            color: AppColors.black,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: onInviteAnother,
              child: const Text('Invite another'),
            ),
            if (onDone != null) ...[
              const SizedBox(width: 12),
              ElevatedButton(onPressed: onDone, child: const Text('Done')),
            ],
          ],
        ),
      ],
    );
  }
}
