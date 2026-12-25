import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/duel.dart';

class DuelProgressCard extends StatelessWidget {
  final Duel duel;
  final String myName;
  final VoidCallback onSync;
  final ValueChanged<double> onUpdatePartnerPoints;
  final VoidCallback onResolve;

  const DuelProgressCard({
    super.key,
    required this.duel,
    required this.myName,
    required this.onSync,
    required this.onUpdatePartnerPoints,
    required this.onResolve,
  });

  @override
  Widget build(BuildContext context) {
    final total = duel.myPoints + duel.partnerPoints;
    final myFlex = total == 0 ? 50 : ((duel.myPoints / total) * 100).round().clamp(1, 99);
    final partnerFlex = 100 - myFlex;
    final isExpired = duel.isExpired;

    return AppCard(
      variant: AppCardVariant.highlighted,
      accentColor: AppColors.primary,
      borderRadius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppGradients.primary,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  isExpired ? 'WAKTU HABIS' : 'DUEL AKTIF',
                  style: AppText.label.copyWith(color: Colors.white, fontSize: 10),
                ),
              ),
              const Spacer(),
              Text(
                isExpired
                    ? 'Siap diselesaikan'
                    : '${duel.daysRemaining} hari tersisa',
                style: AppText.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      myName,
                      style: AppText.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      duel.myPoints.toPointsLabel,
                      style: AppText.displaySmall.copyWith(
                        color: AppColors.primaryLight,
                      ),
                    ),
                    const Text('poin', style: AppText.caption),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  'VS',
                  style: AppText.label.copyWith(color: AppColors.primaryLight),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      duel.partnerName,
                      style: AppText.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      duel.partnerPoints.toPointsLabel,
                      style: AppText.displaySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Text('poin', style: AppText.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  Expanded(
                    flex: myFlex,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: AppGradients.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: partnerFlex,
                    child: Container(color: AppColors.surfaceElevated),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppSecondaryButton(
                  height: 40,
                  label: 'Sinkron',
                  icon: FontAwesomeIcons.arrowsRotate,
                  color: AppColors.primaryLight,
                  onTap: onSync,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppSecondaryButton(
                  height: 40,
                  label: 'Skor Teman',
                  icon: FontAwesomeIcons.pen,
                  onTap: () => _showPartnerScoreDialog(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppGradientButton(
            height: 40,
            label: isExpired ? 'Selesaikan Duel' : 'Akhiri & Hitung Hasil',
            icon: FontAwesomeIcons.flagCheckered,
            onTap: onResolve,
          ),
        ],
      ),
    );
  }

  Future<void> _showPartnerScoreDialog(BuildContext context) async {
    final ctrl = TextEditingController(
      text: duel.partnerPoints.toStringAsFixed(0),
    );
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Skor ${duel.partnerName}'),
        content: AppTextField(
          controller: ctrl,
          label: 'Total poin mingguan teman (input manual lokal)',
          hint: 'Contoh: 450',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(ctrl.text.trim());
              Navigator.pop(ctx, value);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (result != null) onUpdatePartnerPoints(result);
  }
}

class DuelResultCard extends StatelessWidget {
  final Duel duel;
  final VoidCallback? onDelete;

  const DuelResultCard({super.key, required this.duel, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isWon = duel.status == DuelStatus.userWon;
    final isDraw = duel.status == DuelStatus.draw;
    final color = isWon
        ? AppColors.success
        : isDraw
            ? AppColors.warning
            : AppColors.error;
    final icon = isWon
        ? FontAwesomeIcons.trophy
        : isDraw
            ? FontAwesomeIcons.handshake
            : FontAwesomeIcons.dumbbell;
    final title = isWon
        ? 'Kamu Menang!'
        : isDraw
            ? 'Hasil Seri'
            : 'Tetap Semangat!';

    return AppCard(
      variant: AppCardVariant.semantic,
      accentColor: color,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.smd),
      child: Row(
        children: [
          CenteredIconBadge(
            icon: icon,
            color: color,
            size: 40,
            iconSize: 16,
            circle: true,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.subtitle.copyWith(color: color)),
                Text(
                  'vs ${duel.partnerName} · '
                  '${duel.myPoints.toPointsLabel} vs ${duel.partnerPoints.toPointsLabel} pts',
                  style: AppText.caption,
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Hapus riwayat',
              visualDensity: VisualDensity.compact,
              onPressed: onDelete,
              icon: const FaIcon(
                FontAwesomeIcons.trash,
                size: 12,
                color: AppColors.textDisabled,
              ),
            ),
        ],
      ),
    );
  }
}
