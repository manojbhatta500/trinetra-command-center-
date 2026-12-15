import 'package:flutter/material.dart';
import 'package:trinetra_command_center/features/invite_cart/controller/invite_cart_controller.dart';
import 'package:trinetra_command_center/features/invite_cart/models/invite_cart_model.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// Search field + one chip per status, with how many invites it has.
class InviteCartSearchBar extends StatelessWidget {
  const InviteCartSearchBar({
    super.key,
    required this.controller,
    required this.onQueryChanged,
    required this.invites,
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  final TextEditingController controller;
  final ValueChanged<String> onQueryChanged;
  final List<InviteCartInvite> invites;
  final InviteCartStatus? selectedStatus;
  final ValueChanged<InviteCartStatus?> onStatusSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          onChanged: onQueryChanged,
          decoration: InputDecoration(
            hintText: 'Search by email, role or inviter',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, _) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        controller.clear();
                        onQueryChanged('');
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('All', invites.length, null),
            for (final status in InviteCartStatus.values)
              _chip(status.label, countByStatus(invites, status), status),
          ],
        ),
      ],
    );
  }

  Widget _chip(String label, int count, InviteCartStatus? status) {
    final selected = selectedStatus == status;
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: selected,
      onSelected: (_) => onStatusSelected(status),
      showCheckmark: false,
      selectedColor: AppColors.commandBlue.withAlpha(40),
      backgroundColor: AppColors.white,
      side: const BorderSide(color: AppColors.border),
      labelStyle: TextStyle(
        color: selected ? AppColors.deepBlue : AppColors.secondaryText,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    );
  }
}
