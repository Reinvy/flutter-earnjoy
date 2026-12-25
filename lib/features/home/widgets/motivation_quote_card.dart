import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

const _quotes = [
  (quote: 'Konsistensi mengalahkan motivasi yang datang dan pergi.', author: 'EarnJoy'),
  (quote: 'Setiap langkah kecil hari ini adalah fondasi versi terbaik dirimu.', author: 'EarnJoy'),
  (quote: 'Disiplin adalah jembatan antara tujuan dan pencapaian.', author: 'Jim Rohn'),
  (quote: 'Kamu tidak harus sempurna — cukup lakukan satu hal baik hari ini.', author: 'EarnJoy'),
  (quote: 'Kebiasaan kecil yang rutin lebih kuat dari niat besar yang jarang dilakukan.', author: 'EarnJoy'),
  (quote: 'Fokus pada progres, bukan kesempurnaan.', author: 'EarnJoy'),
  (quote: 'Tubuh dan pikiran sehat adalah investasi terbaik.', author: 'EarnJoy'),
];

class MotivationQuoteCard extends StatelessWidget {
  const MotivationQuoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final dayIndex = DateTime.now().difference(DateTime(2024)).inDays;
    final entry = _quotes[dayIndex.abs() % _quotes.length];

    return AppCard(
      variant: AppCardVariant.subtle,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CenteredIconBadge(
            icon: FontAwesomeIcons.quoteLeft,
            color: AppColors.primary,
            size: 32,
            iconSize: 12,
            circle: true,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.quote,
                  style: AppText.body.copyWith(
                    color: AppColors.textPrimary.withValues(alpha: 0.9),
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '— ${entry.author}',
                  style: AppText.label.copyWith(color: AppColors.primaryLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
