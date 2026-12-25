import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/animated_counter.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_progress_bar.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

class PointsWalletCard extends StatelessWidget {
  final double userBalance;
  final double budgetUsed;
  final double monthlyBudget;
  final int readyCount;

  const PointsWalletCard({
    super.key,
    required this.userBalance,
    required this.budgetUsed,
    required this.monthlyBudget,
    required this.readyCount,
  });

  @override
  Widget build(BuildContext context) {
    final hasReady = readyCount > 0;
    final hasBudget = monthlyBudget > 0;
    final budgetProgress =
        hasBudget ? (budgetUsed / monthlyBudget).clamp(0.0, 1.0) : 0.0;
    final isOverBudget = hasBudget && budgetUsed >= monthlyBudget;

    return AppCard(
      variant: hasReady ? AppCardVariant.highlighted : AppCardVariant.standard,
      accentColor: AppColors.primary,
      borderRadius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CenteredIconBadge(
                icon: FontAwesomeIcons.coins,
                color: AppColors.primaryLight,
                size: 44,
                iconSize: 20,
                circle: true,
              ),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Saldo Poin', style: AppText.caption),
                    AnimatedCounter(
                      value: userBalance,
                      suffix: ' pts',
                      style: AppText.displaySmall.copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
              if (hasReady)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDim,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.gift,
                        size: 10,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$readyCount siap ditukar',
                        style: AppText.label.copyWith(
                          color: AppColors.primaryLight,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (hasBudget) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.smd),
              child: Divider(),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Budget Bulanan', style: AppText.caption),
                Text(
                  '${budgetUsed.toPointsLabel} / ${monthlyBudget.toPointsLabel} pts',
                  style: AppText.label.copyWith(
                    color: isOverBudget
                        ? AppColors.error
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            AppProgressBar(
              progress: budgetProgress,
              height: 6,
              color: isOverBudget ? AppColors.error : null,
            ),
          ],
        ],
      ),
    );
  }
}
