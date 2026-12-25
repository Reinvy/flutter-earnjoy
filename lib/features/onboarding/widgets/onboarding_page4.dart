import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_button.dart';
import 'package:earnjoy/core/widgets/centered_icon_badge.dart';

class _TimeSlot {
  final String label;
  final String range;
  final String emoji;
  final int hour;
  const _TimeSlot(this.label, this.range, this.emoji, this.hour);
}

const _slots = [
  _TimeSlot('Pagi', '06:00–10:00', '🌅', 6),
  _TimeSlot('Siang', '10:00–14:00', '☀️', 10),
  _TimeSlot('Sore', '14:00–18:00', '🌤️', 14),
  _TimeSlot('Malam', '18:00–22:00', '🌙', 18),
];

class OnboardingPage4 extends StatelessWidget {
  final int selectedSlotIndex;
  final ValueChanged<int> onSlotSelected;
  final VoidCallback onNext;

  const OnboardingPage4({
    super.key,
    required this.selectedSlotIndex,
    required this.onSlotSelected,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.md),
          const CenteredIconBadge(
            icon: FontAwesomeIcons.bell,
            color: Colors.white,
            gradient: AppGradients.primary,
            size: 72,
            iconSize: 28,
            circle: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Kapan kamu paling\naktif?',
            style: AppText.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Kami akan menyesuaikan waktu pengingat\nsesuai ritme harianmu.',
            style: AppText.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.35,
              children: List.generate(_slots.length, (i) {
                final slot = _slots[i];
                final isSelected = selectedSlotIndex == i;
                return Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppGradients.primary : null,
                      color: isSelected ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.glassBorder,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onSlotSelected(i);
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(slot.emoji, style: const TextStyle(fontSize: 30)),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            slot.label,
                            style: AppText.title.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            slot.range,
                            style: AppText.caption.copyWith(
                              color: isSelected
                                  ? Colors.white70
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppGradientButton(
            label: 'Lanjut',
            icon: FontAwesomeIcons.arrowRight,
            onTap: selectedSlotIndex >= 0 ? onNext : null,
          ),
          TextButton(
            onPressed: onNext,
            child: const Text(
              'Lewati',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

int activeHourFromSlotIndex(int slotIndex) {
  if (slotIndex < 0 || slotIndex >= _slots.length) return -1;
  return _slots[slotIndex].hour;
}
