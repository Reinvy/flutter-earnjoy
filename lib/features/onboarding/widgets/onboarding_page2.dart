import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

class _GoalOption {
  final FaIconData icon;
  final String key;
  const _GoalOption(this.icon, this.key);
}

const _goals = [
  _GoalOption(FontAwesomeIcons.briefcase, 'Work'),
  _GoalOption(FontAwesomeIcons.graduationCap, 'Study'),
  _GoalOption(FontAwesomeIcons.dumbbell, 'Health'),
  _GoalOption(FontAwesomeIcons.coins, 'Finance'),
  _GoalOption(FontAwesomeIcons.spa, 'Balance'),
];

class OnboardingPage2 extends StatefulWidget {
  final TextEditingController nameController;
  final Set<String> selectedGoals;
  final ValueChanged<String> onGoalToggled;
  final VoidCallback onNext;

  const OnboardingPage2({
    super.key,
    required this.nameController,
    required this.selectedGoals,
    required this.onGoalToggled,
    required this.onNext,
  });

  @override
  State<OnboardingPage2> createState() => _OnboardingPage2State();
}

class _OnboardingPage2State extends State<OnboardingPage2> {
  bool get _canProceed =>
      widget.nameController.text.trim().isNotEmpty &&
      widget.selectedGoals.isNotEmpty;

  void _onNameChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    widget.nameController.removeListener(_onNameChanged);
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
              icon: FontAwesomeIcons.user,
              color: Colors.white,
              gradient: AppGradients.primary,
              size: 72,
              iconSize: 28,
              circle: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Center(
            child: Text('Siapa kamu?', style: AppText.displaySmall),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Center(
            child: Text(
              'Bantu kami menyesuaikan misi dan target untukmu.',
              style: AppText.body,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: widget.nameController,
            label: 'Nama panggilan',
            hint: 'Contoh: Rizky',
            prefixIcon: FontAwesomeIcons.idBadge,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              const Expanded(
                child: Text('Tujuan utamamu', style: AppText.title),
              ),
              if (widget.selectedGoals.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    '${widget.selectedGoals.length}/3 dipilih',
                    style: AppText.label.copyWith(color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Pilih 1–3 tujuan yang paling penting bagimu.',
            style: AppText.caption,
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._goals.map((g) {
            final isSelected = widget.selectedGoals.contains(g.key);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                variant: isSelected
                    ? AppCardVariant.highlighted
                    : AppCardVariant.standard,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.smd,
                ),
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onGoalToggled(g.key);
                },
                child: Row(
                  children: [
                    CenteredIconBadge(
                      icon: g.icon,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 38,
                      iconSize: 16,
                    ),
                    const SizedBox(width: AppSpacing.smd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.goalLabel(g.key),
                            style: AppText.subtitle.copyWith(
                              color: isSelected
                                  ? AppColors.primaryLight
                                  : AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            AppStrings.goalDescription(g.key),
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: isSelected ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: const FaIcon(
                        FontAwesomeIcons.solidCircleCheck,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.md),
          AppGradientButton(
            label: 'Lanjut',
            icon: FontAwesomeIcons.arrowRight,
            onTap: _canProceed ? widget.onNext : null,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
