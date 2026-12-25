import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_pill_tab_bar.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/features/insights/providers/insights_provider.dart';
import 'package:earnjoy/features/insights/providers/wellbeing_provider.dart';
import 'package:earnjoy/features/insights/widgets/balance_tab.dart';
import 'package:earnjoy/features/insights/widgets/productivity_tab.dart';
import 'package:earnjoy/features/insights/widgets/summary_tab.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() {
    context.read<InsightsProvider>().refresh();
    context.read<WellbeingProvider>().refresh();
    AppSnackBar.show(
      context,
      'Data analitik berhasil diperbarui.',
      type: AppSnackBarType.success,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.md,
                AppSpacing.screenH,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  const FaIcon(
                    FontAwesomeIcons.chartLine,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Text('Analitik', style: AppText.headline),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Perbarui data',
                    onPressed: _refresh,
                    icon: const FaIcon(
                      FontAwesomeIcons.arrowsRotate,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AppPillTabBar(
              controller: _tabController,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
              items: const [
                AppPillTabItem(
                  label: 'Ringkasan',
                  icon: FontAwesomeIcons.chartSimple,
                ),
                AppPillTabItem(
                  label: 'Produktif',
                  icon: FontAwesomeIcons.bolt,
                ),
                AppPillTabItem(
                  label: 'Seimbang',
                  icon: FontAwesomeIcons.heartPulse,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [
                  SummaryTab(),
                  ProductivityTab(),
                  BalanceTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
