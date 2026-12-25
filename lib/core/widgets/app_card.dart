import 'package:flutter/material.dart';
import '../theme.dart';

enum AppCardVariant { standard, highlighted, subtle, semantic }

/// Kartu glassmorphism standar di seluruh aplikasi EarnJoy.
class AppCard extends StatelessWidget {
  final Widget child;
  final AppCardVariant variant;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? accentColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.standard,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.margin,
    this.borderRadius = AppRadius.md,
    this.accentColor,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final semanticColor = accentColor ?? AppColors.primary;

    final (Gradient gradient, Color bgColor, Border border, List<BoxShadow>? shadows) =
        switch (variant) {
      AppCardVariant.standard => (
          AppGradients.cardSurface,
          AppColors.surface,
          Border.all(color: AppColors.glassBorder),
          [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      AppCardVariant.highlighted => (
          LinearGradient(
            colors: [
              semanticColor.withValues(alpha: 0.12),
              AppColors.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          AppColors.surface,
          Border.all(color: semanticColor.withValues(alpha: 0.45), width: 1.4),
          [
            BoxShadow(
              color: semanticColor.withValues(alpha: 0.14),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
      AppCardVariant.subtle => (
          AppGradients.subtle,
          AppColors.surface,
          Border.all(color: AppColors.glassBorder),
          null,
        ),
      AppCardVariant.semantic => (
          LinearGradient(
            colors: [
              semanticColor.withValues(alpha: 0.10),
              semanticColor.withValues(alpha: 0.03),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          AppColors.surface,
          Border.all(color: semanticColor.withValues(alpha: 0.30)),
          null,
        ),
    };

    final decorated = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: bgColor,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: onTap != null || onLongPress != null
            ? InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                borderRadius: BorderRadius.circular(borderRadius),
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    return decorated;
  }
}
