import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/app/app_router.dart';
import 'package:earnjoy/app/widgets/badge_toast.dart';
import 'package:earnjoy/app/widgets/level_up_dialog.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/features/home/home_screen.dart';
import 'package:earnjoy/features/home/widgets/unified_log_sheet.dart';
import 'package:earnjoy/features/insights/insights_screen.dart';
import 'package:earnjoy/features/profile/profile_screen.dart';
import 'package:earnjoy/features/rewards/reward_screen.dart';

class _NavItem {
  final FaIconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

const _navItems = [
  _NavItem(icon: FontAwesomeIcons.house, label: 'Beranda'),
  _NavItem(icon: FontAwesomeIcons.chartLine, label: 'Analitik'),
  _NavItem(icon: FontAwesomeIcons.gift, label: 'Reward'),
  _NavItem(icon: FontAwesomeIcons.user, label: 'Profil'),
];

class MainShell extends StatefulWidget {
  final DeepLinkAction? deepLinkAction;
  final int initialTabIndex;

  const MainShell({
    super.key,
    this.deepLinkAction,
    this.initialTabIndex = 0,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex;
  int? _lastHandledRequestId;
  StreamSubscription<AppUiEvent>? _uiEventSub;

  static const _screens = [
    HomeScreen(),
    InsightsScreen(),
    RewardScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, _screens.length - 1);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final coordinator = context.read<AppCoordinator>();
      _uiEventSub = coordinator.uiEvents.listen(_handleUiEvent);
      _processDeepLinkIfNew(widget.deepLinkAction);
    });
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.deepLinkAction?.requestId != _lastHandledRequestId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _processDeepLinkIfNew(widget.deepLinkAction);
      });
    }
  }

  @override
  void dispose() {
    _uiEventSub?.cancel();
    super.dispose();
  }

  void _processDeepLinkIfNew(DeepLinkAction? action) {
    if (action == null || action.requestId == _lastHandledRequestId) return;
    _lastHandledRequestId = action.requestId;

    if (action is SwitchTabAction) {
      setState(() => _selectedIndex = action.tabIndex.clamp(0, _screens.length - 1));
    } else if (action is QuickLogDeepLinkAction) {
      setState(() => _selectedIndex = 0);
      UnifiedLogSheet.show(
        context,
        initialQuery: action.title,
        initialCategory: action.category,
        initialDurationMinutes: action.durationMinutes,
      );
    }
  }

  void _handleUiEvent(AppUiEvent event) {
    if (!mounted) return;
    switch (event) {
      case LevelUpUiEvent(:final newLevel, :final tierName):
        LevelUpDialog.show(context, newLevel, tierName);
      case BadgeUnlockedUiEvent(:final badge):
        GlobalBadgeToast.show(context, badge);
      case QuestsCompletedUiEvent(:final quests, :final totalBonus):
        final titles = quests.map((q) => q.title).join(', ');
        AppSnackBar.show(
          context,
          '$titles (+${totalBonus.toStringAsFixed(0)} pts bonus)',
          title: 'Misi Selesai!',
          type: AppSnackBarType.success,
        );
      case SeasonMilestonesUiEvent(:final milestones, :final totalBonus):
        final titles = milestones.map((m) => m.title).join(', ');
        AppSnackBar.show(
          context,
          '$titles (+${totalBonus.toStringAsFixed(0)} pts bonus)',
          title: 'Milestone Musim Terbuka!',
          type: AppSnackBarType.info,
        );
    }
  }

  void _onTabTapped(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    const navBarHeight = 68.0;
    const navBarMarginBottom = 14.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(
              bottom: navBarHeight + navBarMarginBottom + bottomInset,
            ),
            child: IndexedStack(index: _selectedIndex, children: _screens),
          ),
          Positioned(
            left: AppSpacing.screenH,
            right: AppSpacing.screenH,
            bottom: navBarMarginBottom + bottomInset,
            child: _FloatingNavBar(
              selectedIndex: _selectedIndex,
              onTabTapped: _onTabTapped,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;

  const _FloatingNavBar({
    required this.selectedIndex,
    required this.onTabTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: AppColors.glassBorderStrong),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.34),
            blurRadius: 14,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: List.generate(_navItems.length, (index) {
          return Expanded(
            child: _NavTab(
              item: _navItems[index],
              isSelected: selectedIndex == index,
              onTap: () => onTabTapped(index),
            ),
          );
        }),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavTab({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textDisabled;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(32),
          child: SizedBox(
            height: 68,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryDim
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: FaIcon(item.icon, size: 17, color: color),
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label.copyWith(
                    fontSize: 10,
                    color: color,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
