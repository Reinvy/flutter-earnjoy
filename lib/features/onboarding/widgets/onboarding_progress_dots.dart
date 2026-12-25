import 'package:flutter/material.dart';
import 'package:earnjoy/core/theme.dart';

class OnboardingProgressDots extends StatelessWidget {
  final int current;
  final int total;

  const OnboardingProgressDots({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (i) {
        final isActive = i == current;
        final isPassed = i < current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: isActive ? 24 : 6,
          decoration: BoxDecoration(
            color: isActive || isPassed
                ? AppColors.primary
                : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        );
      }),
    );
  }
}
