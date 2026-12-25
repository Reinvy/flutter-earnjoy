import 'dart:math' show Random;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/app_icon_registry.dart';
import 'package:earnjoy/core/utils/to_one_helpers.dart';
import 'package:earnjoy/core/widgets/app_bottom_sheet.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/app_pill_tab_bar.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/activity_preset.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/domain/services/point_engine.dart';
import 'package:earnjoy/features/home/providers/activity_provider.dart';

/// Bottom sheet terpadu untuk mencatat aktivitas:
/// - Tab 1 (**Cepat / Preset**): 1-tap preset dengan ikon asli & preview poin.
/// - Tab 2 (**Manual**): input aktivitas sekali jalan + opsi simpan sebagai preset.
class UnifiedLogSheet extends StatefulWidget {
  final String? initialQuery;
  final String? initialCategory;
  final int? initialDurationMinutes;

  const UnifiedLogSheet({
    super.key,
    this.initialQuery,
    this.initialCategory,
    this.initialDurationMinutes,
  });

  static Future<void> show(
    BuildContext context, {
    String? initialQuery,
    String? initialCategory,
    int? initialDurationMinutes,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      builder: (_) => UnifiedLogSheet(
        initialQuery: initialQuery,
        initialCategory: initialCategory,
        initialDurationMinutes: initialDurationMinutes,
      ),
    );
  }

  @override
  State<UnifiedLogSheet> createState() => _UnifiedLogSheetState();
}

class _UnifiedLogSheetState extends State<UnifiedLogSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  // Manual tab state
  final _titleCtrl = TextEditingController();
  final _durationCtrl = TextEditingController(text: '30');
  Category? _selectedCategory;
  bool _saveAsPreset = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ActivityProvider>();
      if (provider.categories.isNotEmpty) {
        Category? preCat;
        if (widget.initialCategory != null) {
          preCat = provider.categories
              .where(
                (c) =>
                    c.name.toLowerCase() ==
                    widget.initialCategory!.toLowerCase(),
              )
              .firstOrNull;
        }
        setState(() => _selectedCategory = preCat ?? provider.categories.first);
      }

      if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
        final matched = provider.findPresetMatching(widget.initialQuery!);
        if (matched != null) {
          _logPreset(matched);
        } else {
          _titleCtrl.text = widget.initialQuery!;
          if (widget.initialDurationMinutes != null &&
              widget.initialDurationMinutes! > 0) {
            _durationCtrl.text = '${widget.initialDurationMinutes}';
          }
          _tabCtrl.animateTo(1);
        }
      }
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _titleCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  void _logPreset(ActivityPreset preset) {
    final categoryId = preset.category.safeTargetId((c) => c.id);
    if (categoryId == 0) return;

    final provider = context.read<ActivityProvider>();
    final result = provider.logActivity(
      title: preset.title,
      categoryId: categoryId,
      durationMinutes: preset.durationMinutes,
    );

    Navigator.pop(context);
    if (!mounted) return;
    _showResultFeedback(context, preset.title, result?.points);
  }

  void _submitManual() {
    final title = _titleCtrl.text.trim();
    final duration = int.tryParse(_durationCtrl.text.trim()) ?? 0;
    final category = _selectedCategory;

    if (title.isEmpty || duration <= 0 || category == null) {
      AppSnackBar.show(
        context,
        'Isi nama aktivitas, pilih kategori, dan durasi > 0 menit.',
        type: AppSnackBarType.warning,
      );
      return;
    }

    final provider = context.read<ActivityProvider>();
    if (_saveAsPreset) {
      provider.addPreset(
        title: title,
        categoryId: category.id,
        durationMinutes: duration,
      );
    }

    final result = provider.logActivity(
      title: title,
      categoryId: category.id,
      durationMinutes: duration,
    );

    Navigator.pop(context);
    if (!mounted) return;
    _showResultFeedback(context, title, result?.points);
  }

  void _showResultFeedback(BuildContext ctx, String title, double? points) {
    HapticFeedback.mediumImpact();
    if (points == null) {
      AppSnackBar.show(
        ctx,
        'Batas poin harian (${maxPointsPerDay.toPointsLabel} pts) sudah tercapai.',
        type: AppSnackBarType.warning,
      );
      return;
    }
    if (points < 0) {
      AppSnackBar.show(
        ctx,
        '$title dicatat (${points.toStringAsFixed(0)} pts). Streak tidak bertambah.',
        type: AppSnackBarType.warning,
      );
      return;
    }
    final msg = motivationMessages[Random().nextInt(motivationMessages.length)]
        .replaceAll('{points}', points.toStringAsFixed(0));
    AppSnackBar.show(ctx, msg, type: AppSnackBarType.success);
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: 'Catat Aktivitas',
      subtitle: 'Pilih preset cepat atau catat secara manual.',
      scrollable: false,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.62,
        child: Column(
          children: [
            AppPillTabBar(
              controller: _tabCtrl,
              items: const [
                AppPillTabItem(label: 'Catat Cepat', icon: FontAwesomeIcons.bolt),
                AppPillTabItem(label: 'Manual', icon: FontAwesomeIcons.pen),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _PresetListTab(
                    onTapPreset: _logPreset,
                    onCreatePreset: () => _tabCtrl.animateTo(1),
                  ),
                  _ManualEntryTab(
                    titleCtrl: _titleCtrl,
                    durationCtrl: _durationCtrl,
                    selectedCategory: _selectedCategory,
                    saveAsPreset: _saveAsPreset,
                    onCategoryChanged: (c) =>
                        setState(() => _selectedCategory = c),
                    onSaveAsPresetChanged: (v) =>
                        setState(() => _saveAsPreset = v),
                    onDurationChanged: () => setState(() {}),
                    onSubmit: _submitManual,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetListTab extends StatelessWidget {
  final ValueChanged<ActivityPreset> onTapPreset;
  final VoidCallback onCreatePreset;

  const _PresetListTab({
    required this.onTapPreset,
    required this.onCreatePreset,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();
    final presets = provider.presets;

    if (presets.isEmpty) {
      return AppEmptyState(
        icon: FontAwesomeIcons.bolt,
        title: 'Belum Ada Preset',
        subtitle: 'Buat preset pertamamu dari tab Manual.',
        actionLabel: 'Catat Manual',
        onAction: onCreatePreset,
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: presets.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final preset = presets[index];
        final category = preset.category.target;
        final catName = category?.name ?? 'Other';
        final isNegative = category?.isNegative ?? false;
        final color =
            AppColors.activityColorFor(catName, isNegative: isNegative);
        final penaltyCount = category == null
            ? 0
            : provider.penaltyCountForCategory(category.id);
        final estimate = category == null
            ? 0.0
            : provider.estimatePoints(
                category: category,
                durationMinutes: preset.durationMinutes,
              );
        final pctFactor = penaltyCount > 0 && !isNegative
            ? (PointEngine.applyDiminishingReturn(1.0, penaltyCount) * 100)
                .round()
            : 100;

        return AppCard(
          onTap: () => onTapPreset(preset),
          onLongPress: () => _confirmDelete(context, preset),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.smd,
          ),
          child: Row(
            children: [
              CenteredIconBadge(
                icon: AppIconRegistry.iconForCategory(
                  category?.icon,
                  fallbackName: catName,
                ),
                color: color,
                size: 42,
                iconSize: 16,
              ),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preset.title,
                      style: AppText.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          '${AppStrings.activityCategoryLabel(catName)} · ${preset.durationMinutes.minutesToLabel}',
                          style: AppText.caption,
                        ),
                        if (penaltyCount > 0 && !isNegative) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.xs),
                            ),
                            child: Text(
                              '×$pctFactor%',
                              style: AppText.label.copyWith(
                                color: AppColors.warning,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: (isNegative ? AppColors.error : AppColors.success)
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  '${estimate >= 0 ? '+' : ''}${estimate.toStringAsFixed(0)}',
                  style: AppText.label.copyWith(
                    color: isNegative ? AppColors.error : AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ActivityPreset preset,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Preset?'),
        content: Text('Hapus "${preset.title}" dari daftar catat cepat?'),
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
      context.read<ActivityProvider>().deletePreset(preset.id);
    }
  }
}

class _ManualEntryTab extends StatelessWidget {
  final TextEditingController titleCtrl;
  final TextEditingController durationCtrl;
  final Category? selectedCategory;
  final bool saveAsPreset;
  final ValueChanged<Category> onCategoryChanged;
  final ValueChanged<bool> onSaveAsPresetChanged;
  final VoidCallback onDurationChanged;
  final VoidCallback onSubmit;

  const _ManualEntryTab({
    required this.titleCtrl,
    required this.durationCtrl,
    required this.selectedCategory,
    required this.saveAsPreset,
    required this.onCategoryChanged,
    required this.onSaveAsPresetChanged,
    required this.onDurationChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();
    final categories = provider.categories;
    final activeCategory =
        selectedCategory ?? (categories.isNotEmpty ? categories.first : null);
    final duration = int.tryParse(durationCtrl.text.trim()) ?? 0;
    final estimate = activeCategory == null
        ? 0.0
        : provider.estimatePoints(
            category: activeCategory,
            durationMinutes: duration,
          );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: titleCtrl,
            label: 'Nama Aktivitas',
            hint: 'Contoh: Meditasi Pagi',
            prefixIcon: FontAwesomeIcons.penToSquare,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.smd),
          const Text('Kategori', style: AppText.label),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              final isSelected = activeCategory?.id == cat.id;
              final color = AppColors.activityColorFor(
                cat.name,
                isNegative: cat.isNegative,
              );
              return ChoiceChip(
                selected: isSelected,
                onSelected: (_) => onCategoryChanged(cat),
                selectedColor: color.withValues(alpha: 0.22),
                backgroundColor: AppColors.surfaceHigh,
                side: BorderSide(
                  color: isSelected ? color : AppColors.glassBorder,
                ),
                avatar: FaIcon(
                  AppIconRegistry.iconForCategory(
                    cat.icon,
                    fallbackName: cat.name,
                  ),
                  size: 12,
                  color: isSelected ? color : AppColors.textSecondary,
                ),
                label: Text(
                  AppStrings.activityCategoryLabel(cat.name),
                  style: AppText.caption.copyWith(
                    color: isSelected ? color : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.smd),
          AppTextField(
            controller: durationCtrl,
            label: 'Durasi (menit)',
            hint: '30',
            prefixIcon: FontAwesomeIcons.clock,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => onDurationChanged(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            children: [15, 30, 45, 60, 90].map((m) {
              final active = duration == m;
              return ActionChip(
                backgroundColor:
                    active ? AppColors.primaryDim : AppColors.surfaceHigh,
                side: BorderSide(
                  color: active ? AppColors.primary : AppColors.glassBorder,
                ),
                label: Text(
                  m.minutesToLabel,
                  style: AppText.label.copyWith(
                    color: active
                        ? AppColors.primaryLight
                        : AppColors.textSecondary,
                  ),
                ),
                onPressed: () {
                  durationCtrl.text = '$m';
                  onDurationChanged();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.smd),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.primary,
            title: const Text(
              'Simpan juga sebagai preset cepat',
              style: AppText.body,
            ),
            value: saveAsPreset,
            onChanged: (v) => onSaveAsPresetChanged(v ?? false),
          ),
          if (activeCategory != null && duration > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              variant: AppCardVariant.semantic,
              accentColor:
                  activeCategory.isNegative ? AppColors.error : AppColors.success,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.smd,
              ),
              child: Row(
                children: [
                  const Text('Estimasi Poin', style: AppText.caption),
                  const Spacer(),
                  Text(
                    '${estimate >= 0 ? '+' : ''}${estimate.toStringAsFixed(0)} pts',
                    style: AppText.title.copyWith(
                      color: activeCategory.isNegative
                          ? AppColors.error
                          : AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppGradientButton(
            label: 'Simpan Aktivitas',
            icon: FontAwesomeIcons.check,
            onTap: onSubmit,
          ),
        ],
      ),
    );
  }
}
