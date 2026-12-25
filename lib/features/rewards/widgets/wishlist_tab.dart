import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/slide_fade_in.dart';
import 'package:earnjoy/features/rewards/providers/reward_provider.dart';
import 'package:earnjoy/features/rewards/widgets/reward_card.dart';
import 'package:earnjoy/features/rewards/widgets/reward_category_filter.dart';
import 'package:earnjoy/features/rewards/widgets/reward_form_sheet.dart';

class WishlistTab extends StatelessWidget {
  final double userBalance;
  final bool showArchive;
  final VoidCallback onToggleArchive;
  final void Function(int id, String name, double cost) onConfirmRedeem;

  const WishlistTab({
    super.key,
    required this.userBalance,
    required this.showArchive,
    required this.onToggleArchive,
    required this.onConfirmRedeem,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RewardProvider>();
    final filtered = provider.filteredRewards;
    final archived = provider.archivedRewards;

    return Column(
      children: [
        RewardCategoryFilter(
          selectedCategory: provider.wishlistCategoryFilter,
          onSelect: provider.setWishlistCategoryFilter,
        ),
        const SizedBox(height: AppSpacing.smd),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              0,
              AppSpacing.screenH,
              AppSpacing.lg,
            ),
            children: [
              if (filtered.isEmpty)
                const AppEmptyState(
                  emoji: '🎁',
                  title: 'Wishlist Kosong',
                  subtitle:
                      'Tambahkan reward impianmu atau pilih template di tab Katalog.',
                )
              else
                ...filtered.asMap().entries.map((entry) {
                  final r = entry.value;
                  return SlideFadeIn(
                    index: entry.key,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: RewardCard(
                        reward: r,
                        userBalance: userBalance,
                        blockReason: provider.getBlockReason(r),
                        monthlyRedeemCount: provider.monthlyRedeemCount(r),
                        onRedeem: () => onConfirmRedeem(r.id, r.name, r.pointCost),
                        onEdit: () => RewardFormSheet.show(context, reward: r),
                        onArchive: () => provider.archiveReward(r.id),
                        onDelete: () => provider.deleteReward(r.id),
                      ),
                    ),
                  );
                }),
              if (archived.isNotEmpty) ...[
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: onToggleArchive,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Row(
                      children: [
                        FaIcon(
                          showArchive
                              ? FontAwesomeIcons.chevronUp
                              : FontAwesomeIcons.chevronDown,
                          size: 12,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${archived.length} reward diarsipkan',
                          style: AppText.label,
                        ),
                      ],
                    ),
                  ),
                ),
                if (showArchive)
                  ...archived.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Opacity(
                        opacity: 0.72,
                        child: RewardCard(
                          reward: r,
                          userBalance: userBalance,
                          blockReason: provider.getBlockReason(r),
                          monthlyRedeemCount: provider.monthlyRedeemCount(r),
                          onUnarchive: () => provider.unarchiveReward(r.id),
                          onDelete: () => provider.deleteReward(r.id),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
