import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/data/models/habit_stack.dart';
import 'package:earnjoy/features/routines/providers/habit_stack_provider.dart';
import 'package:earnjoy/features/routines/stack_timer_screen.dart';
import 'package:earnjoy/features/routines/widgets/create_routine_sheet.dart';

class RoutineListScreen extends StatelessWidget {
  const RoutineListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitStackProvider>();
    final stacks = provider.habitStacks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Rutinitas')),
      body: stacks.isEmpty
          ? AppEmptyState(
              icon: FontAwesomeIcons.layerGroup,
              title: 'Belum Ada Rutinitas',
              subtitle:
                  'Rangkai beberapa aktivitas berurutan untuk mendapat bonus poin ekstra.',
              actionLabel: 'Buat Rutinitas',
              onAction: () => CreateRoutineSheet.show(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.md,
                AppSpacing.screenH,
                100,
              ),
              itemCount: stacks.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) => _RoutineCard(
                stack: stacks[index],
                items: provider.sortedItemsFor(stacks[index]),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => CreateRoutineSheet.show(context),
        icon: const FaIcon(FontAwesomeIcons.plus, size: 14),
        label: const Text('Buat Rutinitas'),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  final HabitStack stack;
  final List<dynamic> items;

  const _RoutineCard({required this.stack, required this.items});

  @override
  Widget build(BuildContext context) {
    final totalMinutes =
        items.fold<int>(0, (sum, i) => sum + (i.durationMinutes as int));

    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => StackTimerScreen(stack: stack)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(stack.name, style: AppText.title),
              ),
              if (stack.bonusPoints > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDim,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.bolt,
                        size: 11,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+${stack.bonusPoints} pts',
                        style: AppText.label.copyWith(
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              if (!stack.isTemplate)
                IconButton(
                  tooltip: 'Hapus rutinitas',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _confirmDelete(context),
                  icon: const FaIcon(
                    FontAwesomeIcons.trash,
                    size: 13,
                    color: AppColors.textDisabled,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(stack.description, style: AppText.caption),
          const SizedBox(height: AppSpacing.smd),
          Row(
            children: [
              const FaIcon(
                FontAwesomeIcons.clock,
                size: 11,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                '${items.length} langkah · ${totalMinutes.minutesToLabel}',
                style: AppText.caption,
              ),
              const SizedBox(width: AppSpacing.md),
              if (stack.streakDays > 0) ...[
                const FaIcon(
                  FontAwesomeIcons.fire,
                  size: 11,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 4),
                Text(
                  'Streak ${stack.streakDays} hari',
                  style: AppText.caption.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items.take(3).map((item) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Text(
                  '${item.activityTitle} (${item.durationMinutes}m)',
                  style: AppText.caption.copyWith(fontSize: 11),
                ),
              );
            }).toList(),
          ),
          if (items.length > 3) ...[
            const SizedBox(height: 6),
            Text(
              '+${items.length - 3} langkah lainnya',
              style: AppText.caption.copyWith(color: AppColors.textDisabled),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Rutinitas?'),
        content: Text('Rutinitas "${stack.name}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<HabitStackProvider>().deleteHabitStack(stack.id);
      AppSnackBar.show(
        context,
        'Rutinitas "${stack.name}" dihapus.',
        type: AppSnackBarType.info,
      );
    }
  }
}
