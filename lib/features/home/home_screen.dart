import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/app_icon_registry.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/app_section_header.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/slide_fade_in.dart';
import 'package:earnjoy/features/home/providers/activity_provider.dart';
import 'package:earnjoy/features/home/providers/event_provider.dart';
import 'package:earnjoy/features/home/providers/user_provider.dart';
import 'package:earnjoy/features/home/widgets/activity_card.dart';
import 'package:earnjoy/features/home/widgets/greeting_header.dart';
import 'package:earnjoy/features/home/widgets/hero_balance_card.dart';
import 'package:earnjoy/features/home/widgets/home_banners.dart';
import 'package:earnjoy/features/home/widgets/motivation_quote_card.dart';
import 'package:earnjoy/features/home/widgets/quest_section.dart';
import 'package:earnjoy/features/home/widgets/quick_access_row.dart';
import 'package:earnjoy/features/home/widgets/stats_strip.dart';
import 'package:earnjoy/features/home/widgets/unified_log_sheet.dart';
import 'package:earnjoy/features/insights/providers/wellbeing_provider.dart';
import 'package:earnjoy/features/profile/providers/badge_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final activityProvider = context.watch<ActivityProvider>();
    final wellbeing = context.watch<WellbeingProvider>();
    final eventProvider = context.watch<EventProvider>();
    final recentBadges = context.watch<BadgeProvider>().recentUnlockedBadges;

    final user = userProvider.user;
    final todayActivities = activityProvider.todayActivities;
    final todayEarned = userProvider.todayEarnedPoints;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.md),
              SlideFadeIn(index: 0, child: GreetingHeader(name: user.name)),
              const SizedBox(height: AppSpacing.md),
              SlideFadeIn(
                index: 1,
                child: HeroBalanceCard(
                  balance: user.pointBalance,
                  level: userProvider.currentLevel,
                  tierLabel: userProvider.currentTierLabel,
                  tierKey: userProvider.currentTierKey,
                  xp: user.xp,
                  xpForNext: userProvider.xpForNextLevel,
                  xpProgress: userProvider.xpProgress,
                  todayEarned: todayEarned,
                  dailyTarget: user.dailyPointTarget,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SlideFadeIn(
                index: 2,
                child: StatsStrip(
                  streak: user.streak,
                  todayEarned: todayEarned,
                  level: userProvider.currentLevel,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const SlideFadeIn(index: 3, child: QuickAccessRow()),

              if (recentBadges.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recentBadges.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (_, i) {
                      final badge = recentBadges[i];
                      final color = AppColors.rarityColorFor(badge.rarity);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(
                            color: color.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FaIcon(
                              AppIconRegistry.iconForBadge(badge.icon),
                              size: 11,
                              color: color,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              badge.name,
                              style: AppText.label.copyWith(color: color),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.sectionGap),

              for (final event in eventProvider.activeEvents) ...[
                EventBannerCard(event: event),
                const SizedBox(height: AppSpacing.sm),
              ],

              WellbeingStatusBanner(status: wellbeing.status),
              if (userProvider.needsMomentumRecovery) ...[
                const SizedBox(height: AppSpacing.sm),
                MomentumRecoveryBanner(
                  onDismiss: userProvider.dismissMomentumBanner,
                ),
              ],

              const SizedBox(height: AppSpacing.sm),
              const SlideFadeIn(index: 4, child: QuestSection()),
              const SizedBox(height: AppSpacing.sectionGap),
              const SlideFadeIn(index: 5, child: MotivationQuoteCard()),
              const SizedBox(height: AppSpacing.sectionGap),

              AppSectionHeader(
                title: 'Aktivitas Hari Ini',
                count: todayActivities.length,
                subtitle: todayActivities.isNotEmpty
                    ? 'Geser ke kiri untuk menghapus'
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),

              if (todayActivities.isEmpty)
                const AppEmptyState(
                  icon: FontAwesomeIcons.inbox,
                  title: 'Belum Ada Aktivitas Hari Ini',
                  subtitle:
                      'Ketuk tombol Catat untuk mulai mengumpulkan poin.',
                )
              else
                ...todayActivities.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ActivityCard(
                      activity: a,
                      onDelete: () {
                        final ok = context
                            .read<ActivityProvider>()
                            .deleteActivity(a.id);
                        if (ok && context.mounted) {
                          AppSnackBar.show(
                            context,
                            'Aktivitas "${a.title}" dihapus dan saldo disesuaikan.',
                            type: AppSnackBarType.info,
                          );
                        }
                      },
                    ),
                  ),
                ),

              const SizedBox(height: AppSpacing.navBarClearance),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: FloatingActionButton.extended(
          heroTag: 'home_log_fab',
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          onPressed: () => UnifiedLogSheet.show(context),
          icon: const FaIcon(FontAwesomeIcons.plus, size: 15),
          label: const Text(
            'Catat',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
