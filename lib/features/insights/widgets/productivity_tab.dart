import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/slide_fade_in.dart';
import 'package:earnjoy/features/insights/providers/insights_provider.dart';
import 'package:earnjoy/features/insights/widgets/insights_common.dart';

class ProductivityTab extends StatelessWidget {
  const ProductivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InsightsProvider>();

    final trendData = provider.trendData;
    final spots = trendData
        .map(
          (d) => FlSpot((d['index'] as int).toDouble(), d['points'] as double),
        )
        .toList();
    final maxY = spots.isEmpty
        ? 500.0
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final effectiveMaxY = maxY < 100 ? 500.0 : maxY * 1.25;
    final totalPts = spots.fold(0.0, (s, f) => s + f.y);

    final dist = provider.categoryDistribution;
    final entries = dist.entries.toList();
    final totalMinutes = dist.values.fold(0.0, (s, v) => s + v);
    final dominantCategory = entries.isEmpty
        ? '-'
        : AppStrings.activityCategoryLabel(
            entries.reduce((a, b) => a.value >= b.value ? a : b).key,
          );

    final productivity = provider.hourlyProductivity;
    final goldenHour = provider.goldenHour;
    final maxHourlyVal = productivity.values.isEmpty
        ? 1.0
        : productivity.values.reduce((a, b) => a > b ? a : b);

    final barGroups = List.generate(24, (h) {
      final val = productivity[h] ?? 0.0;
      final isGolden = h == goldenHour;
      return BarChartGroupData(
        x: h,
        barRods: [
          BarChartRodData(
            toY: val,
            color: isGolden
                ? AppColors.warning
                : AppColors.primary.withValues(alpha: 0.72),
            width: 7,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
        ],
      );
    });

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
                    label: 'Total Poin',
                    value: '${totalPts.toPointsLabel} pts',
                    icon: FontAwesomeIcons.solidStar,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: InsightsStatChip(
                    label: 'Jam Emas',
                    value: goldenHour != null
                        ? '${goldenHour.toString().padLeft(2, '0')}:00'
                        : '-',
                    icon: FontAwesomeIcons.clock,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: InsightsStatChip(
                    label: 'Dominan',
                    value: dominantCategory,
                    icon: FontAwesomeIcons.chartPie,
                  ),
                ),
              ],
            ),
          ),
        ),
        SlideFadeIn(
          index: 1,
          child: InsightsPanelCard(
            title: 'Tren Perolehan Poin',
            subtitle: 'Fluktuasi poin positif harian',
            trailing: const InsightsPeriodToggle(),
            child: spots.isEmpty
                ? const AppEmptyState(
                    icon: FontAwesomeIcons.chartLine,
                    title: 'Belum Ada Data Tren',
                    subtitle: 'Catat aktivitas untuk melihat grafik poin harian.',
                  )
                : SizedBox(
                    height: 196,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: effectiveMaxY,
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: effectiveMaxY / 4,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.glassBorder,
                            strokeWidth: 1,
                          ),
                        ),
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipColor: (_) => AppColors.surfaceElevated,
                            getTooltipItems: (touchedSpots) => touchedSpots
                                .map(
                                  (spot) => LineTooltipItem(
                                    '${spot.y.toPointsLabel} pts',
                                    AppText.label.copyWith(
                                      color: AppColors.primaryLight,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        titlesData: FlTitlesData(
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              interval: effectiveMaxY / 4,
                              getTitlesWidget: (v, _) => Text(
                                v == 0
                                    ? '0'
                                    : v >= 1000
                                        ? '${(v / 1000).toStringAsFixed(1)}k'
                                        : v.toStringAsFixed(0),
                                style: AppText.caption.copyWith(fontSize: 9),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              interval: math.max(
                                1.0,
                                (spots.length / 5).ceilToDouble(),
                              ),
                              getTitlesWidget: (v, _) {
                                final idx = v.toInt();
                                if (idx < 0 || idx >= trendData.length) {
                                  return const SizedBox.shrink();
                                }
                                final day = trendData[idx]['day'] as DateTime;
                                return Text(
                                  AppDateUtils.formatDayMonth(day),
                                  style: AppText.caption.copyWith(fontSize: 9),
                                );
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            curveSmoothness: 0.35,
                            gradient: AppGradients.primary,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(show: spots.length <= 14),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary.withValues(alpha: 0.24),
                                  AppColors.primary.withValues(alpha: 0.0),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
        SlideFadeIn(
          index: 2,
          child: InsightsPanelCard(
            title: 'Distribusi Kategori',
            subtitle: 'Porsi durasi aktivitasmu',
            trailing: const InsightsPeriodToggle(),
            child: entries.isEmpty
                ? const AppEmptyState(
                    icon: FontAwesomeIcons.chartPie,
                    title: 'Belum Ada Data Kategori',
                    subtitle: 'Catat aktivitas untuk melihat distribusi waktu.',
                  )
                : Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 156,
                            child: PieChart(
                              PieChartData(
                                centerSpaceRadius: 50,
                                sectionsSpace: 3,
                                startDegreeOffset: -90,
                                sections: List.generate(entries.length, (i) {
                                  final e = entries[i];
                                  return PieChartSectionData(
                                    value: e.value,
                                    color: AppColors.activityColorFor(e.key),
                                    radius: 16,
                                    showTitle: false,
                                  );
                                }),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                provider.totalHoursLogged.toStringAsFixed(1),
                                style: AppText.headline.copyWith(fontSize: 22),
                              ),
                              const Text('jam total', style: AppText.caption),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: entries.map((e) {
                          final pct = totalMinutes == 0
                              ? 0.0
                              : (e.value / totalMinutes * 100);
                          final hours = e.value / 60.0;
                          final color = AppColors.activityColorFor(e.key);
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${AppStrings.activityCategoryLabel(e.key)} '
                                '${pct.toStringAsFixed(0)}% (${hours.toStringAsFixed(1)}j)',
                                style: AppText.caption.copyWith(fontSize: 11),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ],
                  ),
          ),
        ),
        SlideFadeIn(
          index: 3,
          child: InsightsPanelCard(
            title: 'Jam Produktif',
            subtitle: 'Rata-rata poin positif per jam',
            child: productivity.isEmpty
                ? const AppEmptyState(
                    icon: FontAwesomeIcons.clock,
                    title: 'Belum Ada Data Jam',
                    subtitle: 'Catat aktivitas di berbagai jam untuk analisis.',
                  )
                : SizedBox(
                    height: 170,
                    child: BarChart(
                      BarChartData(
                        barGroups: barGroups,
                        maxY: maxHourlyVal < 1 ? 100 : maxHourlyVal * 1.25,
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: maxHourlyVal / 4,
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
                              interval: 4,
                              getTitlesWidget: (v, _) {
                                final h = v.toInt();
                                if (h % 4 != 0) return const SizedBox.shrink();
                                return Text(
                                  h.toString().padLeft(2, '0'),
                                  style: AppText.caption.copyWith(fontSize: 9),
                                );
                              },
                            ),
                          ),
                        ),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => AppColors.surfaceElevated,
                            getTooltipItem: (group, _, rod, __) =>
                                BarTooltipItem(
                              'Pukul ${group.x}:00\n${rod.toY.toPointsLabel} pts',
                              AppText.label.copyWith(
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        SlideFadeIn(
          index: 4,
          child: InsightsSmartTipCard(
            title: goldenHour != null
                ? 'Fokus di Jam Emasmu'
                : 'Optimalkan Waktu Belajar & Kerja',
            content: goldenHour != null
                ? 'Kamu paling produktif sekitar pukul ${goldenHour.toString().padLeft(2, '0')}:00. '
                    'Jadwalkan tugas terberatmu di jam tersebut!'
                : 'Catat lebih banyak aktivitas agar kami bisa mendeteksi jam terbaikmu.',
            icon: FontAwesomeIcons.lightbulb,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}
