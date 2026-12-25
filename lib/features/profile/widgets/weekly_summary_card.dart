import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';

class WeeklySummaryCard extends StatelessWidget {
  final int activitiesCount;
  final double pointsEarned;
  final int redeemedCount;

  const WeeklySummaryCard({
    super.key,
    required this.activitiesCount,
    required this.pointsEarned,
    required this.redeemedCount,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          _SummaryItem(
            label: 'Aktivitas',
            value: '$activitiesCount',
            icon: FontAwesomeIcons.personRunning,
            color: AppColors.primary,
          ),
          const _Divider(),
          _SummaryItem(
            label: 'Poin',
            value: pointsEarned.toPointsLabel,
            icon: FontAwesomeIcons.solidStar,
            color: AppColors.warning,
          ),
          const _Divider(),
          _SummaryItem(
            label: 'Ditukar',
            value: '$redeemedCount',
            icon: FontAwesomeIcons.gift,
            color: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.glassBorder,
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final FaIconData icon;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FaIcon(icon, size: 18, color: color),
          const SizedBox(height: 5),
          Text(
            value,
            style: AppText.headline.copyWith(fontSize: 20),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(label, style: AppText.caption.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}
