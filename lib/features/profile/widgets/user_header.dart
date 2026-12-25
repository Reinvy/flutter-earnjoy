import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/level_system.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_progress_bar.dart';
import 'package:earnjoy/data/models/user.dart';

class UserHeader extends StatelessWidget {
  final User user;
  final double totalEarned;
  final bool editingName;
  final TextEditingController nameController;
  final int level;
  final String tierKey;
  final String tierLabel;
  final double xpProgress;
  final VoidCallback onEditTap;
  final VoidCallback onSaveName;

  const UserHeader({
    super.key,
    required this.user,
    required this.totalEarned,
    required this.editingName,
    required this.nameController,
    required this.level,
    required this.tierKey,
    required this.tierLabel,
    required this.xpProgress,
    required this.onEditTap,
    required this.onSaveName,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = AppColors.tierColorFor(tierKey);
    final currentLevelXp = LevelSystem.xpForCurrentLevel(level);
    final nextLevelXp = LevelSystem.xpForNextLevel(level);
    final xpInCurrent = (user.xp - currentLevelXp).clamp(0.0, double.infinity);
    final requiredXp =
        (nextLevelXp - currentLevelXp).clamp(1.0, double.infinity);

    return AppCard(
      variant: AppCardVariant.subtle,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: themeColor, width: 2.5),
                    ),
                  ),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGradients.primary,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user.name.trim().isNotEmpty
                          ? user.name.trim()[0].toUpperCase()
                          : 'P',
                      style: AppText.headline.copyWith(
                        color: Colors.white,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: themeColor,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: AppColors.surface, width: 2),
                      ),
                      child: Text(
                        '$level',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (editingName)
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: nameController,
                              autofocus: true,
                              style: AppText.subtitle,
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                              onSubmitted: (_) => onSaveName(),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Simpan nama',
                            onPressed: onSaveName,
                            icon: const FaIcon(
                              FontAwesomeIcons.check,
                              color: AppColors.success,
                              size: 16,
                            ),
                          ),
                        ],
                      )
                    else
                      InkWell(
                        onTap: onEditTap,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                user.name,
                                style: AppText.headline.copyWith(fontSize: 18),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const FaIcon(
                              FontAwesomeIcons.penToSquare,
                              size: 12,
                              color: AppColors.textDisabled,
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: themeColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        tierLabel.toUpperCase(),
                        style: AppText.label.copyWith(
                          color: themeColor,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total Diraih: ${totalEarned.toPointsLabel} pts',
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (level < LevelSystem.maxLevel) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Progres Level', style: AppText.caption),
                Text(
                  '${xpInCurrent.toPointsLabel} / ${requiredXp.toPointsLabel} XP',
                  style: AppText.label.copyWith(color: AppColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 6),
            AppProgressBar(
              progress: xpProgress,
              height: 7,
              color: themeColor,
              trackColor: themeColor.withValues(alpha: 0.16),
            ),
          ],
        ],
      ),
    );
  }
}
