import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/domain/services/reward_service.dart';

class RewardCard extends StatelessWidget {
  final Reward reward;
  final double userBalance;
  final RewardRedeemBlockReason blockReason;
  final int monthlyRedeemCount;
  final VoidCallback? onRedeem;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;
  final VoidCallback? onUnarchive;
  final VoidCallback? onDelete;

  const RewardCard({
    super.key,
    required this.reward,
    required this.userBalance,
    required this.blockReason,
    this.monthlyRedeemCount = 0,
    this.onRedeem,
    this.onEdit,
    this.onArchive,
    this.onUnarchive,
    this.onDelete,
  });

  bool get _canRedeem => blockReason == RewardRedeemBlockReason.none;

  @override
  Widget build(BuildContext context) {
    final isRedeemed = reward.isRedeemed && reward.recurrenceType == RecurrenceType.once;
    final progress = reward.progressFractionForBalance(userBalance);
    final catColor = AppColors.rewardColorForCategory(reward.category);

    return AppCard(
      variant: _canRedeem
          ? AppCardVariant.highlighted
          : isRedeemed
              ? AppCardVariant.semantic
              : AppCardVariant.standard,
      accentColor: isRedeemed ? AppColors.success : AppColors.primary,
      onTap: _canRedeem ? onRedeem : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Circular progress around emoji
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      value: isRedeemed ? 1.0 : progress,
                      strokeWidth: 3,
                      backgroundColor: AppColors.primaryDim,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isRedeemed
                            ? AppColors.success
                            : _canRedeem
                                ? AppColors.primary
                                : AppColors.primaryLight.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isRedeemed
                          ? AppColors.success.withValues(alpha: 0.14)
                          : _canRedeem
                              ? AppColors.primaryDim
                              : AppColors.surfaceHigh,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      reward.iconEmoji,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reward.name,
                      style: AppText.subtitle.copyWith(
                        decoration:
                            isRedeemed ? TextDecoration.lineThrough : null,
                        color: isRedeemed
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _MiniChip(
                          label:
                              '${RewardCategory.emoji(reward.category)} ${RewardCategory.label(reward.category)}',
                          color: catColor,
                        ),
                        if (reward.recurrenceType != RecurrenceType.once)
                          _MiniChip(
                            label: AppStrings.recurrenceLabel(
                              reward.recurrenceType,
                              intervalDays: reward.recurrenceIntervalDays,
                              monthlyLimit: reward.monthlyLimit,
                            ),
                            color: AppColors.warning,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onEdit != null ||
                  onArchive != null ||
                  onUnarchive != null ||
                  onDelete != null)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  color: AppColors.surfaceElevated,
                  icon: const FaIcon(
                    FontAwesomeIcons.ellipsisVertical,
                    size: 14,
                    color: AppColors.textDisabled,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') onEdit?.call();
                    if (value == 'archive') onArchive?.call();
                    if (value == 'unarchive') onUnarchive?.call();
                    if (value == 'delete') onDelete?.call();
                  },
                  itemBuilder: (_) => [
                    if (onEdit != null && !isRedeemed)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            FaIcon(FontAwesomeIcons.pen, size: 13),
                            SizedBox(width: 8),
                            Text('Ubah'),
                          ],
                        ),
                      ),
                    if (onArchive != null)
                      const PopupMenuItem(
                        value: 'archive',
                        child: Row(
                          children: [
                            FaIcon(FontAwesomeIcons.boxArchive, size: 13),
                            SizedBox(width: 8),
                            Text('Arsipkan'),
                          ],
                        ),
                      ),
                    if (onUnarchive != null)
                      const PopupMenuItem(
                        value: 'unarchive',
                        child: Row(
                          children: [
                            FaIcon(FontAwesomeIcons.rotateLeft, size: 13),
                            SizedBox(width: 8),
                            Text('Pulihkan'),
                          ],
                        ),
                      ),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            FaIcon(
                              FontAwesomeIcons.trash,
                              size: 13,
                              color: AppColors.error,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Hapus',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.smd),

          // Status badge sesuai kondisi nyata
          if (_statusBanner() != null) ...[
            _statusBanner()!,
            const SizedBox(height: AppSpacing.sm),
          ],

          // Progress saldo
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${userBalance.clamp(0.0, reward.pointCost).toPointsLabel} / ${reward.pointCost.toPointsLabel} pts',
                style: AppText.caption,
              ),
              if (!isRedeemed)
                Text(
                  '${(progress * 100).round()}%',
                  style: AppText.label.copyWith(
                    color: _canRedeem
                        ? AppColors.primaryLight
                        : AppColors.textDisabled,
                  ),
                ),
            ],
          ),

          if (_canRedeem && onRedeem != null) ...[
            const SizedBox(height: AppSpacing.smd),
            Container(
              height: 38,
              decoration: BoxDecoration(
                gradient: AppGradients.primary,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(FontAwesomeIcons.gift, color: Colors.white, size: 12),
                    SizedBox(width: 6),
                    Text(
                      'Tukar Reward',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (reward.timesRedeemed > 0 &&
              reward.recurrenceType != RecurrenceType.once) ...[
            const SizedBox(height: 6),
            Text(
              'Ditukar ${reward.timesRedeemed}x'
              '${reward.recurrenceType == RecurrenceType.limited ? ' (bulan ini: $monthlyRedeemCount/${reward.monthlyLimit ?? 1})' : ''}',
              style: AppText.caption.copyWith(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  Widget? _statusBanner() {
    return switch (blockReason) {
      RewardRedeemBlockReason.alreadyRedeemed => const _StatusPill(
          icon: FontAwesomeIcons.circleCheck,
          label: 'Sudah Ditukar',
          color: AppColors.success,
        ),
      RewardRedeemBlockReason.scheduledInFuture => _StatusPill(
          icon: FontAwesomeIcons.calendarDay,
          label: 'Terjadwal ${reward.scheduledDaysLeft ?? 0} hari lagi',
          color: AppColors.info,
        ),
      RewardRedeemBlockReason.recurringCooldown => _StatusPill(
          icon: FontAwesomeIcons.stopwatch,
          label: 'Jeda ulang: ${reward.recurringCooldownDaysLeft} hari lagi',
          color: AppColors.warning,
        ),
      RewardRedeemBlockReason.monthlyLimitReached => const _StatusPill(
          icon: FontAwesomeIcons.ban,
          label: 'Batas bulan ini tercapai',
          color: AppColors.error,
        ),
      RewardRedeemBlockReason.monthlyBudgetExceeded => const _StatusPill(
          icon: FontAwesomeIcons.wallet,
          label: 'Melebihi sisa budget bulanan',
          color: AppColors.warning,
        ),
      _ => null,
    };
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        label,
        style: AppText.label.copyWith(color: color, fontSize: 10),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final Color color;

  const _StatusPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(icon, size: 11, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppText.label.copyWith(color: color, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
