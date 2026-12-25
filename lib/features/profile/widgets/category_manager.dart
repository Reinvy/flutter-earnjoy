import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/app_icon_registry.dart';
import 'package:earnjoy/core/widgets/app_bottom_sheet.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/features/home/providers/activity_provider.dart';

class CategoryManager extends StatelessWidget {
  const CategoryManager({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<ActivityProvider>().categories;

    return Column(
      children: [
        ...categories.map(
          (cat) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _CategoryTile(category: cat),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppSecondaryButton(
          label: 'Tambah Kategori',
          icon: FontAwesomeIcons.plus,
          color: AppColors.primaryLight,
          onTap: () => _CategoryFormSheet.show(context),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.activityColorFor(
      category.name,
      isNegative: category.isNegative,
    );

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.smd,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          CenteredIconBadge(
            icon: AppIconRegistry.iconForCategory(
              category.icon,
              fallbackName: category.name,
            ),
            color: color,
            size: 38,
            iconSize: 16,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        AppStrings.activityCategoryLabel(category.name),
                        style: AppText.subtitle,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (category.isNegative) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          'Negatif',
                          style: AppText.label.copyWith(
                            color: AppColors.error,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  'Bobot: ${category.weight.toStringAsFixed(1)}×',
                  style: AppText.caption,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ubah kategori',
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                _CategoryFormSheet.show(context, existing: category),
            icon: const FaIcon(
              FontAwesomeIcons.pen,
              size: 13,
              color: AppColors.textSecondary,
            ),
          ),
          IconButton(
            tooltip: 'Hapus kategori',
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
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final provider = context.read<ActivityProvider>();
    if (provider.hasActivitiesForCategory(category.id)) {
      AppSnackBar.show(
        context,
        'Kategori ini sudah memiliki riwayat aktivitas sehingga tidak dapat dihapus.',
        type: AppSnackBarType.warning,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text(
          'Menghapus "${AppStrings.activityCategoryLabel(category.name)}" juga akan menghapus preset yang terhubung.',
        ),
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
      final deleted = provider.deleteCategory(category.id);
      if (!deleted) {
        AppSnackBar.show(
          context,
          'Kategori masih memiliki histori aktivitas.',
          type: AppSnackBarType.warning,
        );
      }
    }
  }
}

class _CategoryFormSheet extends StatefulWidget {
  final Category? existing;

  const _CategoryFormSheet({this.existing});

  static Future<void> show(BuildContext context, {Category? existing}) {
    return AppBottomSheet.show<void>(
      context: context,
      builder: (_) => _CategoryFormSheet(existing: existing),
    );
  }

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _weightCtrl;
  late bool _isNegative;
  late String _selectedIcon;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _weightCtrl = TextEditingController(
      text: c != null ? c.weight.toStringAsFixed(1) : '1.0',
    );
    _isNegative = c?.isNegative ?? false;
    _selectedIcon = c?.icon ?? 'label_outline';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    final weight = (double.tryParse(_weightCtrl.text.trim()) ?? 1.0)
        .clamp(0.1, 5.0);
    if (name.isEmpty) {
      AppSnackBar.show(
        context,
        'Nama kategori wajib diisi.',
        type: AppSnackBarType.warning,
      );
      return;
    }

    final provider = context.read<ActivityProvider>();
    if (_isEditing) {
      provider.updateCategory(
        widget.existing!.copyWith(
          name: name,
          weight: weight,
          isNegative: _isNegative,
          icon: _selectedIcon,
        ),
      );
    } else {
      provider.addCategory(
        name: name,
        weight: weight,
        isNegative: _isNegative,
        icon: _selectedIcon,
      );
    }

    HapticFeedback.mediumImpact();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: _isEditing ? 'Ubah Kategori' : 'Kategori Baru',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _nameCtrl,
            label: 'Nama Kategori',
            hint: 'Contoh: Meditasi',
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.smd),
          AppTextField(
            controller: _weightCtrl,
            label: 'Bobot Poin (0.1 – 5.0)',
            hint: '1.0',
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
          ),
          const SizedBox(height: AppSpacing.smd),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Kategori Negatif', style: AppText.subtitle),
            subtitle: const Text(
              'Mengurangi saldo poin dan tidak menambah streak.',
              style: AppText.caption,
            ),
            activeThumbColor: AppColors.error,
            value: _isNegative,
            onChanged: (v) => setState(() => _isNegative = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text('Pilih Ikon', style: AppText.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppIconRegistry.categoryIconEntries.map((entry) {
              final selected = _selectedIcon == entry.$1;
              return InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () => setState(() => _selectedIcon = entry.$1),
                child: CenteredIconBadge(
                  icon: entry.$2,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  backgroundColor:
                      selected ? AppColors.primaryDim : AppColors.surfaceHigh,
                  size: 42,
                  iconSize: 17,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.glassBorder,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppGradientButton(
            label: _isEditing ? 'Simpan Perubahan' : 'Tambah Kategori',
            icon: FontAwesomeIcons.check,
            onTap: _save,
          ),
        ],
      ),
    );
  }
}
