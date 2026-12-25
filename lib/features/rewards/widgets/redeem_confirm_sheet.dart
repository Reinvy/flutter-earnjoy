import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_bottom_sheet.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

class RedeemConfirmSheet extends StatelessWidget {
  final String rewardName;
  final double rewardCost;
  final double userBalance;

  const RedeemConfirmSheet({
    super.key,
    required this.rewardName,
    required this.rewardCost,
    required this.userBalance,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String rewardName,
    required double rewardCost,
    required double userBalance,
  }) {
    return AppBottomSheet.show<bool>(
      context: context,
      builder: (_) => RedeemConfirmSheet(
        rewardName: rewardName,
        rewardCost: rewardCost,
        userBalance: userBalance,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balanceAfter = (userBalance - rewardCost).clamp(0.0, double.infinity);

    return AppBottomSheet(
      child: Column(
        children: [
          const CenteredIconBadge(
            icon: FontAwesomeIcons.gift,
            color: Colors.white,
            gradient: AppGradients.primary,
            size: 62,
            iconSize: 26,
            borderRadius: AppRadius.md,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Tukar Reward?', style: AppText.headline),
          const SizedBox(height: 4),
          Text(
            rewardName,
            style: AppText.body,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            variant: AppCardVariant.subtle,
            child: Column(
              children: [
                _RowItem(
                  label: 'Biaya Tukar',
                  value: '${rewardCost.toPointsLabel} pts',
                  color: AppColors.primaryLight,
                ),
                const SizedBox(height: AppSpacing.sm),
                _RowItem(
                  label: 'Saldo Saat Ini',
                  value: '${userBalance.toPointsLabel} pts',
                  color: AppColors.textPrimary,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Divider(),
                ),
                _RowItem(
                  label: 'Sisa Saldo',
                  value: '${balanceAfter.toPointsLabel} pts',
                  color: AppColors.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppGradientButton(
            label: 'Tukar Sekarang',
            icon: FontAwesomeIcons.check,
            onTap: () => Navigator.pop(context, true),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _RowItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.body),
        Text(value, style: AppText.subtitle.copyWith(color: color)),
      ],
    );
  }
}
