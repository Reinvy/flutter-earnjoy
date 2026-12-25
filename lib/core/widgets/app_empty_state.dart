import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme.dart';
import 'app_button.dart';
import 'centered_icon_badge.dart';

class AppEmptyState extends StatelessWidget {
  final FaIconData? icon;
  final String? emoji;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({
    super.key,
    this.icon,
    this.emoji,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null)
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.glassBorder),
                ),
                alignment: Alignment.center,
                child: Text(emoji!, style: const TextStyle(fontSize: 30)),
              )
            else
              CenteredIconBadge(
                icon: icon ?? FontAwesomeIcons.inbox,
                color: AppColors.textDisabled,
                backgroundColor: AppColors.surfaceHigh,
                size: 72,
                iconSize: 26,
                circle: true,
                border: Border.all(color: AppColors.glassBorder),
              ),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppText.title, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle!,
                style: AppText.body.copyWith(fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppPillButton(
                label: actionLabel!,
                onTap: onAction,
                icon: FontAwesomeIcons.plus,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
