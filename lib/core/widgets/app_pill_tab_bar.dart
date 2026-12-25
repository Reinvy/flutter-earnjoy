import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme.dart';

class AppPillTabItem {
  final String label;
  final FaIconData? icon;

  const AppPillTabItem({required this.label, this.icon});
}

/// TabBar berbentuk pill dengan indikator gradient yang dipakai seragam
/// oleh RewardScreen, InsightsScreen, dan UnifiedLogSheet.
class AppPillTabBar extends StatelessWidget {
  final TabController controller;
  final List<AppPillTabItem> items;
  final EdgeInsetsGeometry? margin;
  final double height;

  const AppPillTabBar({
    super.key,
    required this.controller,
    required this.items,
    this.margin,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: margin,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: TabBar(
        controller: controller,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          gradient: AppGradients.primary,
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: AppText.caption.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: AppText.caption.copyWith(
          fontWeight: FontWeight.w500,
        ),
        padding: EdgeInsets.zero,
        tabs: items
            .map(
              (item) => Tab(
                height: height - 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (item.icon != null) ...[
                      FaIcon(item.icon, size: 11),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        item.label,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
