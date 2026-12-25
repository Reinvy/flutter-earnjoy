import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/accountability_partner.dart';

class PartnerCard extends StatelessWidget {
  final AccountabilityPartner partner;
  final bool hasActiveDuel;
  final VoidCallback onDuelTap;
  final VoidCallback onRemoveTap;

  const PartnerCard({
    super.key,
    required this.partner,
    required this.hasActiveDuel,
    required this.onDuelTap,
    required this.onRemoveTap,
  });

  @override
  Widget build(BuildContext context) {
    final initial =
        partner.name.trim().isNotEmpty ? partner.name.trim()[0].toUpperCase() : '?';

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.smd),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              gradient: AppGradients.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: AppText.title.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(partner.name, style: AppText.subtitle),
                const SizedBox(height: 2),
                Text(
                  'Kode: ${partner.inviteCode} · ${partner.weeklyPoints.toPointsLabel} pts',
                  style: AppText.caption.copyWith(fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!hasActiveDuel) ...[
            AppPillButton(label: 'Duel', onTap: onDuelTap),
            const SizedBox(width: 4),
          ],
          IconButton(
            tooltip: 'Hapus partner',
            visualDensity: VisualDensity.compact,
            onPressed: onRemoveTap,
            icon: const FaIcon(
              FontAwesomeIcons.xmark,
              size: 14,
              color: AppColors.textDisabled,
            ),
          ),
        ],
      ),
    );
  }
}

class SocialEmptyHint extends StatelessWidget {
  final FaIconData icon;
  final String message;

  const SocialEmptyHint({
    super.key,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.subtle,
      child: Row(
        children: [
          CenteredIconBadge(
            icon: icon,
            color: AppColors.textDisabled,
            size: 38,
            iconSize: 16,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(child: Text(message, style: AppText.caption)),
        ],
      ),
    );
  }
}
