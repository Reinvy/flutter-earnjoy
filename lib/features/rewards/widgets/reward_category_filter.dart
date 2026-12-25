import 'package:flutter/material.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/data/models/reward.dart';

class RewardCategoryFilter extends StatelessWidget {
  final String? selectedCategory;
  final ValueChanged<String?> onSelect;

  const RewardCategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
        children: [
          _FilterPill(
            label: 'Semua',
            emoji: '✨',
            isSelected: selectedCategory == null,
            onTap: () => onSelect(null),
          ),
          const SizedBox(width: 6),
          ...RewardCategory.all.map((cat) {
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _FilterPill(
                label: RewardCategory.label(cat),
                emoji: RewardCategory.emoji(cat),
                isSelected: selectedCategory == cat,
                onTap: () => onSelect(selectedCategory == cat ? null : cat),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Ink(
        decoration: BoxDecoration(
          gradient: isSelected ? AppGradients.primary : null,
          color: isSelected ? null : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.glassBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                '$emoji $label',
                style: AppText.caption.copyWith(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
