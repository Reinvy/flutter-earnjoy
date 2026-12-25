import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/app_icon_registry.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/widgets/app_bottom_sheet.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/badge.dart' as ej_badge;
import 'package:earnjoy/features/profile/providers/badge_provider.dart';

class BadgeGrid extends StatefulWidget {
  const BadgeGrid({super.key});

  @override
  State<BadgeGrid> createState() => _BadgeGridState();
}

class _BadgeGridState extends State<BadgeGrid> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final allBadges = context.watch<BadgeProvider>().allBadges;
    if (allBadges.isEmpty) return const SizedBox.shrink();

    final visible = _isExpanded ? allBadges : allBadges.take(6).toList();

    return Column(
      children: [
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: visible.length,
          itemBuilder: (context, i) => _BadgeTile(
            badge: visible[i],
            onTap: () => _showDetail(context, visible[i]),
          ),
        ),
        if (allBadges.length > 6) ...[
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            height: 40,
            label: _isExpanded
                ? 'Sembunyikan'
                : 'Lihat Semua (${allBadges.length})',
            icon: _isExpanded
                ? FontAwesomeIcons.chevronUp
                : FontAwesomeIcons.chevronDown,
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
        ],
      ],
    );
  }

  void _showDetail(BuildContext context, ej_badge.Badge badge) {
    final rarityColor = AppColors.rarityColorFor(badge.rarity);
    final isUnlocked = badge.isUnlocked;

    AppBottomSheet.show<void>(
      context: context,
      builder: (_) => AppBottomSheet(
        child: Column(
          children: [
            CenteredIconBadge(
              icon: AppIconRegistry.iconForBadge(badge.icon),
              color: isUnlocked ? rarityColor : AppColors.textDisabled,
              size: 88,
              iconSize: 36,
              circle: true,
              border: Border.all(
                color: isUnlocked ? rarityColor : AppColors.glassBorder,
                width: 2.2,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              badge.name,
              style: AppText.headline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: rarityColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                AppStrings.rarityLabel(badge.rarity).toUpperCase(),
                style: AppText.label.copyWith(color: rarityColor),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              variant: AppCardVariant.subtle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Cara Mendapatkan', style: AppText.label),
                  const SizedBox(height: 4),
                  Text(
                    badge.description,
                    style: AppText.body.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.smd),
                  Row(
                    children: [
                      FaIcon(
                        isUnlocked
                            ? FontAwesomeIcons.circleCheck
                            : FontAwesomeIcons.lock,
                        size: 14,
                        color: isUnlocked ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isUnlocked
                            ? badge.unlockedAt != null
                                ? 'Terbuka pada ${AppDateUtils.formatDateShort(badge.unlockedAt!)}'
                                : 'Telah terbuka'
                            : 'Masih terkunci',
                        style: AppText.subtitle.copyWith(
                          fontSize: 13,
                          color:
                              isUnlocked ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppSecondaryButton(
              label: 'Tutup',
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final ej_badge.Badge badge;
  final VoidCallback onTap;

  const _BadgeTile({required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isUnlocked = badge.isUnlocked;
    final color = isUnlocked
        ? AppColors.rarityColorFor(badge.rarity)
        : AppColors.textDisabled;

    return AppCard(
      padding: const EdgeInsets.all(8),
      variant: isUnlocked ? AppCardVariant.semantic : AppCardVariant.standard,
      accentColor: isUnlocked ? color : null,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CenteredIconBadge(
            icon: AppIconRegistry.iconForBadge(badge.icon),
            color: color,
            size: 46,
            iconSize: 20,
            circle: true,
            border: Border.all(
              color: isUnlocked ? color : AppColors.glassBorder,
              width: 1.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            badge.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.label.copyWith(
              fontSize: 10,
              color: isUnlocked ? AppColors.textPrimary : AppColors.textDisabled,
            ),
          ),
        ],
      ),
    );
  }
}
