import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/extensions.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_card.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';
import 'package:earnjoy/data/models/user.dart';

class BudgetSetting extends StatelessWidget {
  final User user;
  final bool editing;
  final TextEditingController controller;
  final VoidCallback onEditTap;
  final VoidCallback onSave;

  const BudgetSetting({
    super.key,
    required this.user,
    required this.editing,
    required this.controller,
    required this.onEditTap,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.smd),
      child: Row(
        children: [
          const CenteredIconBadge(
            icon: FontAwesomeIcons.wallet,
            color: AppColors.warning,
            size: 40,
            iconSize: 16,
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Batas Budget Bulanan (poin)', style: AppText.caption),
                const SizedBox(height: 2),
                if (editing)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          ],
                          style: AppText.subtitle,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                          onSubmitted: (_) => onSave(),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Simpan budget',
                        onPressed: onSave,
                        icon: const FaIcon(
                          FontAwesomeIcons.check,
                          color: AppColors.success,
                          size: 18,
                        ),
                      ),
                    ],
                  )
                else
                  InkWell(
                    onTap: onEditTap,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          user.monthlyBudget <= 0
                              ? 'Tanpa batas'
                              : '${user.monthlyBudget.toPointsLabel} pts',
                          style: AppText.title,
                        ),
                        const SizedBox(width: 6),
                        const FaIcon(
                          FontAwesomeIcons.penToSquare,
                          size: 12,
                          color: AppColors.textDisabled,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
