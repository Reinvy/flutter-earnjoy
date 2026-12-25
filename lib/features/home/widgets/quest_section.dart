import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_progress_bar.dart';
import 'package:earnjoy/core/widgets/app_section_header.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/quest.dart';
import 'package:earnjoy/features/home/providers/quest_provider.dart';

class QuestSection extends StatelessWidget {
  const QuestSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuestProvider>();
    final dailies = provider.dailyQuests;
    final weeklies = provider.weeklyQuests;

    if (dailies.isEmpty && weeklies.isEmpty) {
      return AppCard(
        variant: AppCardVariant.semantic,
        accentColor: AppColors.success,
        child: const Row(
          children: [
            CenteredIconBadge(
              icon: FontAwesomeIcons.circleCheck,
              color: AppColors.success,
              size: 42,
              iconSize: 18,
              circle: true,
            ),
            SizedBox(width: AppSpacing.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Semua Misi Selesai!', style: AppText.subtitle),
                  Text(
                    'Misi baru akan tersedia besok pagi. Mantap!',
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (dailies.isNotEmpty) ...[
          AppSectionHeader(
            title: 'Misi Harian',
            count: dailies.length,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...dailies.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _QuestCard(
                    quest: entry.value,
                    accentColor:
                        AppColors.chartPalette[entry.key % AppColors.chartPalette.length],
                  ),
                ),
              ),
        ],
        if (weeklies.isNotEmpty) ...[
          if (dailies.isNotEmpty) const SizedBox(height: AppSpacing.sm),
          AppSectionHeader(
            title: 'Misi Mingguan',
            count: weeklies.length,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...weeklies.map(
            (q) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _QuestCard(
                quest: q,
                accentColor: AppColors.primaryLight,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuestCard extends StatelessWidget {
  final Quest quest;
  final Color accentColor;

  const _QuestCard({required this.quest, required this.accentColor});

  FaIconData _iconForCondition(String conditionType) {
    return switch (conditionType) {
      'point_target' => FontAwesomeIcons.bolt,
      'category_combo' => FontAwesomeIcons.shapes,
      'streak' => FontAwesomeIcons.fire,
      _ => FontAwesomeIcons.bullseye,
    };
  }

  @override
  Widget build(BuildContext context) {
    final progress = quest.displayProgress;
    final pct = (progress * 100).round();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.smd),
      child: Row(
        children: [
          CenteredIconBadge(
            icon: _iconForCondition(quest.conditionType),
            color: accentColor,
            size: 40,
            iconSize: 16,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        quest.title,
                        style: AppText.subtitle.copyWith(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDim,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        '+${quest.bonusPoints.toStringAsFixed(0)} pts',
                        style: AppText.label.copyWith(
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  quest.description,
                  style: AppText.caption.copyWith(fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppProgressBar(
                        progress: progress,
                        height: 6,
                        color: accentColor,
                        trackColor: accentColor.withValues(alpha: 0.16),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '$pct%',
                      style: AppText.label.copyWith(color: accentColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
