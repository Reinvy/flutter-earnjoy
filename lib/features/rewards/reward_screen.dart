import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_pill_tab_bar.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/features/home/providers/user_provider.dart';
import 'package:earnjoy/features/rewards/providers/reward_provider.dart';
import 'package:earnjoy/features/rewards/widgets/celebration_overlay.dart';
import 'package:earnjoy/features/rewards/widgets/points_wallet_card.dart';
import 'package:earnjoy/features/rewards/widgets/redeem_confirm_sheet.dart';
import 'package:earnjoy/features/rewards/widgets/reward_form_sheet.dart';
import 'package:earnjoy/features/rewards/widgets/shop_tab.dart';
import 'package:earnjoy/features/rewards/widgets/wishlist_tab.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _showArchive = false;
  bool _showCelebration = false;
  String _redeemedName = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmRedeem(
    int rewardId,
    String name,
    double cost,
    double balance,
  ) async {
    final confirmed = await RedeemConfirmSheet.show(
      context,
      rewardName: name,
      rewardCost: cost,
      userBalance: balance,
    );
    if (confirmed != true || !mounted) return;

    final redeemed = context.read<RewardProvider>().redeem(rewardId);
    if (redeemed == null) {
      AppSnackBar.show(
        context,
        'Penukaran tidak dapat diproses. Cek saldo atau batas budget bulananmu.',
        type: AppSnackBarType.error,
      );
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() {
      _showCelebration = true;
      _redeemedName = name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userBalance =
        context.select<UserProvider, double>((p) => p.user.pointBalance);
    final rewardProvider = context.watch<RewardProvider>();

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    AppSpacing.md,
                    AppSpacing.screenH,
                    0,
                  ),
                  child: PointsWalletCard(
                    userBalance: userBalance,
                    budgetUsed: rewardProvider.monthlyBudgetUsed,
                    monthlyBudget: rewardProvider.monthlyBudget,
                    readyCount: rewardProvider.readyCount,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPillTabBar(
                  controller: _tabController,
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenH,
                  ),
                  items: const [
                    AppPillTabItem(
                      label: 'Wishlist',
                      icon: FontAwesomeIcons.solidHeart,
                    ),
                    AppPillTabItem(
                      label: 'Katalog',
                      icon: FontAwesomeIcons.store,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.smd),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      WishlistTab(
                        userBalance: userBalance,
                        showArchive: _showArchive,
                        onToggleArchive: () =>
                            setState(() => _showArchive = !_showArchive),
                        onConfirmRedeem: (id, name, cost) =>
                            _confirmRedeem(id, name, cost, userBalance),
                      ),
                      const ShopTab(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    AppSpacing.sm,
                    AppSpacing.screenH,
                    AppSpacing.md,
                  ),
                  child: AppGradientButton(
                    label: 'Tambah Reward',
                    icon: FontAwesomeIcons.plus,
                    onTap: () => RewardFormSheet.show(context),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_showCelebration)
          CelebrationOverlay(
            rewardName: _redeemedName,
            onDismiss: () {
              if (mounted) setState(() => _showCelebration = false);
            },
          ),
      ],
    );
  }
}
