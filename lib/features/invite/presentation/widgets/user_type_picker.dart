import 'package:flutter/material.dart';
import 'package:trinetra_command_center/features/invite/models/invite_models.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// One selectable row per user type, showing its name and description.
class UserTypePicker extends StatelessWidget {
  const UserTypePicker({
    super.key,
    required this.types,
    required this.selectedId,
    required this.onSelected,
    this.enabled = true,
  });

  final List<InviteUserType> types;
  final int? selectedId;
  final ValueChanged<int> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final type in types) ...[
          _UserTypeOption(
            type: type,
            selected: type.id == selectedId,
            onTap: enabled ? () => onSelected(type.id!) : null,
          ),
          if (type != types.last) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _UserTypeOption extends StatelessWidget {
  const _UserTypeOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final InviteUserType type;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.commandBlue.withAlpha(22)
                : AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.commandBlue : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? AppColors.deepBlue : AppColors.secondaryText,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.name ?? '',
                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if ((type.desc ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        type.desc!,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
