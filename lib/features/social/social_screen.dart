import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_progress_bar.dart';
import 'package:earnjoy/core/widgets/app_section_header.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/group_challenge.dart';
import 'package:earnjoy/features/home/providers/user_provider.dart';
import 'package:earnjoy/features/social/providers/social_provider.dart';
import 'package:earnjoy/features/social/widgets/add_partner_sheet.dart';
import 'package:earnjoy/features/social/widgets/duel_cards.dart';
import 'package:earnjoy/features/social/widgets/group_challenge_sheet.dart';
import 'package:earnjoy/features/social/widgets/partner_card.dart';

class SocialScreen extends StatelessWidget {
  const SocialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final social = context.watch<SocialProvider>();
    final user = context.watch<UserProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Sosial & Teman')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.sm,
          AppSpacing.screenH,
          AppSpacing.xxl,
        ),
        children: [
          // Banner jujur: fitur berjalan lokal/offline
          AppCard(
            variant: AppCardVariant.semantic,
            accentColor: AppColors.info,
            padding: const EdgeInsets.all(AppSpacing.smd),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FaIcon(
                  FontAwesomeIcons.circleInfo,
                  color: AppColors.info,
                  size: 15,
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Mode Lokal / Offline: partner, duel, dan tantangan tim '
                    'disimpan di perangkatmu. Progresmu otomatis tersinkron '
                    'setiap kali kamu mencatat aktivitas.',
                    style: AppText.caption,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Toggle Mode Sosial + Invite Code
          AppCard(
            variant: AppCardVariant.subtle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CenteredIconBadge(
                      icon: FontAwesomeIcons.shieldHalved,
                      color: AppColors.primary,
                      size: 40,
                      iconSize: 16,
                    ),
                    const SizedBox(width: AppSpacing.smd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Mode Sosial', style: AppText.title),
                          Text(
                            user.socialEnabled
                                ? 'Aktif di perangkat ini'
                                : 'Nonaktif — semua fitur tersembunyi',
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: user.socialEnabled,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        val ? social.enableSocial() : social.disableSocial();
                      },
                    ),
                  ],
                ),
                if (user.socialEnabled && user.inviteCode.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.smd),
                    child: Divider(),
                  ),
                  const Text('Kode Undangan Kamu', style: AppText.label),
                  const SizedBox(height: 6),
                  InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: user.inviteCode));
                      AppSnackBar.show(
                        context,
                        'Kode undangan disalin ke papan klip!',
                        type: AppSnackBarType.success,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            user.inviteCode,
                            style: AppText.title.copyWith(
                              color: AppColors.primaryLight,
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const FaIcon(
                            FontAwesomeIcons.copy,
                            size: 14,
                            color: AppColors.primaryLight,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (!user.socialEnabled) ...[
            const SizedBox(height: AppSpacing.md),
            const SocialEmptyHint(
              icon: FontAwesomeIcons.users,
              message:
                  'Aktifkan Mode Sosial di atas untuk mencatat partner, duel mingguan, dan tantangan tim.',
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(
              title: 'Partner Akuntabilitas',
              count: social.partners.length,
              trailing: AppPillButton(
                label: 'Tambah',
                icon: FontAwesomeIcons.plus,
                onTap: () => AddPartnerSheet.show(context),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (social.partners.isEmpty)
              const SocialEmptyHint(
                icon: FontAwesomeIcons.userGroup,
                message: 'Ketuk "+ Tambah" untuk menyimpan partner pertamamu.',
              )
            else
              ...social.partners.map(
                (p) => PartnerCard(
                  partner: p,
                  hasActiveDuel: social.activeDuel != null,
                  onDuelTap: () {
                    social.createDuel(partnerId: p.id, partnerName: p.name);
                    AppSnackBar.show(
                      context,
                      'Duel 7 hari melawan ${p.name} dimulai!',
                      type: AppSnackBarType.success,
                    );
                  },
                  onRemoveTap: () => social.removePartner(p.id),
                ),
              ),

            const SizedBox(height: AppSpacing.sectionGap),
            const AppSectionHeader(title: 'Duel Mingguan'),
            const SizedBox(height: AppSpacing.sm),
            if (social.activeDuel != null)
              DuelProgressCard(
                duel: social.activeDuel!,
                myName: user.name,
                onSync: social.syncDuelProgress,
                onUpdatePartnerPoints: social.updatePartnerDuelPoints,
                onResolve: () {
                  social.resolveDuel();
                  AppSnackBar.show(
                    context,
                    'Duel selesai! Hasil telah disimpan di riwayat.',
                    type: AppSnackBarType.info,
                  );
                },
              )
            else
              const SocialEmptyHint(
                icon: FontAwesomeIcons.trophy,
                message:
                    'Ketuk tombol "Duel" pada kartu partner untuk memulai tantangan 7 hari.',
              ),

            if (social.completedDuels.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const Text('Riwayat Duel', style: AppText.label),
              const SizedBox(height: 6),
              ...social.completedDuels.take(5).map(
                    (d) => DuelResultCard(
                      duel: d,
                      onDelete: () => social.deleteDuel(d.id),
                    ),
                  ),
            ],

            const SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(
              title: 'Tantangan Tim',
              trailing: social.activeGroupChallenge == null
                  ? AppPillButton(
                      label: 'Buat',
                      icon: FontAwesomeIcons.plus,
                      onTap: () => GroupChallengeSheet.show(context),
                    )
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (social.activeGroupChallenge != null)
              _GroupChallengeCard(
                challenge: social.activeGroupChallenge!,
                members:
                    social.getMembersFromChallenge(social.activeGroupChallenge!),
                onSync: social.syncGroupChallengeProgress,
                onDismiss: social.dismissGroupChallenge,
              )
            else
              const SocialEmptyHint(
                icon: FontAwesomeIcons.peopleGroup,
                message:
                    'Ketuk "+ Buat" untuk memulai target poin kolektif bersama tim.',
              ),
          ],
        ],
      ),
    );
  }
}

class _GroupChallengeCard extends StatelessWidget {
  final GroupChallenge challenge;
  final List<String> members;
  final VoidCallback onSync;
  final VoidCallback onDismiss;

  const _GroupChallengeCard({
    required this.challenge,
    required this.members,
    required this.onSync,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final completed = challenge.isCompleted;
    final color = completed ? AppColors.success : AppColors.primary;

    return AppCard(
      variant: AppCardVariant.semantic,
      accentColor: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(challenge.name, style: AppText.title)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  completed
                      ? 'Selesai'
                      : '${challenge.daysRemaining} hari lagi',
                  style: AppText.label.copyWith(color: color, fontSize: 10),
                ),
              ),
            ],
          ),
          if (challenge.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(challenge.description, style: AppText.caption),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${challenge.currentPoints.toPointsLabel} / '
                '${challenge.targetPoints.toPointsLabel} pts',
                style: AppText.subtitle,
              ),
              Text(
                '${(challenge.progress * 100).round()}%',
                style: AppText.subtitle.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppProgressBar(progress: challenge.progress, color: color),
          if (members.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Anggota: ${members.join(', ')}',
              style: AppText.caption,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              if (!completed)
                Expanded(
                  child: AppSecondaryButton(
                    height: 38,
                    label: 'Sinkron Progres',
                    icon: FontAwesomeIcons.arrowsRotate,
                    color: AppColors.primaryLight,
                    onTap: onSync,
                  ),
                ),
              if (!completed) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppSecondaryButton(
                  height: 38,
                  label: completed ? 'Hapus Tantangan' : 'Tutup',
                  color: AppColors.error,
                  onTap: onDismiss,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
