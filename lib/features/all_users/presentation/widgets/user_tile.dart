import 'package:flutter/material.dart';
import 'package:trinetra_command_center/features/all_users/controller/all_users_controller.dart';
import 'package:trinetra_command_center/features/all_users/models/all_users_model.dart';
import 'package:trinetra_command_center/utils/theme.dart';

class UserTile extends StatelessWidget {
  const UserTile({super.key, required this.user});

  final AllUsersUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.commandBlue.withAlpha(28),
            child: Text(
              userInitial(user),
              style: const TextStyle(
                color: AppColors.deepBlue,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  user.email ?? 'No email',
                  maxLines: 1,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'ID #${user.id ?? '-'}  ·  Joined ${formatJoinedDate(user.createdAt)}',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _UserTypeBadge(label: user.userType ?? 'Unknown'),
        ],
      ),
    );
  }
}

class _UserTypeBadge extends StatelessWidget {
  const _UserTypeBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.deepBlue.withAlpha(16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
