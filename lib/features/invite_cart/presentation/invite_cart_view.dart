import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trinetra_command_center/features/invite_cart/bloc/invite_cart_cubit.dart';
import 'package:trinetra_command_center/features/invite_cart/controller/invite_cart_controller.dart';
import 'package:trinetra_command_center/features/invite_cart/models/invite_cart_model.dart';
import 'package:trinetra_command_center/features/invite_cart/presentation/widgets/invite_cart_message.dart';
import 'package:trinetra_command_center/features/invite_cart/presentation/widgets/invite_cart_search_bar.dart';
import 'package:trinetra_command_center/features/invite_cart/presentation/widgets/invite_cart_shimmer.dart';
import 'package:trinetra_command_center/features/invite_cart/presentation/widgets/invite_cart_tile.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// Opens [InviteCartView] in a dialog. Call from any screen.
Future<void> showInviteCartDialog(
  BuildContext context, {
  required VoidCallback onSessionExpired,
}) {
  return showDialog(
    context: context,
    builder: (dialogContext) {
      final screenHeight = MediaQuery.of(dialogContext).size.height;
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SizedBox(
            height: (screenHeight * 0.85).clamp(360.0, 720.0),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.glacier,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.white),
              ),
              child: InviteCartView(
                onSessionExpired: onSessionExpired,
                onClose: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Entry widget of the invite_cart feature: the view-only list of invites.
/// Provides [InviteCartCubit] and loads the invites. Needs a bounded height
/// (e.g. a dialog or an Expanded).
class InviteCartView extends StatelessWidget {
  const InviteCartView({
    super.key,
    required this.onSessionExpired,
    this.onClose,
    this.cubit,
  });

  /// Called on 401. The host clears the token and goes to login.
  final VoidCallback onSessionExpired;

  /// Shows a close button in the header when set.
  final VoidCallback? onClose;

  /// Only for tests; the app lets the view create its own cubit.
  final InviteCartCubit? cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => (cubit ?? InviteCartCubit())..fetchInvites(),
      child: _InviteCartBody(
        onSessionExpired: onSessionExpired,
        onClose: onClose,
      ),
    );
  }
}

class _InviteCartBody extends StatefulWidget {
  const _InviteCartBody({required this.onSessionExpired, this.onClose});

  final VoidCallback onSessionExpired;
  final VoidCallback? onClose;

  @override
  State<_InviteCartBody> createState() => _InviteCartBodyState();
}

class _InviteCartBodyState extends State<_InviteCartBody> {
  final _searchController = TextEditingController();
  String _query = '';
  InviteCartStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InviteCartCubit>();

    return BlocConsumer<InviteCartCubit, InviteCartState>(
      listener: (context, state) {
        if (state is InviteCartSessionExpired) widget.onSessionExpired();
      },
      builder: (context, state) {
        final invites = state is InviteCartSuccess
            ? (state.data.data ?? const <InviteCartInvite>[])
            : const <InviteCartInvite>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              total: state is InviteCartSuccess
                  ? (state.data.count ?? invites.length)
                  : null,
              onRefresh: state is InviteCartLoading ? null : cubit.fetchInvites,
              onClose: widget.onClose,
            ),
            const SizedBox(height: 22),
            if (invites.isNotEmpty) ...[
              InviteCartSearchBar(
                controller: _searchController,
                onQueryChanged: (value) => setState(() => _query = value),
                invites: invites,
                selectedStatus: _selectedStatus,
                onStatusSelected: (status) =>
                    setState(() => _selectedStatus = status),
              ),
              const SizedBox(height: 16),
            ],
            Expanded(
              child: switch (state) {
                InviteCartInitial() ||
                InviteCartSessionExpired() =>
                  const SizedBox.shrink(),
                InviteCartLoading() => const InviteCartShimmer(),
                InviteCartError(:final message) => InviteCartMessage(
                    icon: Icons.error_outline_rounded,
                    message: message,
                    onRetry: cubit.fetchInvites,
                  ),
                InviteCartSuccess() => RefreshIndicator(
                    onRefresh: cubit.refreshInvites,
                    child: _buildList(invites),
                  ),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(List<InviteCartInvite> invites) {
    if (invites.isEmpty) {
      return const InviteCartMessage(
        icon: Icons.mail_outline_rounded,
        message: 'No invites yet',
      );
    }

    final visible =
        filterInvites(invites, query: _query, status: _selectedStatus);
    if (visible.isEmpty) {
      return const InviteCartMessage(
        icon: Icons.search_off_rounded,
        message: 'No invites match your search.',
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 30),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) => InviteCartTile(
        key: ValueKey(visible[index].id),
        invite: visible[index],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.total, required this.onRefresh, this.onClose});

  final int? total;
  final VoidCallback? onRefresh;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.commandBlue.withAlpha(28),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.mark_email_unread_rounded,
            color: AppColors.deepBlue,
          ),
        ),
        const SizedBox(width: 14),
        const Text(
          'Invites',
          style: TextStyle(
            color: AppColors.black,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        if (total != null) ...[
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.deepBlue.withAlpha(20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$total total',
              style: const TextStyle(
                color: AppColors.deepBlue,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
        const Spacer(),
        IconButton(
          tooltip: 'Refresh',
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded),
          color: AppColors.secondaryText,
        ),
        if (onClose != null)
          IconButton(
            tooltip: 'Close',
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
            color: AppColors.secondaryText,
          ),
      ],
    );
  }
}
