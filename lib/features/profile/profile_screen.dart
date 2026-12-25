import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/features/home/providers/user_provider.dart';
import 'package:earnjoy/features/profile/widgets/action_tile.dart';
import 'package:earnjoy/features/profile/widgets/badge_grid.dart';
import 'package:earnjoy/features/profile/widgets/budget_setting.dart';
import 'package:earnjoy/features/profile/widgets/category_manager.dart';
import 'package:earnjoy/features/profile/widgets/cloud_sync_card.dart';
import 'package:earnjoy/features/profile/widgets/notification_settings_card.dart';
import 'package:earnjoy/features/profile/widgets/user_header.dart';
import 'package:earnjoy/features/profile/widgets/weekly_summary_card.dart';
import 'package:earnjoy/features/routines/routine_list_screen.dart';
import 'package:earnjoy/features/seasons/season_screen.dart';
import 'package:earnjoy/features/social/social_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _budgetController;
  bool _editingName = false;
  bool _editingBudget = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user;
    _nameController = TextEditingController(text: user.name);
    _budgetController =
        TextEditingController(text: user.monthlyBudget.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _saveName() {
    context.read<UserProvider>().updateName(_nameController.text);
    setState(() => _editingName = false);
    HapticFeedback.selectionClick();
  }

  void _saveBudget() {
    final value = double.tryParse(_budgetController.text.trim());
    if (value != null && value >= 0) {
      context.read<UserProvider>().updateMonthlyBudget(value);
    }
    setState(() => _editingBudget = false);
    HapticFeedback.selectionClick();
  }

  Future<void> _exportData() async {
    final json = context.read<UserProvider>().exportDataJson();
    await Share.share(json, subject: 'Ekspor Data EarnJoy');
  }

  Future<void> _confirmResetData() async {
    final step1 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Semua Data?'),
        content: const Text(
          'Semua riwayat aktivitas, transaksi, wishlist reward, misi, progres musim, '
          'dan lencana akan direset ke nol. Pengaturan profil dan katalog Shop tetap aman.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );
    if (step1 != true || !mounted) return;

    final step2 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Terakhir'),
        content: const Text(
          'Tindakan ini tidak dapat dibatalkan. Disarankan mengekspor data terlebih dahulu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Reset Sekarang'),
          ),
        ],
      ),
    );
    if (step2 != true || !mounted) return;

    await context.read<UserProvider>().resetAllData();
    if (mounted) {
      AppSnackBar.show(
        context,
        'Seluruh progres telah direset ke kondisi awal.',
        type: AppSnackBarType.info,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),
              _ProfileSection(
                title: 'Profil & Statistik',
                icon: FontAwesomeIcons.solidUser,
                children: [
                  UserHeader(
                    user: user,
                    totalEarned: userProvider.totalEarnedPoints,
                    editingName: _editingName,
                    nameController: _nameController,
                    level: userProvider.currentLevel,
                    tierKey: userProvider.currentTierKey,
                    tierLabel: userProvider.currentTierLabel,
                    xpProgress: userProvider.xpProgress,
                    onEditTap: () {
                      _nameController.text = user.name;
                      setState(() {
                        _editingName = true;
                        _editingBudget = false;
                      });
                    },
                    onSaveName: _saveName,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Ringkasan 7 Hari Terakhir', style: AppText.label),
                  const SizedBox(height: 6),
                  WeeklySummaryCard(
                    activitiesCount: userProvider.weeklyActivitiesCount,
                    pointsEarned: userProvider.weeklyEarnedPoints,
                    redeemedCount: userProvider.weeklyRedeemedCount,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Lencana & Pencapaian', style: AppText.label),
                  const SizedBox(height: 6),
                  const BadgeGrid(),
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              _ProfileSection(
                title: 'Fitur & Eksplorasi',
                icon: FontAwesomeIcons.compass,
                children: [
                  ActionTile(
                    icon: FontAwesomeIcons.layerGroup,
                    label: 'Rutinitas',
                    subtitle: 'Kelola dan jalankan rangkaian kebiasaan',
                    iconColor: AppColors.info,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RoutineListScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ActionTile(
                    icon: FontAwesomeIcons.trophy,
                    label: 'Musim Aktif',
                    subtitle: 'Pantau XP musim dan hadiah milestone',
                    iconColor: AppColors.primaryLight,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SeasonScreen()),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ActionTile(
                    icon: FontAwesomeIcons.users,
                    label: 'Sosial & Teman',
                    subtitle: 'Partner, duel mingguan, dan tantangan tim (lokal)',
                    iconColor: AppColors.success,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SocialScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              _ProfileSection(
                title: 'Target & Kategori',
                icon: FontAwesomeIcons.bullseye,
                children: [
                  const Text(
                    'Isi 0 jika kamu ingin budget penukaran bulanan tanpa batas.',
                    style: AppText.caption,
                  ),
                  const SizedBox(height: 8),
                  BudgetSetting(
                    user: user,
                    editing: _editingBudget,
                    controller: _budgetController,
                    onEditTap: () {
                      _budgetController.text =
                          user.monthlyBudget.toStringAsFixed(0);
                      setState(() {
                        _editingBudget = true;
                        _editingName = false;
                      });
                    },
                    onSave: _saveBudget,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Kategori Aktivitas', style: AppText.label),
                  const SizedBox(height: 6),
                  const CategoryManager(),
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              _ProfileSection(
                title: 'Pengaturan & Data',
                icon: FontAwesomeIcons.sliders,
                children: [
                  const NotificationSettingsCard(),
                  const SizedBox(height: AppSpacing.md),
                  const CloudSyncCard(),
                  const SizedBox(height: AppSpacing.md),
                  ActionTile(
                    icon: FontAwesomeIcons.fileExport,
                    label: 'Ekspor Data',
                    subtitle: 'Bagikan cadangan seluruh datamu sebagai JSON',
                    iconColor: AppColors.primary,
                    onTap: _exportData,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ActionTile(
                    icon: FontAwesomeIcons.trashCan,
                    label: 'Reset Semua Data',
                    subtitle: 'Kosongkan progres lokal dengan konfirmasi 2 langkah',
                    iconColor: AppColors.error,
                    onTap: _confirmResetData,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final FaIconData icon;
  final List<Widget> children;

  const _ProfileSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CenteredIconBadge(
                icon: icon,
                color: AppColors.primary,
                size: 28,
                iconSize: 12,
                circle: true,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(title, style: AppText.title),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}
