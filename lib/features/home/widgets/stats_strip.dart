import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';

class StatsStrip extends StatelessWidget {
  final int streak;
  final double todayEarned;
  final int level;

  const StatsStrip({
    super.key,
    required this.streak,
    required this.todayEarned,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: FontAwesomeIcons.fire,
            iconColor: AppColors.warning,
            value: '$streak hari',
            label: 'Streak',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatTile(
            icon: FontAwesomeIcons.bolt,
            iconColor: AppColors.primaryLight,
            value: todayEarned.toPointsLabel,
            label: 'Poin hari ini',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatTile(
            icon: FontAwesomeIcons.trophy,
            iconColor: AppColors.success,
            value: 'Lv.$level',
            label: 'Level kamu',
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final FaIconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.smd,
        horizontal: AppSpacing.sm,
      ),
      child: Column(
        children: [
          FaIcon(icon, size: 14, color: iconColor),
          const SizedBox(height: 5),
          Text(
            value,
            style: AppText.subtitle.copyWith(fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppText.caption.copyWith(fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
