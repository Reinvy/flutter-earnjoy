import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/supabase_config.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/app_text_field.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/features/profile/providers/auth_provider.dart';
import 'package:earnjoy/features/profile/providers/sync_provider.dart';

class CloudSyncCard extends StatefulWidget {
  const CloudSyncCard({super.key});

  @override
  State<CloudSyncCard> createState() => _CloudSyncCardState();
}

class _CloudSyncCardState extends State<CloudSyncCard> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showForm = false;
  bool _isSignUp = false;
  bool _obscurePass = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _toggleForm(bool signUp) {
    setState(() {
      _showForm = !_showForm || _isSignUp != signUp;
      _isSignUp = signUp;
    });
  }

  Future<void> _submit(AuthProvider auth) async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.isEmpty) return;

    final success = _isSignUp
        ? await auth.signUpWithEmail(email, pass)
        : await auth.signInWithEmail(email, pass);

    if (success && mounted) {
      setState(() => _showForm = false);
      await context.read<SyncProvider>().triggerSync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sync = context.watch<SyncProvider>();
    final configured = SupabaseConfig.isConfigured;

    final statusColor = !configured || !auth.isSignedIn
        ? AppColors.textSecondary
        : sync.hasError
            ? AppColors.error
            : sync.isSyncing
                ? AppColors.primary
                : sync.hasSynced
                    ? AppColors.success
                    : AppColors.primaryLight;

    final statusIcon = !configured
        ? FontAwesomeIcons.gear
        : !auth.isSignedIn
            ? FontAwesomeIcons.cloudArrowUp
            : sync.hasError
                ? FontAwesomeIcons.triangleExclamation
                : sync.isSyncing
                    ? FontAwesomeIcons.arrowsRotate
                    : sync.hasSynced
                        ? FontAwesomeIcons.circleCheck
                        : FontAwesomeIcons.cloud;

    final statusLabel = !configured
        ? 'Belum Dikonfigurasi'
        : !auth.isSignedIn
            ? 'Sinkronisasi Cloud Nonaktif'
            : sync.hasError
                ? 'Sinkronisasi Gagal'
                : sync.isSyncing
                    ? 'Menyinkronkan...'
                    : sync.hasSynced
                        ? 'Tersinkronkan'
                        : 'Siap Disinkronkan';

    final statusSubtitle = !configured
        ? 'Kirim SUPABASE_URL & SUPABASE_ANON_KEY via --dart-define.'
        : !auth.isSignedIn
            ? 'Masuk atau daftar untuk menyimpan cadangan di cloud.'
            : sync.hasSynced
                ? 'Terakhir sinkron: ${AppDateUtils.formatRelativeAgo(sync.lastSyncAt!)}'
                : 'Ketuk Sinkron untuk mengunggah & menyatukan data.';

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                CenteredIconBadge(
                  icon: statusIcon,
                  color: statusColor,
                  size: 38,
                  iconSize: 16,
                ),
                const SizedBox(width: AppSpacing.smd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusLabel,
                        style: AppText.subtitle.copyWith(color: statusColor),
                      ),
                      Text(
                        statusSubtitle,
                        style: AppText.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                if (configured && auth.isSignedIn)
                  sync.isSyncing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : TextButton(
                          onPressed: () =>
                              context.read<SyncProvider>().triggerSync(),
                          child: const Text('Sinkron'),
                        ),
              ],
            ),
          ),
          if (auth.error != null) _BannerMsg(message: auth.error!),
          if (sync.hasError && auth.isSignedIn)
            _BannerMsg(message: 'Gagal: ${sync.error}'),
          if (configured && auth.isSignedIn && !auth.isAnonymous) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  const FaIcon(
                    FontAwesomeIcons.circleUser,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      auth.email ?? 'Akun Aktif',
                      style: AppText.caption,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: auth.signOut,
                    child: const Text(
                      'Keluar',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!configured)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              padding: const EdgeInsets.all(AppSpacing.smd),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                'Aplikasi tetap berjalan penuh secara offline. Untuk mengaktifkan '
                'sinkronisasi cloud, jalankan SQL di docs/supabase_schema.sql '
                'lalu konfigurasikan URL & Anon Key Supabase.',
                style: AppText.caption.copyWith(
                  color: AppColors.warning,
                  fontSize: 11,
                ),
              ),
            ),
          if (configured && !auth.isSignedIn) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppSecondaryButton(
                          height: 40,
                          label: 'Daftar',
                          color: _showForm && _isSignUp
                              ? AppColors.primaryLight
                              : null,
                          onTap: () => _toggleForm(true),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppSecondaryButton(
                          height: 40,
                          label: 'Masuk',
                          color: _showForm && !_isSignUp
                              ? AppColors.primaryLight
                              : null,
                          onTap: () => _toggleForm(false),
                        ),
                      ),
                    ],
                  ),
                  if (_showForm) ...[
                    const SizedBox(height: AppSpacing.smd),
                    AppTextField(
                      controller: _emailCtrl,
                      hint: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: FontAwesomeIcons.envelope,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      controller: _passCtrl,
                      hint: 'Kata sandi',
                      obscureText: _obscurePass,
                      prefixIcon: FontAwesomeIcons.lock,
                      suffixIcon: IconButton(
                        tooltip: 'Tampilkan/sembunyikan kata sandi',
                        icon: FaIcon(
                          _obscurePass
                              ? FontAwesomeIcons.eyeSlash
                              : FontAwesomeIcons.eye,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePass = !_obscurePass),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.smd),
                    AppGradientButton(
                      height: 44,
                      isLoading: auth.isLoading,
                      label: _isSignUp ? 'Buat Akun' : 'Masuk',
                      onTap: () => _submit(auth),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BannerMsg extends StatelessWidget {
  final String message;
  const _BannerMsg({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      color: AppColors.error.withValues(alpha: 0.14),
      child: Text(
        message,
        style: AppText.caption.copyWith(color: AppColors.error),
      ),
    );
  }
}
