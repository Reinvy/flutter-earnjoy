import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/data/models/reward.dart';

class TemplateCard extends StatelessWidget {
  final Reward template;
  final bool isAdded;
  final VoidCallback onAdd;

  const TemplateCard({
    super.key,
    required this.template,
    required this.isAdded,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = AppColors.rewardColorForCategory(template.category);

    return AppCard(
      variant: isAdded ? AppCardVariant.semantic : AppCardVariant.standard,
      accentColor: isAdded ? AppColors.success : null,
      padding: EdgeInsets.zero,
      onTap: isAdded
          ? null
          : () {
              HapticFeedback.lightImpact();
              onAdd();
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: isAdded
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.surfaceHigh,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.md - 1),
              ),
              border: const Border(
                bottom: BorderSide(color: AppColors.glassBorder),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              template.iconEmoji,
              style: const TextStyle(fontSize: 32),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.smd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    RewardCategory.label(template.category),
                    style: AppText.label.copyWith(
                      color: categoryColor,
                      fontSize: 9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  template.name,
                  style: AppText.subtitle.copyWith(fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${template.pointCost.toPointsLabel} pts',
                  style: AppText.label.copyWith(color: AppColors.primaryLight),
                ),
                if (template.recurrenceType != RecurrenceType.once) ...[
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.recurrenceLabel(
                      template.recurrenceType,
                      intervalDays: template.recurrenceIntervalDays,
                      monthlyLimit: template.monthlyLimit,
                    ),
                    style: AppText.caption.copyWith(fontSize: 10),
                  ),
                ],
                const SizedBox(height: AppSpacing.smd),
                Container(
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: isAdded ? null : AppGradients.primary,
                    color: isAdded
                        ? AppColors.success.withValues(alpha: 0.14)
                        : null,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Center(
                    child: isAdded
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FaIcon(
                                FontAwesomeIcons.check,
                                size: 11,
                                color: AppColors.success,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Ditambahkan',
                                style: TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            '+ Tambah',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
