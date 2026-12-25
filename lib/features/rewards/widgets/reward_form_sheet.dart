import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/widgets/app_bottom_sheet.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/features/rewards/providers/reward_provider.dart';

/// Satu formulir bersih untuk **Tambah** maupun **Ubah** Reward Wishlist.
class RewardFormSheet extends StatefulWidget {
  final Reward? initialReward;

  const RewardFormSheet({super.key, this.initialReward});

  static Future<void> show(BuildContext context, {Reward? reward}) {
    return AppBottomSheet.show<void>(
      context: context,
      builder: (_) => RewardFormSheet(initialReward: reward),
    );
  }

  @override
  State<RewardFormSheet> createState() => _RewardFormSheetState();
}

class _RewardFormSheetState extends State<RewardFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _costCtrl;

  late String _selectedCategory;
  late String _selectedEmoji;
  late String _selectedRecurrence;
  late int _intervalDays;
  late int _monthlyLimit;
  DateTime? _scheduledFor;

  bool get _isEditing => widget.initialReward != null;

  static const _emojiOptions = [
    '🎁', '🍜', '☕', '🍔', '🍕', '🧋', '🍣',
    '🎬', '🎮', '🎵', '📺', '🛍️', '👟',
    '✈️', '🏖️', '💆', '📚', '🎓', '💻', '🎨', '😴',
  ];

  @override
  void initState() {
    super.initState();
    final r = widget.initialReward;
    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _costCtrl = TextEditingController(
      text: r != null ? r.pointCost.toStringAsFixed(0) : '',
    );
    _selectedCategory = r?.category ?? RewardCategory.food;
    _selectedEmoji = r?.iconEmoji ?? '🎁';
    _selectedRecurrence = r?.recurrenceType ?? RecurrenceType.once;
    _intervalDays = r?.recurrenceIntervalDays ?? 7;
    _monthlyLimit = r?.monthlyLimit ?? 2;
    _scheduledFor = r?.scheduledFor;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduledFor ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _scheduledFor = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameCtrl.text.trim();
    final cost = double.tryParse(_costCtrl.text.trim()) ?? 0;
    final provider = context.read<RewardProvider>();

    if (_isEditing) {
      final original = widget.initialReward!;
      final updated = original.copyWith(
        name: name,
        pointCost: cost,
        category: _selectedCategory,
        iconEmoji: _selectedEmoji,
        recurrenceType: _selectedRecurrence,
        recurrenceIntervalDays:
            _selectedRecurrence == RecurrenceType.recurring
                ? _intervalDays
                : null,
        monthlyLimit:
            _selectedRecurrence == RecurrenceType.limited ? _monthlyLimit : null,
        scheduledFor: _scheduledFor,
        clearScheduledFor: _scheduledFor == null,
      );
      provider.updateReward(updated, previousName: original.name);
    } else {
      provider.addReward(
        name: name,
        pointCost: cost,
        category: _selectedCategory,
        iconEmoji: _selectedEmoji,
        recurrenceType: _selectedRecurrence,
        recurrenceIntervalDays:
            _selectedRecurrence == RecurrenceType.recurring
                ? _intervalDays
                : null,
        monthlyLimit:
            _selectedRecurrence == RecurrenceType.limited ? _monthlyLimit : null,
        scheduledFor: _scheduledFor,
      );
    }

    HapticFeedback.mediumImpact();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: _isEditing ? 'Ubah Reward' : 'Tambah Reward',
      subtitle: 'Tentukan target reward impian yang ingin kamu raih.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih Ikon Emoji', style: AppText.label),
            const SizedBox(height: 6),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _emojiOptions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final emoji = _emojiOptions[i];
                  final selected = emoji == _selectedEmoji;
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    onTap: () => setState(() => _selectedEmoji = emoji),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryDim
                            : AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.glassBorder,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _nameCtrl,
              label: 'Nama Reward',
              hint: 'Contoh: Kopi Susu Favorit',
              prefixIcon: FontAwesomeIcons.gift,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama reward wajib diisi'
                  : null,
            ),
            const SizedBox(height: AppSpacing.smd),
            AppTextField(
              controller: _costCtrl,
              label: 'Biaya Poin',
              hint: 'Contoh: 500',
              prefixIcon: FontAwesomeIcons.coins,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              validator: (v) {
                final n = double.tryParse(v ?? '');
                if (n == null || n <= 0) {
                  return 'Masukkan angka lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Kategori Reward', style: AppText.label),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: RewardCategory.all.map((cat) {
                final selected = cat == _selectedCategory;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                  selectedColor: AppColors.primaryDim,
                  backgroundColor: AppColors.surfaceHigh,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.glassBorder,
                  ),
                  label: Text(
                    '${RewardCategory.emoji(cat)} ${RewardCategory.label(cat)}',
                    style: AppText.caption.copyWith(
                      color: selected
                          ? AppColors.primaryLight
                          : AppColors.textSecondary,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Tipe Ketersediaan', style: AppText.label),
            const SizedBox(height: 6),
            Row(
              children: [
                _RecurrenceOption(
                  label: '1x Saja',
                  selected: _selectedRecurrence == RecurrenceType.once,
                  onTap: () =>
                      setState(() => _selectedRecurrence = RecurrenceType.once),
                ),
                const SizedBox(width: 6),
                _RecurrenceOption(
                  label: 'Berulang',
                  selected: _selectedRecurrence == RecurrenceType.recurring,
                  onTap: () => setState(
                    () => _selectedRecurrence = RecurrenceType.recurring,
                  ),
                ),
                const SizedBox(width: 6),
                _RecurrenceOption(
                  label: 'Terbatas',
                  selected: _selectedRecurrence == RecurrenceType.limited,
                  onTap: () => setState(
                    () => _selectedRecurrence = RecurrenceType.limited,
                  ),
                ),
              ],
            ),
            if (_selectedRecurrence == RecurrenceType.recurring) ...[
              const SizedBox(height: AppSpacing.sm),
              _StepperRow(
                label: 'Jeda ulang',
                value: _intervalDays,
                min: 1,
                max: 30,
                suffix: ' hari',
                onChanged: (v) => setState(() => _intervalDays = v),
              ),
            ],
            if (_selectedRecurrence == RecurrenceType.limited) ...[
              const SizedBox(height: AppSpacing.sm),
              _StepperRow(
                label: 'Maks per bulan',
                value: _monthlyLimit,
                min: 1,
                max: 20,
                suffix: 'x',
                onChanged: (v) => setState(() => _monthlyLimit = v),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            const Text('Jadwal Penukaran (opsional)', style: AppText.label),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: _scheduledFor != null
                        ? AppColors.primary.withValues(alpha: 0.5)
                        : AppColors.glassBorder,
                  ),
                ),
                child: Row(
                  children: [
                    FaIcon(
                      FontAwesomeIcons.calendarDay,
                      size: 14,
                      color: _scheduledFor != null
                          ? AppColors.primaryLight
                          : AppColors.textDisabled,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _scheduledFor != null
                            ? AppDateUtils.formatDateShort(_scheduledFor!)
                            : 'Pilih tanggal buka...',
                        style: AppText.body.copyWith(
                          color: _scheduledFor != null
                              ? AppColors.textPrimary
                              : AppColors.textDisabled,
                        ),
                      ),
                    ),
                    if (_scheduledFor != null)
                      IconButton(
                        tooltip: 'Hapus tanggal',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setState(() => _scheduledFor = null),
                        icon: const FaIcon(
                          FontAwesomeIcons.xmark,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppGradientButton(
              label: _isEditing ? 'Simpan Perubahan' : 'Tambahkan ke Wishlist',
              icon: FontAwesomeIcons.check,
              onTap: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecurrenceOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RecurrenceOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryDim : AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.glassBorder,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppText.caption.copyWith(
              color:
                  selected ? AppColors.primaryLight : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final String suffix;
  final ValueChanged<int> onChanged;

  const _StepperRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.suffix,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppText.body),
        const Spacer(),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const FaIcon(FontAwesomeIcons.minus, size: 12),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryDim,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Text(
            '$value$suffix',
            style: AppText.label.copyWith(color: AppColors.primaryLight),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const FaIcon(FontAwesomeIcons.plus, size: 12),
        ),
      ],
    );
  }
}
