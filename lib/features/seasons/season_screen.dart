import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/app_progress_bar.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/features/seasons/providers/season_provider.dart';

class SeasonScreen extends StatelessWidget {
  const SeasonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SeasonProvider>();
    final activeSeason = provider.activeSeason;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Musim Aktif')),
      body: activeSeason == null
          ? const AppEmptyState(
              icon: FontAwesomeIcons.trophy,
              title: 'Belum Ada Musim Aktif',
              subtitle: 'Musim baru akan segera dimulai.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.md,
                AppSpacing.screenH,
                AppSpacing.xxl,
              ),
              children: [
                AppCard(
                  variant: AppCardVariant.highlighted,
                  accentColor: AppColors.primaryLight,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CenteredIconBadge(
                            icon: FontAwesomeIcons.trophy,
                            color: Colors.white,
                            gradient: AppGradients.primary,
                            size: 52,
                            iconSize: 22,
                            circle: true,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activeSeason.name,
                                  style: AppText.headline.copyWith(fontSize: 18),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${provider.daysRemaining} hari tersisa',
                                  style: AppText.caption.copyWith(
                                    color: AppColors.primaryLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('XP Musim Ini', style: AppText.caption),
                          Text(
                            '${provider.xpEarned.toPointsLabel} XP',
                            style: AppText.title.copyWith(
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppProgressBar(
                        progress: provider.overallProgress,
                        height: 10,
                      ),
                      if (provider.nextMilestone != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Berikutnya: ${provider.nextMilestone!.title} '
                          '(${provider.nextMilestone!.xpRequired.toPointsLabel} XP)',
                          style: AppText.caption,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                const Text('Milestone Season Pass', style: AppText.title),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Bonus poin diberikan otomatis setiap kali XP musim melewati target.',
                  style: AppText.caption,
                ),
                const SizedBox(height: AppSpacing.md),
                ...provider.milestones.map((m) {
                  final unlocked = provider.milestoneReached >= m.index;
                  final progress = (provider.xpEarned / m.xpRequired).clamp(0.0, 1.0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      variant: unlocked
                          ? AppCardVariant.semantic
                          : AppCardVariant.standard,
                      accentColor: unlocked ? AppColors.success : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CenteredIconBadge(
                                icon: unlocked
                                    ? FontAwesomeIcons.check
                                    : FontAwesomeIcons.lock,
                                color: unlocked
                                    ? AppColors.success
                                    : AppColors.textDisabled,
                                size: 36,
                                iconSize: 14,
                                circle: true,
                              ),
                              const SizedBox(width: AppSpacing.smd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.title,
                                      style: AppText.subtitle.copyWith(
                                        color: unlocked
                                            ? AppColors.textPrimary
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      'Target: ${m.xpRequired.toPointsLabel} XP',
                                      style: AppText.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: unlocked
                                      ? AppColors.success.withValues(alpha: 0.16)
                                      : AppColors.primaryDim,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.full),
                                ),
                                child: Text(
                                  '+${m.bonusPoints.toPointsLabel} pts',
                                  style: AppText.label.copyWith(
                                    color: unlocked
                                        ? AppColors.success
                                        : AppColors.primaryLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!unlocked) ...[
                            const SizedBox(height: AppSpacing.sm),
                            AppProgressBar(progress: progress, height: 5),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
