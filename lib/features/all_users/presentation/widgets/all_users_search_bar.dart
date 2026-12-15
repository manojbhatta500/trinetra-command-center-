import 'package:flutter/material.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// Search field + one chip per user type ("All" clears the type filter).
class AllUsersSearchBar extends StatelessWidget {
  const AllUsersSearchBar({
    super.key,
    required this.controller,
    required this.onQueryChanged,
    required this.userTypes,
    required this.selectedType,
    required this.onTypeSelected,
  });

  final TextEditingController controller;
  final ValueChanged<String> onQueryChanged;
  final List<String> userTypes;
  final String? selectedType;
  final ValueChanged<String?> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          onChanged: onQueryChanged,
          decoration: InputDecoration(
            hintText: 'Search by email, user type or ID',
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
        if (userTypes.length > 1) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip('All', selectedType == null, () => onTypeSelected(null)),
              for (final type in userTypes)
                _chip(type, selectedType == type, () => onTypeSelected(type)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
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
