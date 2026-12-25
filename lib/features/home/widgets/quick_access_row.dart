import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/features/routines/providers/habit_stack_provider.dart';
import 'package:earnjoy/features/routines/routine_list_screen.dart';
import 'package:earnjoy/features/seasons/providers/season_provider.dart';
import 'package:earnjoy/features/seasons/season_screen.dart';

/// Kartu akses cepat ke fitur **Rutinitas** dan **Musim Aktif** dari Beranda.
class QuickAccessRow extends StatelessWidget {
  const QuickAccessRow({super.key});

  @override
  Widget build(BuildContext context) {
    final stackProvider = context.watch<HabitStackProvider>();
    final seasonProvider = context.watch<SeasonProvider>();

    final stackCount = stackProvider.habitStacks.length;
    final bestStreak = stackProvider.bestStreak;
    final seasonName = seasonProvider.activeSeason?.name ?? 'Musim Aktif';
    final seasonXp = seasonProvider.xpEarned.toPointsLabel;

    return Row(
      children: [
        Expanded(
          child: AppCard(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RoutineListScreen()),
            ),
            padding: const EdgeInsets.all(AppSpacing.smd),
            child: Row(
              children: [
                const CenteredIconBadge(
                  icon: FontAwesomeIcons.layerGroup,
                  color: AppColors.info,
                  size: 38,
                  iconSize: 15,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rutinitas',
                        style: AppText.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        bestStreak > 0
                            ? '$stackCount sesi · Streak $bestStreak'
                            : '$stackCount sesi siap',
                        style: AppText.caption.copyWith(fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppCard(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SeasonScreen()),
            ),
            padding: const EdgeInsets.all(AppSpacing.smd),
            child: Row(
              children: [
                const CenteredIconBadge(
                  icon: FontAwesomeIcons.trophy,
                  color: AppColors.primaryLight,
                  size: 38,
                  iconSize: 15,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        seasonName.split(':').first,
                        style: AppText.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '$seasonXp XP · ${seasonProvider.daysRemaining}h lagi',
                        style: AppText.caption.copyWith(fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
