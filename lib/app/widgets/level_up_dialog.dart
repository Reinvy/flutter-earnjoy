import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

class LevelUpDialog extends StatefulWidget {
  final int newLevel;
  final String tierName;

  const LevelUpDialog({
    super.key,
    required this.newLevel,
    required this.tierName,
  });

  static Future<void> show(
    BuildContext context,
    int newLevel,
    String tierName,
  ) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => LevelUpDialog(newLevel: newLevel, tierName: tierName),
    );
  }

  @override
  State<LevelUpDialog> createState() => _LevelUpDialogState();
}

class _LevelUpDialogState extends State<LevelUpDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.tierColorFor(widget.tierName);
    final tierLabel = AppStrings.tierLabel(widget.tierName);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: 310,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: color.withValues(alpha: 0.55),
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.28),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CenteredIconBadge(
                  icon: FontAwesomeIcons.medal,
                  color: color,
                  size: 80,
                  iconSize: 36,
                  circle: true,
                  border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'NAIK LEVEL!',
                  style: AppText.label.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Level ${widget.newLevel}',
                  style: AppText.displaySmall.copyWith(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Tingkat $tierLabel',
                  style: AppText.body,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppGradientButton(
                  label: 'Lanjutkan',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
