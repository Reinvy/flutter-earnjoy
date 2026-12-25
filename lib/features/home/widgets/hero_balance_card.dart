import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/animated_counter.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_progress_bar.dart';

class HeroBalanceCard extends StatelessWidget {
  final double balance;
  final int level;
  final String tierLabel;
  final String tierKey;
  final double xp;
  final double xpForNext;
  final double xpProgress;
  final double todayEarned;
  final double dailyTarget;

  const HeroBalanceCard({
    super.key,
    required this.balance,
    required this.level,
    required this.tierLabel,
    required this.tierKey,
    required this.xp,
    required this.xpForNext,
    required this.xpProgress,
    required this.todayEarned,
    required this.dailyTarget,
  });

  @override
  Widget build(BuildContext context) {
    final tierColor = AppColors.tierColorFor(tierKey);
    final dailyProgress =
        dailyTarget > 0 ? (todayEarned / dailyTarget).clamp(0.0, 1.0) : 0.0;

    return AppCard(
      variant: AppCardVariant.highlighted,
      accentColor: AppColors.primary,
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Saldo Poin', style: AppText.caption),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: tierColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: tierColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(FontAwesomeIcons.solidStar, size: 10, color: tierColor),
                    const SizedBox(width: 5),
                    Text(
                      'Lv.$level · $tierLabel',
                      style: AppText.label.copyWith(color: tierColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ShaderMask(
            shaderCallback: (rect) => AppGradients.primary.createShader(rect),
            blendMode: BlendMode.srcIn,
            child: AnimatedCounter(
              value: balance,
              style: AppText.displayLarge.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Target Harian
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Target Hari Ini', style: AppText.caption),
              Text(
                '${todayEarned.toPointsLabel} / ${dailyTarget.toPointsLabel} pts',
                style: AppText.label.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppProgressBar(
            progress: dailyProgress,
            height: 7,
            color: dailyProgress >= 1.0 ? AppColors.success : null,
          ),
          const SizedBox(height: AppSpacing.smd),
          // XP menuju level berikutnya
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('XP ke Level ${level + 1}', style: AppText.caption),
              Text(
                '${xp.toPointsLabel} / ${xpForNext.toPointsLabel} XP',
                style: AppText.caption.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppProgressBar(
            progress: xpProgress,
            height: 5,
            color: tierColor,
            trackColor: tierColor.withValues(alpha: 0.16),
          ),
        ],
      ),
    );
  }
}
