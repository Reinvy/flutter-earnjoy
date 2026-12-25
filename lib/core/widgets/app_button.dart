import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme.dart';

/// Tombol utama dengan gradient [AppGradients.primary], ripple InkWell, haptic,
/// state loading, dan semantics aksesibilitas.
class AppGradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final FaIconData? icon;
  final bool isLoading;
  final double height;
  final double borderRadius;

  const AppGradientButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.isLoading = false,
    this.height = 52,
    this.borderRadius = AppRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null && !isLoading;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: label,
      child: Opacity(
        opacity: isEnabled || isLoading ? 1.0 : 0.45,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: AppGradients.primary,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: isEnabled
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(borderRadius),
            child: InkWell(
              onTap: isEnabled
                  ? () {
                      HapticFeedback.lightImpact();
                      onTap?.call();
                    }
                  : null,
              borderRadius: BorderRadius.circular(borderRadius),
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icon != null) ...[
                            FaIcon(icon, color: Colors.white, size: 15),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          Text(
                            label,
                            style: AppText.subtitle.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol sekunder outlined/filled surface dengan aksesibilitas penuh.
class AppSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final FaIconData? icon;
  final Color? color;
  final double height;
  final double borderRadius;

  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color,
    this.height = 48,
    this.borderRadius = AppRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textPrimary;
    final isEnabled = onTap != null;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: label,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.45,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: color != null
                  ? color!.withValues(alpha: 0.35)
                  : AppColors.glassBorderStrong,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(borderRadius),
            child: InkWell(
              onTap: isEnabled
                  ? () {
                      HapticFeedback.selectionClick();
                      onTap?.call();
                    }
                  : null,
              borderRadius: BorderRadius.circular(borderRadius),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      FaIcon(icon, color: effectiveColor, size: 14),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Text(
                      label,
                      style: AppText.subtitle.copyWith(
                        color: effectiveColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol pill kompak (mis. "+ Tambah", "Duel", "Buat").
class AppPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final FaIconData? icon;
  final bool filled;
  final Color? accentColor;

  const AppPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = true,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.primary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: Ink(
          decoration: BoxDecoration(
            gradient: filled && accentColor == null ? AppGradients.primary : null,
            color: filled
                ? (accentColor != null ? color : null)
                : color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: filled
                ? null
                : Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: InkWell(
            onTap: onTap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onTap?.call();
                  },
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    FaIcon(
                      icon,
                      size: 11,
                      color: filled ? Colors.white : color,
                    ),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    label,
                    style: AppText.caption.copyWith(
                      color: filled ? Colors.white : color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Alias kompatibel dengan kode yang masih memanggil `GradientButton`.
class GradientButton extends AppGradientButton {
  const GradientButton({
    super.key,
    required super.label,
    required super.onTap,
    super.icon,
    super.isLoading,
  });
}
