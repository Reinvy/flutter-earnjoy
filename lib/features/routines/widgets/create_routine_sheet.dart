import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_bottom_sheet.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/features/home/providers/activity_provider.dart';
import 'package:earnjoy/features/routines/providers/habit_stack_provider.dart';

class _DraftStep {
  final TextEditingController titleCtrl;
  final TextEditingController durationCtrl;
  int categoryId;

  _DraftStep({
    required this.titleCtrl,
    required this.durationCtrl,
    required this.categoryId,
  });

  void dispose() {
    titleCtrl.dispose();
    durationCtrl.dispose();
  }
}

class CreateRoutineSheet extends StatefulWidget {
  const CreateRoutineSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      builder: (_) => const CreateRoutineSheet(),
    );
  }

  @override
  State<CreateRoutineSheet> createState() => _CreateRoutineSheetState();
}

class _CreateRoutineSheetState extends State<CreateRoutineSheet> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final List<_DraftStep> _steps = [];

  @override
  void initState() {
    super.initState();
    final categories = context
        .read<ActivityProvider>()
        .categories
        .where((c) => !c.isNegative)
        .toList();
    final defaultCatId = categories.isNotEmpty ? categories.first.id : 0;
    _steps.add(
      _DraftStep(
        titleCtrl: TextEditingController(),
        durationCtrl: TextEditingController(text: '20'),
        categoryId: defaultCatId,
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    for (final s in _steps) {
      s.dispose();
    }
    super.dispose();
  }

  int get _estimatedBonus {
    final totalMinutes = _steps.fold<int>(
      0,
      (sum, s) => sum + (int.tryParse(s.durationCtrl.text.trim()) ?? 0),
    );
    return (totalMinutes * 0.8).round().clamp(20, 200);
  }

  void _addStep(int defaultCatId) {
    setState(() {
      _steps.add(
        _DraftStep(
          titleCtrl: TextEditingController(),
          durationCtrl: TextEditingController(text: '15'),
          categoryId: defaultCatId,
        ),
      );
    });
  }

  void _removeStep(int index) {
    if (_steps.length <= 1) return;
    setState(() {
      final removed = _steps.removeAt(index);
      removed.dispose();
    });
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      AppSnackBar.show(
        context,
        'Nama rutinitas wajib diisi.',
        type: AppSnackBarType.warning,
      );
      return;
    }

    final parsedSteps =
        <({String title, int categoryId, int durationMinutes})>[];
    for (final s in _steps) {
      final title = s.titleCtrl.text.trim();
      final duration = int.tryParse(s.durationCtrl.text.trim()) ?? 0;
      if (title.isEmpty || duration <= 0 || s.categoryId == 0) {
        AppSnackBar.show(
          context,
          'Lengkapi judul, kategori, dan durasi setiap langkah.',
          type: AppSnackBarType.warning,
        );
        return;
      }
      parsedSteps.add((
        title: title,
        categoryId: s.categoryId,
        durationMinutes: duration,
      ));
    }

    context.read<HabitStackProvider>().createCustomStack(
          name: name,
          description: _descCtrl.text.trim().isEmpty
              ? 'Rutinitas kustom ${parsedSteps.length} langkah'
              : _descCtrl.text.trim(),
          steps: parsedSteps,
        );

    HapticFeedback.mediumImpact();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = context
        .watch<ActivityProvider>()
        .categories
        .where((c) => !c.isNegative)
        .toList();
    final defaultCatId = categories.isNotEmpty ? categories.first.id : 0;

    return AppBottomSheet(
      title: 'Buat Rutinitas Baru',
      subtitle: 'Bonus otomatis: +$_estimatedBonus pts saat selesai',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _nameCtrl,
            label: 'Nama Rutinitas',
            hint: 'Contoh: Ritual Pagi Fokus',
            prefixIcon: FontAwesomeIcons.layerGroup,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _descCtrl,
            label: 'Deskripsi (opsional)',
            hint: 'Penjelasan singkat rutinitasmu',
            prefixIcon: FontAwesomeIcons.alignLeft,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Expanded(
                child: Text('Langkah Aktivitas', style: AppText.subtitle),
              ),
              AppPillButton(
                label: 'Tambah Langkah',
                icon: FontAwesomeIcons.plus,
                filled: false,
                onTap: () => _addStep(defaultCatId),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...List.generate(_steps.length, (i) {
            final step = _steps[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                variant: AppCardVariant.subtle,
                padding: const EdgeInsets.all(AppSpacing.smd),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Langkah ${i + 1}',
                          style: AppText.label.copyWith(
                            color: AppColors.primaryLight,
                          ),
                        ),
                        const Spacer(),
                        if (_steps.length > 1)
                          IconButton(
                            tooltip: 'Hapus langkah',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _removeStep(i),
                            icon: const FaIcon(
                              FontAwesomeIcons.trash,
                              size: 13,
                              color: AppColors.error,
                            ),
                          ),
                      ],
                    ),
                    AppTextField(
                      controller: step.titleCtrl,
                      hint: 'Judul aktivitas',
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<int>(
                            initialValue: categories.any(
                              (c) => c.id == step.categoryId,
                            )
                                ? step.categoryId
                                : defaultCatId,
                            dropdownColor: AppColors.surfaceElevated,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            items: categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(
                                      AppStrings.activityCategoryLabel(c.name),
                                      style: AppText.body.copyWith(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => step.categoryId = val);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppTextField(
                            controller: step.durationCtrl,
                            hint: 'Menit',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.md),
          AppGradientButton(
            label: 'Simpan Rutinitas',
            icon: FontAwesomeIcons.check,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}
