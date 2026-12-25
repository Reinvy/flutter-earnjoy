import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/app_progress_bar.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/core/widgets/slide_fade_in.dart';
import 'package:earnjoy/data/models/streak_record.dart';
import 'package:earnjoy/features/insights/providers/insights_provider.dart';
import 'package:earnjoy/features/insights/widgets/insights_common.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key});

  static const double _cellStep = 13.0; // 10.6 cell + 2.4 margin

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InsightsProvider>();
    final heatmapData = provider.heatmapData;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final firstDay = today.subtract(const Duration(days: 364));

    final maxVal = heatmapData.values.isEmpty
        ? 1.0
        : heatmapData.values.reduce((a, b) => a > b ? a : b);
    final activeDays = heatmapData.entries.where((e) => e.value > 0).length;
    final avgPts = activeDays == 0
        ? 0.0
        : heatmapData.values.fold(0.0, (s, v) => s + v) / activeDays;

    final history = provider.streakHistory;
    final pr = provider.personalRecord;
    final current = provider.currentStreak;

    final (String tipTitle, String tipBody, FaIconData tipIcon, Color tipColor) =
        current != null && current.days >= 7
            ? (
                'Konsistensi Luar Biasa!',
                'Kamu mempertahankan streak ${current.days} hari. Jangan lupa jaga keseimbangan dengan istirahat cukup.',
                FontAwesomeIcons.fire,
                AppColors.warning,
              )
            : current != null
                ? (
                    'Momentum Sedang Berjalan',
                    'Streak aktif ${current.days} hari. Catat minimal 1 aktivitas positif hari ini agar terus menyala!',
                    FontAwesomeIcons.bolt,
                    AppColors.primaryLight,
                  )
                : (
                    'Mulai Langkah Hari Ini',
                    'Setiap hari adalah kesempatan baru. Catat satu aktivitas kecil untuk menyalakan streak!',
                    FontAwesomeIcons.seedling,
                    AppColors.success,
                  );

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        SlideFadeIn(
          index: 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.sm,
              AppSpacing.screenH,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: InsightsStatChip(
                    label: 'Hari Aktif',
                    value: '$activeDays',
                    icon: FontAwesomeIcons.calendarCheck,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: InsightsStatChip(
                    label: 'Streak Aktif',
                    value: '${current?.days ?? 0} hari',
                    icon: FontAwesomeIcons.fire,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: InsightsStatChip(
                    label: 'Rata-rata',
                    value: '${avgPts.toPointsLabel} pts',
                    icon: FontAwesomeIcons.award,
                  ),
                ),
              ],
            ),
          ),
        ),
        SlideFadeIn(
          index: 1,
          child: InsightsPanelCard(
            title: 'Heatmap Aktivitas',
            subtitle: '365 hari terakhir (geser ke samping)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MonthHeaderRow(firstDay: firstDay, weekWidth: _cellStep),
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(53, (weekIdx) {
                          return Column(
                            children: List.generate(7, (dayIdx) {
                              final date = firstDay
                                  .add(Duration(days: weekIdx * 7 + dayIdx));
                              if (date.isAfter(today)) {
                                return const _HeatCell(intensity: -1);
                              }
                              final pts = heatmapData[date] ?? 0.0;
                              final intensity = maxVal <= 0
                                  ? 0.0
                                  : (pts / maxVal).clamp(0.0, 1.0);
                              return Tooltip(
                                triggerMode: TooltipTriggerMode.tap,
                                message:
                                    '${AppDateUtils.formatDateShort(date)}: ${pts.toPointsLabel} pts',
                                child: _HeatCell(intensity: intensity),
                              );
                            }),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.smd),
                Row(
                  children: [
                    Text('Sedikit', style: AppText.caption.copyWith(fontSize: 10)),
                    const SizedBox(width: 6),
                    ...List.generate(
                      5,
                      (i) => _HeatCell(intensity: i / 4.0),
                    ),
                    const SizedBox(width: 6),
                    Text('Banyak', style: AppText.caption.copyWith(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ),
        SlideFadeIn(
          index: 2,
          child: InsightsPanelCard(
            title: 'Riwayat Streak',
            subtitle: '${history.length} periode tercatat',
            child: Column(
              children: [
                if (pr != null) ...[
                  AppCard(
                    variant: AppCardVariant.semantic,
                    accentColor: AppColors.success,
                    padding: const EdgeInsets.all(AppSpacing.smd),
                    child: Row(
                      children: [
                        const CenteredIconBadge(
                          icon: FontAwesomeIcons.trophy,
                          color: AppColors.success,
                          size: 40,
                          iconSize: 18,
                          circle: true,
                        ),
                        const SizedBox(width: AppSpacing.smd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rekor Terbaik: ${pr.days} hari',
                                style: AppText.subtitle
                                    .copyWith(color: AppColors.success),
                              ),
                              Text(
                                '${AppDateUtils.formatDateShort(pr.startDate)} – ${AppDateUtils.formatDateShort(pr.endDate)}',
                                style: AppText.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (history.isEmpty)
                  const AppEmptyState(
                    icon: FontAwesomeIcons.fire,
                    title: 'Belum Ada Riwayat Streak',
                    subtitle: 'Catat aktivitas positif untuk memulai streak.',
                  )
                else
                  ...history.take(5).map((r) => _StreakRow(record: r)),
              ],
            ),
          ),
        ),
        SlideFadeIn(
          index: 3,
          child: InsightsSmartTipCard(
            title: tipTitle,
            content: tipBody,
            icon: tipIcon,
            color: tipColor,
          ),
        ),
      ],
    );
  }
}

class _MonthHeaderRow extends StatelessWidget {
  final DateTime firstDay;
  final double weekWidth;

  const _MonthHeaderRow({required this.firstDay, required this.weekWidth});

  @override
  Widget build(BuildContext context) {
    final totalWidth = 53 * weekWidth;
    final positions = <(double left, String label)>[];
    int? lastMonth;
    double lastLeft = -100;

    for (int w = 0; w < 53; w++) {
      final d = firstDay.add(Duration(days: w * 7));
      final left = w * weekWidth;
      if (d.month != lastMonth && (left - lastLeft) >= 28) {
        lastMonth = d.month;
        lastLeft = left;
        positions.add((left, AppDateUtils.monthAbbr(d.month)));
      }
    }

    return SizedBox(
      width: totalWidth,
      height: 14,
      child: Stack(
        children: positions
            .map(
              (p) => Positioned(
                left: p.$1,
                top: 0,
                child: Text(
                  p.$2,
                  style: AppText.label.copyWith(fontSize: 9),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _HeatCell extends StatelessWidget {
  final double intensity;

  const _HeatCell({required this.intensity});

  @override
  Widget build(BuildContext context) {
    final Color color;
    if (intensity < 0) {
      color = Colors.transparent;
    } else if (intensity == 0) {
      color = AppColors.textDisabled.withValues(alpha: 0.18);
    } else {
      color = Color.lerp(
        AppColors.primary.withValues(alpha: 0.3),
        AppColors.primaryLight,
        intensity,
      )!;
    }

    return Container(
      width: 10.6,
      height: 10.6,
      margin: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2.5),
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  final StreakRecord record;

  const _StreakRow({required this.record});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          CenteredIconBadge(
            icon: FontAwesomeIcons.fire,
            color: record.isComeback ? AppColors.info : AppColors.warning,
            size: 36,
            iconSize: 14,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('${record.days} hari', style: AppText.subtitle),
                    if (record.isComeback) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          'Bangkit Lagi',
                          style: AppText.label.copyWith(
                            color: AppColors.info,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  '${AppDateUtils.formatDateShort(record.startDate)} – ${AppDateUtils.formatDateShort(record.endDate)}',
                  style: AppText.caption.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 68,
            child: AppProgressBar(
              progress: (record.days / 30.0).clamp(0.08, 1.0),
              height: 6,
            ),
          ),
        ],
      ),
    );
  }
}
