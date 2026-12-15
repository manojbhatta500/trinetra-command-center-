import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trinetra_command_center/features/all_users/bloc/all_users_cubit.dart';
import 'package:trinetra_command_center/features/all_users/controller/all_users_controller.dart';
import 'package:trinetra_command_center/features/all_users/models/all_users_model.dart';
import 'package:trinetra_command_center/features/all_users/presentation/widgets/all_users_message.dart';
import 'package:trinetra_command_center/features/all_users/presentation/widgets/all_users_search_bar.dart';
import 'package:trinetra_command_center/features/all_users/presentation/widgets/all_users_shimmer.dart';
import 'package:trinetra_command_center/features/all_users/presentation/widgets/user_tile.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// Opens [AllUsersView] in a dialog. Call from any screen.
Future<void> showAllUsersDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (dialogContext) {
      final screenHeight = MediaQuery.of(dialogContext).size.height;
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SizedBox(
            height: (screenHeight * 0.85).clamp(360.0, 720.0),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.glacier,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.white),
              ),
              child: AllUsersView(
                onClose: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Entry widget of the all_users feature: provides [AllUsersCubit] and loads
/// the users. Needs a bounded height (e.g. a dialog or an Expanded).
class AllUsersView extends StatelessWidget {
  const AllUsersView({super.key, this.onClose, this.cubit});

  /// Shows a close button in the header when set.
  final VoidCallback? onClose;

  /// Only for tests; the app lets the view create its own cubit.
  final AllUsersCubit? cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => (cubit ?? AllUsersCubit())..fetchAllUsers(),
      child: _AllUsersBody(onClose: onClose),
    );
  }
}

class _AllUsersBody extends StatefulWidget {
  const _AllUsersBody({this.onClose});

  final VoidCallback? onClose;

  @override
  State<_AllUsersBody> createState() => _AllUsersBodyState();
}

class _AllUsersBodyState extends State<_AllUsersBody> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedType;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AllUsersCubit, AllUsersState>(
      builder: (context, state) {
        final users = state is AllUsersSuccess
            ? (state.data.data ?? const <AllUsersUser>[])
            : const <AllUsersUser>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              total: state is AllUsersSuccess ? users.length : null,
              loading: state is AllUsersLoading,
              onRefresh: () => context.read<AllUsersCubit>().fetchAllUsers(),
              onClose: widget.onClose,
            ),
            const SizedBox(height: 20),
            if (state is AllUsersSuccess && users.isNotEmpty) ...[
              AllUsersSearchBar(
                controller: _searchController,
                onQueryChanged: (value) => setState(() => _query = value),
                userTypes: userTypesOf(users),
                selectedType: _selectedType,
                onTypeSelected: (type) => setState(() => _selectedType = type),
              ),
              const SizedBox(height: 16),
            ],
            Expanded(
              child: switch (state) {
                AllUsersInitial() => const SizedBox.shrink(),
                AllUsersLoading() => const AllUsersShimmer(),
                AllUsersError(:final message) => AllUsersMessage(
                    icon: Icons.cloud_off_rounded,
                    message: message,
                    actionLabel: 'Retry',
                    onAction: () =>
                        context.read<AllUsersCubit>().fetchAllUsers(),
                  ),
                AllUsersSuccess() => _buildList(users),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(List<AllUsersUser> users) {
    if (users.isEmpty) {
      return const AllUsersMessage(
        icon: Icons.group_off_rounded,
        message: 'No users found.',
      );
    }

    final visible = filterUsers(users, query: _query, userType: _selectedType);
    if (visible.isEmpty) {
      return const AllUsersMessage(
        icon: Icons.search_off_rounded,
        message: 'No users match your search.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Showing ${visible.length} of ${users.length}',
          style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.separated(
            itemCount: visible.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) => UserTile(user: visible[index]),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.total,
    required this.loading,
    required this.onRefresh,
    this.onClose,
  });

  final int? total;
  final bool loading;
  final VoidCallback onRefresh;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.commandBlue.withAlpha(28),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.group_rounded, color: AppColors.deepBlue),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'USER DIRECTORY',
                style: TextStyle(
                  color: AppColors.commandBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                total == null ? 'All Users' : 'All Users ($total)',
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh',
          onPressed: loading ? null : onRefresh,
          icon: const Icon(Icons.refresh_rounded, color: AppColors.secondaryText),
        ),
        if (onClose != null)
          IconButton(
            tooltip: 'Close',
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: AppColors.secondaryText),
          ),
      ],
    );
  }
}
