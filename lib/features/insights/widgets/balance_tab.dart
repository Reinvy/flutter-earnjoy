import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/slide_fade_in.dart';
import 'package:earnjoy/domain/services/burnout_service.dart';
import 'package:earnjoy/features/insights/providers/insights_provider.dart';
import 'package:earnjoy/features/insights/providers/wellbeing_provider.dart';
import 'package:earnjoy/features/insights/widgets/burnout_gauge.dart';
import 'package:earnjoy/features/insights/widgets/insights_common.dart';

class BalanceTab extends StatefulWidget {
  const BalanceTab({super.key});

  @override
  State<BalanceTab> createState() => _BalanceTabState();
}

class _BalanceTabState extends State<BalanceTab> {
  double? _localTarget;

  @override
  Widget build(BuildContext context) {
    final insights = context.watch<InsightsProvider>();
    final wellbeing = context.watch<WellbeingProvider>();

    final target = (_localTarget ?? insights.dailyPointTarget)
        .clamp(minDailyPointTarget, maxDailyPointTarget);
    final gva = insights.goalVsActual;
    final rate = insights.goalAchievementRate;
    final score = wellbeing.burnoutScore;
    final status = wellbeing.status;
    final statusColor = BurnoutGauge.colorForStatus(status);

    final sortedEntries = gva.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final last14 = sortedEntries.length > 14
        ? sortedEntries.sublist(sortedEntries.length - 14)
        : sortedEntries;
    final maxY = [
      target * 1.2,
      ...last14.map((e) => e.value['actual'] ?? 0.0),
    ].reduce((a, b) => a > b ? a : b);

    final barGroups = last14.asMap().entries.map((entry) {
      final actual = entry.value.value['actual'] ?? 0.0;
      final hit = actual >= target;
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: actual,
            color: hit
                ? AppColors.success
                : AppColors.primary.withValues(alpha: 0.65),
            width: 10,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
        ],
      );
    }).toList();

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
                    label: 'Target/Hari',
                    value: '${target.toPointsLabel} pts',
                    icon: FontAwesomeIcons.crosshairs,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: InsightsStatChip(
                    label: 'Tercapai',
                    value: '${(rate * 100).round()}%',
                    icon: FontAwesomeIcons.circleCheck,
                    color: rate >= 0.7
                        ? AppColors.success
                        : rate >= 0.4
                            ? AppColors.warning
                            : AppColors.error,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: InsightsStatChip(
                    label: 'Kelelahan',
                    value: score.toStringAsFixed(0),
                    icon: FontAwesomeIcons.heartPulse,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        SlideFadeIn(
          index: 1,
          child: InsightsPanelCard(
            title: 'Target Poin Harian',
            subtitle:
                'Diselaraskan dengan batas harian ${maxDailyPointTarget.toPointsLabel} pts',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${target.toPointsLabel} pts',
                      style: AppText.headline.copyWith(
                        color: AppColors.primaryLight,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        target < 300
                            ? 'Santai'
                            : target < 700
                                ? 'Moderat'
                                : 'Intensif',
                        style: AppText.label.copyWith(
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: target,
                  min: minDailyPointTarget,
                  max: maxDailyPointTarget,
                  divisions: 38,
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.surfaceElevated,
                  onChanged: (v) => setState(() => _localTarget = v),
                  onChangeEnd: (v) {
                    insights.setDailyTarget(v);
                    setState(() => _localTarget = null);
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${minDailyPointTarget.toPointsLabel} pts',
                      style: AppText.caption.copyWith(fontSize: 10),
                    ),
                    Text(
                      '${maxDailyPointTarget.toPointsLabel} pts',
                      style: AppText.caption.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SlideFadeIn(
          index: 2,
          child: InsightsPanelCard(
            title: 'Target vs Aktual (14 Hari)',
            subtitle: 'Batang hijau menandakan target harian tercapai',
            child: last14.isEmpty
                ? const AppEmptyState(
                    icon: FontAwesomeIcons.chartBar,
                    title: 'Belum Ada Data',
                    subtitle: 'Catat aktivitas untuk memantau konsistensi.',
                  )
                : SizedBox(
                    height: 176,
                    child: BarChart(
                      BarChartData(
                        barGroups: barGroups,
                        maxY: maxY < 1 ? 500 : maxY,
                        borderData: FlBorderData(show: false),
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: target,
                              color: AppColors.warning,
                              strokeWidth: 1.5,
                              dashArray: [5, 3],
                            ),
                          ],
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.glassBorder,
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 20,
                              interval: 2,
                              getTitlesWidget: (v, _) {
                                final idx = v.toInt();
                                if (idx < 0 || idx >= last14.length) {
                                  return const SizedBox.shrink();
                                }
                                return Text(
                                  AppDateUtils.formatDayMonth(last14[idx].key),
                                  style: AppText.caption.copyWith(fontSize: 9),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        SlideFadeIn(
          index: 3,
          child: InsightsPanelCard(
            title: 'Skor Kelelahan',
            subtitle: 'Berdasarkan beban & variasi aktivitas 7 hari terakhir',
            child: BurnoutGauge(score: score, status: status),
          ),
        ),
        SlideFadeIn(
          index: 4,
          child: InsightsSmartTipCard(
            title: 'Analisis Keseimbangan',
            content: wellbeing.balanceInsight,
            icon: status == BurnoutStatus.healthy
                ? FontAwesomeIcons.circleCheck
                : FontAwesomeIcons.circleExclamation,
            color: statusColor,
          ),
        ),
        SlideFadeIn(
          index: 5,
          child: InsightsPanelCard(
            title: 'Hari Istirahat',
            subtitle:
                'Streak tetap aman · +10 poin perawatan diri · Maks 1x per 7 hari',
            child: AppSecondaryButton(
              label: wellbeing.canDeclareRestDay
                  ? 'Aktifkan Hari Istirahat (+10 pts)'
                  : 'Sudah dipakai minggu ini (Total: ${wellbeing.restDayCount}x)',
              icon: FontAwesomeIcons.sun,
              color: wellbeing.canDeclareRestDay
                  ? AppColors.success
                  : AppColors.textDisabled,
              onTap: wellbeing.canDeclareRestDay
                  ? () {
                      final ok = wellbeing.declareRestDay();
                      if (ok && context.mounted) {
                        AppSnackBar.show(
                          context,
                          'Hari Istirahat diaktifkan! +10 pts dan streakmu tetap aman.',
                          type: AppSnackBarType.success,
                        );
                      }
                    }
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
