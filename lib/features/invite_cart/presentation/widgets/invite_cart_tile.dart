import 'package:flutter/material.dart';
import 'package:trinetra_command_center/features/invite_cart/controller/invite_cart_controller.dart';
import 'package:trinetra_command_center/features/invite_cart/models/invite_cart_model.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// One invite: email, role, status, inviter, created and expiry dates.
class InviteCartTile extends StatelessWidget {
  const InviteCartTile({super.key, required this.invite});

  final InviteCartInvite invite;

  @override
  Widget build(BuildContext context) {
    final status = inviteStatus(invite);
    // Same amber and green the dashboard already uses.
    final statusColor = switch (status) {
      InviteCartStatus.pending => const Color(0xFFE8A33D),
      InviteCartStatus.accepted => const Color(0xFF239B80),
      InviteCartStatus.expired => AppColors.secondaryText,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  invite.email ?? 'No email',
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 22,
                  runSpacing: 6,
                  children: [
                    _Detail('Role', invite.userType ?? '-'),
                    _Detail('Invited by', invite.invitedByEmail ?? '-'),
                    _Detail('Created', formatInviteDate(invite.createdAt)),
                    _Detail('Expires', formatInviteDate(invite.expiresAt)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(28),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 3, backgroundColor: statusColor),
                const SizedBox(width: 7),
                Text(
                  status.label,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$label  ',
        style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
