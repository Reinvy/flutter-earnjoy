import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

class _RewardCatOption {
  final String emoji;
  final String label;
  const _RewardCatOption(this.emoji, this.label);
}

const _categories = [
  _RewardCatOption('🍔', 'Kuliner'),
  _RewardCatOption('🎮', 'Hiburan'),
  _RewardCatOption('🛍️', 'Belanja'),
  _RewardCatOption('✈️', 'Pengalaman'),
  _RewardCatOption('📚', 'Belajar'),
  _RewardCatOption('💤', 'Istirahat'),
];

class OnboardingPage3 extends StatefulWidget {
  final TextEditingController dreamRewardController;
  final String selectedCategoryEmoji;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onNext;

  const OnboardingPage3({
    super.key,
    required this.dreamRewardController,
    required this.selectedCategoryEmoji,
    required this.onCategorySelected,
    required this.onNext,
  });

  @override
  State<OnboardingPage3> createState() => _OnboardingPage3State();
}

class _OnboardingPage3State extends State<OnboardingPage3> {
  bool get _canProceed => widget.dreamRewardController.text.trim().isNotEmpty;

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.dreamRewardController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.dreamRewardController.removeListener(_onTextChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.md),
          const Center(
            child: CenteredIconBadge(
              icon: FontAwesomeIcons.gift,
              color: Colors.white,
              gradient: AppGradients.primary,
              size: 72,
              iconSize: 28,
              circle: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Center(
            child: Text('Reward Impianmu', style: AppText.displaySmall),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Center(
            child: Text(
              'Otomatis ditambahkan ke Wishlist (estimasi 500 pts)\ndan bisa kamu ubah kapan saja.',
              style: AppText.body,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: widget.dreamRewardController,
            label: 'Nama reward pertama',
            hint: 'Contoh: Makan di Restoran Favorit',
            prefixIcon: FontAwesomeIcons.solidHeart,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Kategori', style: AppText.title),
          const SizedBox(height: AppSpacing.xs),
          const Text('Pilih yang paling sesuai.', style: AppText.caption),
          const SizedBox(height: AppSpacing.sm),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.45,
            children: _categories.map((cat) {
              final isSelected = widget.selectedCategoryEmoji == cat.emoji;
              return AppCard(
                variant: isSelected
                    ? AppCardVariant.highlighted
                    : AppCardVariant.standard,
                padding: const EdgeInsets.all(AppSpacing.xs),
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onCategorySelected(cat.emoji);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(cat.emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(height: 2),
                    Text(
                      cat.label,
                      style: AppText.label.copyWith(
                        fontSize: 10,
                        color: isSelected
                            ? AppColors.primaryLight
                            : AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          if (_canProceed) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              variant: AppCardVariant.semantic,
              accentColor: AppColors.success,
              child: Row(
                children: [
                  Text(
                    widget.selectedCategoryEmoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(width: AppSpacing.smd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.dreamRewardController.text.trim(),
                          style: AppText.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Siap masuk ke Wishlist pertamamu!',
                          style: AppText.caption.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppGradientButton(
            label: 'Lanjut',
            icon: FontAwesomeIcons.arrowRight,
            onTap: _canProceed ? widget.onNext : null,
          ),
          Center(
            child: TextButton(
              onPressed: widget.onNext,
              child: const Text(
                'Lewati, atur nanti',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
