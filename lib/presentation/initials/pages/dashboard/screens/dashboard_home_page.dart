import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trinetra_command_center/blocs/my_cred/my_cred_cubit.dart';
import 'package:trinetra_command_center/features/all_users/presentation/all_users_view.dart';
import 'package:trinetra_command_center/features/invite/presentation/invite_view.dart';
import 'package:trinetra_command_center/features/invite_cart/presentation/invite_cart_view.dart';
import 'package:trinetra_command_center/presentation/initials/pages/login/login.dart';
import 'package:trinetra_command_center/utils/storage_manager.dart';
import 'package:trinetra_command_center/utils/theme.dart';
import 'package:trinetra_command_center/utils/util.dart';

// ---------------------------------------------------------------------------
// Dashboard Home Page
// ---------------------------------------------------------------------------

class DashboardHomePage extends StatelessWidget {
  const DashboardHomePage({super.key});

  /// The backend rejected the token: forget it and start again at login.
  Future<void> _endSession(BuildContext context) async {
    await StorageManager.remove(StorageManager.tokenKey);
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final showInvites = context.select<MyCredCubit, bool>((cubit) {
      final state = cubit.state;
      return state is MyCredSuccess && isSuperadmin(state.data.user?.userType);
    });

    final cards = [
      FeatureCard(
        title: 'Invite User',
        subtitle: 'Team Access',
        description: 'Invite someone by email and choose their role.',
        icon: Icons.person_add_alt_1_rounded,
        accent: const Color(0xFF329AC5),
        badgeText: 'Ready',
        onTap: () => showInviteDialog(context),
      ),
      FeatureCard(
        title: 'All Users',
        subtitle: 'User Directory',
        description: 'Browse and search every registered user.',
        icon: Icons.group_rounded,
        accent: const Color(0xFF239B80),
        badgeText: 'Live',
        onTap: () => showAllUsersDialog(context),
      ),
      if (showInvites)
        FeatureCard(
          title: 'Invites',
          subtitle: 'Invite Tracking',
          description: 'See who was invited and who has accepted.',
          icon: Icons.mark_email_unread_rounded,
          accent: const Color(0xFFE8A33D),
          badgeText: 'Live',
          onTap: () => showInviteCartDialog(
            context,
            onSessionExpired: () => _endSession(context),
          ),
        ),
    ];

    return PagePadding(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageIntro(
            eyebrow: 'JASHALING COMMAND',
            title: 'System Control',
            subtitle: 'Manage node provisioning and real-time network telemetry.',
          ),
          const SizedBox(height: 8),
          _CardGrid(cards: cards),
        ],
      ),
    );
  }
}

/// Cards two per row, all the same size.
class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < cards.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 20),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[i]),
                const SizedBox(width: 20),
                Expanded(
                  child: i + 1 < cards.length
                      ? cards[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Feature Card Widget (Visual-First & Minimal)
// ---------------------------------------------------------------------------

class FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color accent;
  final String badgeText;
  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.accent,
    required this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(225),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF245B77).withAlpha(12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accent.withAlpha(20),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: accent, size: 24),
                  ),
                  // Visual status badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: accent.withAlpha(15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          badgeText,
                          style: TextStyle(
                            color: accent,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                subtitle.toUpperCase(),
                style: TextStyle(
                  color: accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'Launch operation',
                    style: TextStyle(
                      color: AppColors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.black,
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout Helpers
// ---------------------------------------------------------------------------

class PageIntro extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const PageIntro({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: TextStyle(
              color: AppColors.skyBlue,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              color: AppColors.black,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class PagePadding extends StatelessWidget {
  final Widget child;
  const PagePadding({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(30, 14, 30, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: child,
        ),
      ),
    );
  }
}