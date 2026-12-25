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

class AddPartnerSheet extends StatefulWidget {
  const AddPartnerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      builder: (_) => const AddPartnerSheet(),
    );
  }

  @override
  State<AddPartnerSheet> createState() => _AddPartnerSheetState();
}

class _AddPartnerSheetState extends State<AddPartnerSheet> {
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = context.read<SocialProvider>().addPartner(
          name: _nameCtrl.text,
          inviteCode: _codeCtrl.text,
        );
    if (!ok) {
      AppSnackBar.show(
        context,
        'Pastikan nama dan kode unik sudah diisi.',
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
      title: 'Tambah Partner',
      subtitle: 'Masukkan nama & kode undangan teman (tersimpan lokal).',
      child: Column(
        children: [
          AppTextField(
            controller: _nameCtrl,
            label: 'Nama Partner',
            hint: 'Contoh: Budi',
            prefixIcon: FontAwesomeIcons.user,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.smd),
          AppTextField(
            controller: _codeCtrl,
            label: 'Kode Undangan',
            hint: 'Contoh: AB3H72XK',
            prefixIcon: FontAwesomeIcons.key,
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppGradientButton(
            label: 'Tambahkan Partner',
            icon: FontAwesomeIcons.userPlus,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}
