import 'package:flutter/material.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/app_icon_registry.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/badge.dart' as ej_badge;

class GlobalBadgeToast {
  GlobalBadgeToast._();

  static void show(BuildContext context, ej_badge.Badge badge) {
    final rarityColor = AppColors.rarityColorFor(badge.rarity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CenteredIconBadge(
              icon: AppIconRegistry.iconForBadge(badge.icon),
              color: rarityColor,
              size: 40,
              iconSize: 18,
              circle: true,
              border: Border.all(color: rarityColor.withValues(alpha: 0.45)),
            ),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lencana Baru Terbuka!',
                    style: AppText.label.copyWith(color: rarityColor),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badge.name,
                    style: AppText.subtitle.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: rarityColor.withValues(alpha: 0.45)),
        ),
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
      ),
    );
  }
}
