import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/features/insights/providers/insights_provider.dart';

class InsightsPanelCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  const InsightsPanelCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.smd,
        AppSpacing.screenH,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.title.copyWith(fontSize: 15)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppText.caption),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class InsightsStatChip extends StatelessWidget {
  final String label;
  final String value;
  final FaIconData icon;
  final Color? color;

  const InsightsStatChip({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.primary;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FaIcon(icon, size: 11, color: accent),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  value,
                  style: AppText.subtitle.copyWith(
                    color: color ?? AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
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

class InsightsSmartTipCard extends StatelessWidget {
  final String title;
  final String content;
  final FaIconData icon;
  final Color color;

  const InsightsSmartTipCard({
    super.key,
    required this.title,
    required this.content,
    required this.icon,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.semantic,
      accentColor: color,
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.smd,
        AppSpacing.screenH,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CenteredIconBadge(
            icon: icon,
            color: color,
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
                  title,
                  style: AppText.subtitle.copyWith(color: color, fontSize: 13),
                ),
                const SizedBox(height: 3),
                Text(
                  content,
                  style: AppText.body.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class InsightsPeriodToggle extends StatelessWidget {
  const InsightsPeriodToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InsightsProvider>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (period, label) in const [
          (InsightsPeriod.week, '7H'),
          (InsightsPeriod.month, '30H'),
          (InsightsPeriod.allTime, '90H'),
        ])
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.full),
              onTap: () => provider.setPeriod(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: provider.period == period
                      ? AppColors.primary
                      : AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: provider.period == period
                        ? AppColors.primaryLight.withValues(alpha: 0.4)
                        : AppColors.glassBorder,
                  ),
                ),
                child: Text(
                  label,
                  style: AppText.label.copyWith(
                    fontSize: 10,
                    color: provider.period == period
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
