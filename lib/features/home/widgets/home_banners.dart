import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/game_event.dart';
import 'package:earnjoy/domain/services/burnout_service.dart';
import 'package:earnjoy/features/insights/providers/wellbeing_provider.dart';

class EventBannerCard extends StatelessWidget {
  final GameEvent event;

  const EventBannerCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.semantic,
      accentColor: AppColors.primary,
      padding: const EdgeInsets.all(AppSpacing.smd),
      child: Row(
        children: [
          const CenteredIconBadge(
            icon: FontAwesomeIcons.bolt,
            color: AppColors.primaryLight,
            size: 36,
            iconSize: 14,
            circle: true,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.name,
                  style: AppText.subtitle.copyWith(color: AppColors.primaryLight),
                ),
                Text(event.description, style: AppText.caption),
              ],
            ),
          ),
          if (event.multiplier > 1.0) ...[
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryDim,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                '×${event.multiplier.toStringAsFixed(1)}',
                style: AppText.label.copyWith(color: AppColors.primaryLight),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Banner Skor Kelelahan / Overwork (dari `WellbeingProvider`, skala 0–100).
class WellbeingStatusBanner extends StatelessWidget {
  final BurnoutStatus status;

  const WellbeingStatusBanner({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == BurnoutStatus.healthy) return const SizedBox.shrink();

    final isCritical = status == BurnoutStatus.burnout;
    final color = isCritical ? AppColors.error : AppColors.warning;
    final title = switch (status) {
      BurnoutStatus.attention => 'Jaga Keseimbangan Aktivitasmu',
      BurnoutStatus.fatigue => 'Tanda Kelelahan Terdeteksi',
      BurnoutStatus.burnout => 'Skor Kelelahan Tinggi',
      BurnoutStatus.healthy => '',
    };
    final message = switch (status) {
      BurnoutStatus.attention =>
        'Coba variasikan aktivitas produktif dengan olahraga atau hobi minggu ini.',
      BurnoutStatus.fatigue => context.read<WellbeingProvider>().balanceInsight,
      BurnoutStatus.burnout =>
        'Ketuk untuk melihat saran dan aktifkan Hari Istirahat (+10 pts).',
      BurnoutStatus.healthy => '',
    };

    return AppCard(
      variant: AppCardVariant.semantic,
      accentColor: color,
      padding: const EdgeInsets.all(AppSpacing.smd),
      onTap: isCritical ? () => _showRestDayDialog(context) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FaIcon(
            isCritical
                ? FontAwesomeIcons.circleExclamation
                : FontAwesomeIcons.triangleExclamation,
            color: color,
            size: 16,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.subtitle.copyWith(color: color, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(message, style: AppText.caption),
              ],
            ),
          ),
          if (isCritical)
            FaIcon(
              FontAwesomeIcons.chevronRight,
              color: color,
              size: 13,
            ),
        ],
      ),
    );
  }

  void _showRestDayDialog(BuildContext context) {
    final wellbeing = context.read<WellbeingProvider>();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Saatnya Istirahat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(wellbeing.balanceInsight, style: AppText.body),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Aktifkan Hari Istirahat untuk menjaga streak tetap aman sambil memulihkan energi.',
              style: AppText.caption,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            onPressed: wellbeing.canDeclareRestDay
                ? () {
                    final ok = wellbeing.declareRestDay();
                    Navigator.pop(ctx);
                    if (ok && context.mounted) {
                      AppSnackBar.show(
                        context,
                        'Hari Istirahat aktif! +10 pts dan streakmu tetap aman.',
                        type: AppSnackBarType.success,
                      );
                    }
                  }
                : null,
            child: Text(
              wellbeing.canDeclareRestDay
                  ? 'Aktifkan Rest Day (+10 pts)'
                  : 'Sudah dipakai minggu ini',
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner Pemulihan Momentum (terpisah dari skor kelelahan overwork).
class MomentumRecoveryBanner extends StatelessWidget {
  final VoidCallback onDismiss;

  const MomentumRecoveryBanner({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.semantic,
      accentColor: AppColors.info,
      padding: const EdgeInsets.all(AppSpacing.smd),
      child: Row(
        children: [
          const CenteredIconBadge(
            icon: FontAwesomeIcons.seedling,
            color: AppColors.info,
            size: 34,
            iconSize: 14,
            circle: true,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yuk Bangun Momentum Lagi!',
                  style: AppText.subtitle.copyWith(
                    color: AppColors.info,
                    fontSize: 13,
                  ),
                ),
                const Text(
                  'Tidak apa-apa melewatkan beberapa hari. Mulai lagi dari satu aktivitas ringan!',
                  style: AppText.caption,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Tutup',
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
            icon: const FaIcon(
              FontAwesomeIcons.xmark,
              size: 13,
              color: AppColors.textDisabled,
            ),
          ),
        ],
      ),
    );
  }
}
