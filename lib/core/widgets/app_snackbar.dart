import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme.dart';

enum AppSnackBarType { info, success, warning, error }

/// Helper tunggal untuk menampilkan snackbar bergaya konsisten di EarnJoy.
class AppSnackBar {
  AppSnackBar._();

  static void show(
    BuildContext context,
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    final (Color accent, FaIconData icon) = switch (type) {
      AppSnackBarType.success => (AppColors.success, FontAwesomeIcons.circleCheck),
      AppSnackBarType.warning => (AppColors.warning, FontAwesomeIcons.triangleExclamation),
      AppSnackBarType.error => (AppColors.error, FontAwesomeIcons.circleExclamation),
      AppSnackBarType.info => (AppColors.primaryLight, FontAwesomeIcons.bolt),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surfaceElevated,
          margin: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: accent.withValues(alpha: 0.45)),
          ),
          content: Row(
            children: [
              FaIcon(icon, size: 16, color: accent),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title,
                        style: AppText.subtitle.copyWith(
                          color: accent,
                          fontSize: 13,
                        ),
                      ),
                    Text(
                      message,
                      style: AppText.body.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: accent,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
