import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/features/profile/providers/notification_provider.dart';

class NotificationSettingsCard extends StatelessWidget {
  const NotificationSettingsCard({super.key});

  String _fmtHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final best = provider.bestReminderTime;
    final bestLabel =
        '${best.hour.toString().padLeft(2, '0')}:${best.minute.toString().padLeft(2, '0')}';

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _SettingRow(
            icon: FontAwesomeIcons.bell,
            iconColor: AppColors.primary,
            title: 'Notifikasi Pintar',
            subtitle: 'Pengingat sesuai pola aktivitasmu',
            trailing: Switch.adaptive(
              value: provider.notificationsEnabled,
              activeThumbColor: AppColors.primary,
              onChanged: (_) => provider.toggleNotifications(),
            ),
          ),
          if (provider.notificationsEnabled) ...[
            const Divider(),
            _SettingRow(
              icon: FontAwesomeIcons.clock,
              iconColor: AppColors.success,
              title: 'Jam Pengingat',
              subtitle: provider.isAutoMode
                  ? 'Otomatis ($bestLabel dari 30 aktivitas terakhir)'
                  : 'Manual pukul ${_fmtHour(provider.preferredReminderHour)}',
              trailing: const FaIcon(
                FontAwesomeIcons.chevronRight,
                color: AppColors.textDisabled,
                size: 13,
              ),
              onTap: () => _pickReminderMode(context, provider),
            ),
            const Divider(),
            _SettingRow(
              icon: FontAwesomeIcons.moon,
              iconColor: AppColors.warning,
              title: 'Jam Tenang',
              subtitle:
                  '${_fmtHour(provider.quietHoursStart)} – ${_fmtHour(provider.quietHoursEnd)} (tanpa notifikasi)',
              trailing: const FaIcon(
                FontAwesomeIcons.chevronRight,
                color: AppColors.textDisabled,
                size: 13,
              ),
              onTap: () => _pickQuietHours(context, provider),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickReminderMode(
    BuildContext context,
    NotificationProvider provider,
  ) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Pilih Jam Pengingat'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'auto'),
            child: const Text('Otomatis (berdasarkan pola aktivitas)'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'manual'),
            child: const Text('Pilih jam manual...'),
          ),
        ],
      ),
    );

    if (choice == null || !context.mounted) return;
    if (choice == 'auto') {
      await provider.setPreferredReminderHour(-1);
    } else {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: provider.preferredReminderHour >= 0
              ? provider.preferredReminderHour
              : provider.bestReminderTime.hour,
          minute: 0,
        ),
        helpText: 'Pilih jam pengingat harian',
      );
      if (picked != null) {
        await provider.setPreferredReminderHour(picked.hour);
      }
    }
  }

  Future<void> _pickQuietHours(
    BuildContext context,
    NotificationProvider provider,
  ) async {
    final start = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: provider.quietHoursStart, minute: 0),
      helpText: 'Jam tenang mulai',
    );
    if (start == null || !context.mounted) return;

    final end = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: provider.quietHoursEnd, minute: 0),
      helpText: 'Jam tenang selesai',
    );
    if (end == null) return;

    await provider.setQuietHours(startHour: start.hour, endHour: end.hour);
  }
}

class _SettingRow extends StatelessWidget {
  final FaIconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.smd,
        ),
        child: Row(
          children: [
            CenteredIconBadge(
              icon: icon,
              color: iconColor,
              size: 38,
              iconSize: 16,
            ),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.subtitle),
                  Text(subtitle, style: AppText.caption.copyWith(fontSize: 11)),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
