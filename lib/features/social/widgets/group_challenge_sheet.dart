import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_bottom_sheet.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/features/social/providers/social_provider.dart';

class GroupChallengeSheet extends StatefulWidget {
  const GroupChallengeSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      builder: (_) => const GroupChallengeSheet(),
    );
  }

  @override
  State<GroupChallengeSheet> createState() => _GroupChallengeSheetState();
}

class _GroupChallengeSheetState extends State<GroupChallengeSheet> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _targetCtrl = TextEditingController(text: '3000');
  final _memberCtrl = TextEditingController();
  final List<String> _members = [];
  int _durationDays = 7;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _targetCtrl.dispose();
    _memberCtrl.dispose();
    super.dispose();
  }

  void _addMember() {
    final name = _memberCtrl.text.trim();
    if (name.isEmpty || _members.length >= 5) return;
    setState(() => _members.add(name));
    _memberCtrl.clear();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    final target = double.tryParse(_targetCtrl.text.trim()) ?? 0;
    if (name.isEmpty || target <= 0) {
      AppSnackBar.show(
        context,
        'Isi nama tantangan dan target poin > 0.',
        type: AppSnackBarType.warning,
      );
      return;
    }

    final ok = context.read<SocialProvider>().createGroupChallenge(
          name: name,
          description: _descCtrl.text.trim(),
          targetPoints: target,
          durationDays: _durationDays,
          memberNames: _members,
        );
    if (!ok) {
      AppSnackBar.show(
        context,
        'Masih ada tantangan tim yang sedang aktif.',
        type: AppSnackBarType.warning,
      );
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: 'Buat Tantangan Tim',
      subtitle: 'Kumpulkan poin bersama dalam periode tertentu (mode lokal).',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _nameCtrl,
            label: 'Nama Tantangan',
            hint: 'Contoh: Pekan Fokus Bersama',
            prefixIcon: FontAwesomeIcons.flag,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.smd),
          AppTextField(
            controller: _descCtrl,
            label: 'Deskripsi (opsional)',
            hint: 'Aturan atau tujuan tantangan',
            prefixIcon: FontAwesomeIcons.noteSticky,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.smd),
          AppTextField(
            controller: _targetCtrl,
            label: 'Target Poin Kolektif',
            hint: '3000',
            prefixIcon: FontAwesomeIcons.bolt,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Durasi', style: AppText.label),
          const SizedBox(height: 6),
          Row(
            children: [3, 7, 14].map((d) {
              final selected = _durationDays == d;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: d == 14 ? 0 : 8),
                  child: ChoiceChip(
                    selected: selected,
                    onSelected: (_) => setState(() => _durationDays = d),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surfaceHigh,
                    label: Center(
                      child: Text(
                        '$d hari',
                        style: AppText.caption.copyWith(
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Anggota Tim (maks. 5 orang)', style: AppText.label),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _memberCtrl,
                  hint: 'Nama anggota',
                  prefixIcon: FontAwesomeIcons.userPlus,
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Tambah anggota',
                onPressed: _addMember,
                icon: const FaIcon(
                  FontAwesomeIcons.circlePlus,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (_members.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _members
                  .map(
                    (name) => Chip(
                      label: Text(name, style: AppText.caption),
                      backgroundColor: AppColors.surfaceHigh,
                      deleteIcon: const FaIcon(
                        FontAwesomeIcons.xmark,
                        size: 12,
                      ),
                      onDeleted: () => setState(() => _members.remove(name)),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppGradientButton(
            label: 'Mulai Tantangan',
            icon: FontAwesomeIcons.rocket,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}
